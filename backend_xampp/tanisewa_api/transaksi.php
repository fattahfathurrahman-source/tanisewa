<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

/**
 * Hydrates detail_transaksi and riwayat_kondisi for a list of transaksi_sewa rows.
 */
function hydrateTransactions(PDO $pdo, array $txRows): array {
    if (empty($txRows)) {
        return [];
    }
    $ids = array_map(fn($r) => (int)$r['id_transaksi'], $txRows);
    $placeholders = implode(',', array_fill(0, count($ids), '?'));

    $detailStmt = $pdo->prepare(
        "SELECT d.id_detail, d.id_transaksi, d.id_alat, d.id_paket, d.jumlah, d.subtotal,
                COALESCE(a.nama_alat, p.nama_paket, 'Item Sewa') AS nama_item,
                COALESCE(a.gambar, p.gambar, '') AS gambar_item,
                COALESCE(a.harga_sewa, p.harga_paket, 0) AS harga_satuan
         FROM detail_transaksi d
         LEFT JOIN alat a ON a.id_alat = d.id_alat
         LEFT JOIN paket_sewa p ON p.id_paket = d.id_paket
         WHERE d.id_transaksi IN ($placeholders)
         ORDER BY d.id_detail ASC"
    );
    $detailStmt->execute($ids);
    $detailsByTx = [];
    foreach ($detailStmt->fetchAll() as $d) {
        $txId = (int)$d['id_transaksi'];
        $detailsByTx[$txId][] = [
            'id_detail' => (int)$d['id_detail'],
            'id_alat' => $d['id_alat'] !== null ? (int)$d['id_alat'] : null,
            'id_paket' => $d['id_paket'] !== null ? (int)$d['id_paket'] : null,
            'nama_item' => $d['nama_item'],
            'gambar_item' => $d['gambar_item'],
            'harga_satuan' => (float)$d['harga_satuan'],
            'jumlah' => (int)$d['jumlah'],
            'subtotal' => (float)$d['subtotal'],
        ];
    }

    $kondisiStmt = $pdo->prepare(
        "SELECT id_riwayat, id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu
         FROM riwayat_kondisi
         WHERE id_transaksi IN ($placeholders)
         ORDER BY waktu ASC, id_riwayat ASC"
    );
    $kondisiStmt->execute($ids);
    $kondisiByTx = [];
    foreach ($kondisiStmt->fetchAll() as $k) {
        $txId = (int)$k['id_transaksi'];
        $kondisiByTx[$txId][] = [
            'id_riwayat' => (int)$k['id_riwayat'],
            'id_alat' => $k['id_alat'] !== null ? (int)$k['id_alat'] : null,
            'status_kondisi' => $k['status_kondisi'],
            'foto_kondisi' => $k['foto_kondisi'],
            'catatan' => (string)($k['catatan'] ?? ''),
            'waktu' => $k['waktu'],
        ];
    }

    $result = [];
    foreach ($txRows as $r) {
        $txId = (int)$r['id_transaksi'];
        $result[] = [
            'id_transaksi' => $txId,
            'id_user' => (int)$r['id_user'],
            'nama_penyewa' => $r['nama_penyewa'],
            'email_penyewa' => $r['email_penyewa'],
            'tanggal_sewa' => $r['tanggal_sewa'],
            'durasi_hari' => (int)$r['durasi_hari'],
            'total_harga' => (float)$r['total_harga'],
            'status' => $r['status'],
            'metode_bayar' => (string)($r['metode_bayar'] ?? ''),
            'bukti_bayar' => $r['bukti_bayar'],
            'denda_nominal' => (float)($r['denda_nominal'] ?? 0),
            'bukti_denda' => $r['bukti_denda'],
            'no_hp_penyewa' => (string)($r['no_hp_penyewa'] ?? $r['user_hp'] ?? ''),
            'alamat_pengiriman' => (string)($r['alamat_pengiriman'] ?? $r['user_alamat'] ?? ''),
            'waktu_bayar' => $r['waktu_bayar'],
            'created_at' => $r['created_at'],
            'details' => $detailsByTx[$txId] ?? [],
            'riwayat_kondisi' => $kondisiByTx[$txId] ?? [],
        ];
    }
    return $result;
}

try {
    $pdo = getPdo();
    $user = requireAuth($pdo);

    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $action = $_GET['action'] ?? '';
        if ($action === 'laporan') {
            if ($user['role'] !== 'admin') {
                jsonError('Hanya Admin yang dapat mengakses laporan pendapatan.', 403);
            }
            $summaryStmt = $pdo->query(
                "SELECT
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN total_harga ELSE 0 END), 0) AS total_pendapatan,
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan')
                                       AND YEAR(COALESCE(waktu_bayar, created_at)) = YEAR(CURDATE())
                                       AND MONTH(COALESCE(waktu_bayar, created_at)) = MONTH(CURDATE())
                                      THEN total_harga ELSE 0 END), 0) AS pendapatan_bulan_ini,
                    SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN 1 ELSE 0 END) AS total_transaksi_lunas,
                    SUM(CASE WHEN status = 'disewa' AND DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY) < CURDATE() THEN 1 ELSE 0 END) AS total_terlambat
                 FROM transaksi_sewa"
            )->fetch();

            $topItems = $pdo->query(
                "SELECT COALESCE(a.nama_alat, p.nama_paket, 'Item Sewa') AS nama_item,
                        SUM(d.jumlah) AS total_unit,
                        COUNT(DISTINCT d.id_transaksi) AS total_order,
                        COALESCE(SUM(d.subtotal), 0) AS total_omzet
                 FROM detail_transaksi d
                 JOIN transaksi_sewa t ON t.id_transaksi = d.id_transaksi
                 LEFT JOIN alat a ON a.id_alat = d.id_alat
                 LEFT JOIN paket_sewa p ON p.id_paket = d.id_paket
                 WHERE t.status IN ('dipesan','disewa','dikembalikan')
                 GROUP BY nama_item
                 ORDER BY total_unit DESC, total_omzet DESC
                 LIMIT 5"
            )->fetchAll();

            foreach ($topItems as &$ti) {
                $ti['total_unit'] = (int)$ti['total_unit'];
                $ti['total_order'] = (int)$ti['total_order'];
                $ti['total_omzet'] = (float)$ti['total_omzet'];
            }

            jsonResponse([
                'ok' => true,
                'laporan' => [
                    'total_pendapatan' => (float)($summaryStmt['total_pendapatan'] ?? 0),
                    'pendapatan_bulan_ini' => (float)($summaryStmt['pendapatan_bulan_ini'] ?? 0),
                    'total_transaksi_lunas' => (int)($summaryStmt['total_transaksi_lunas'] ?? 0),
                    'total_terlambat' => (int)($summaryStmt['total_terlambat'] ?? 0),
                    'top_items' => $topItems,
                ],
            ]);
        }

        if ($user['role'] === 'admin') {
            $stmt = $pdo->query(
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 ORDER BY t.id_transaksi DESC'
            );
            $rows = $stmt->fetchAll();
        } else {
            $stmt = $pdo->prepare(
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 WHERE t.id_user = ?
                 ORDER BY t.id_transaksi DESC'
            );
            $stmt->execute([$user['id_user']]);
            $rows = $stmt->fetchAll();
        }

        jsonResponse([
            'ok' => true,
            'transaksi' => hydrateTransactions($pdo, $rows),
        ]);
    }

    $action = $_GET['action'] ?? '';
    $in = readJsonInput();

    // 1. Penyewa mengajukan sewa baru (Ajukan Sewa)
    if ($action === 'create') {
        $tanggalSewa = trim((string)($in['tanggal_sewa'] ?? date('Y-m-d')));
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1));
        $noHp = trim((string)($in['no_hp_penyewa'] ?? ''));
        $alamat = trim((string)($in['alamat_pengiriman'] ?? ''));
        $items = $in['items'] ?? [];

        if (!is_array($items) || count($items) === 0) {
            jsonError('Pilih minimal 1 alat atau paket untuk disewa.');
        }
        if ($noHp === '' || $alamat === '') {
            jsonError('Nomor HP dan alamat lahan/pengiriman wajib diisi.');
        }

        $pdo->beginTransaction();
        try {
            $dailySum = 0.0;
            $preparedDetails = [];

            foreach ($items as $it) {
                $idAlat = isset($it['id_alat']) && (int)$it['id_alat'] > 0 ? (int)$it['id_alat'] : null;
                $idPaket = isset($it['id_paket']) && (int)$it['id_paket'] > 0 ? (int)$it['id_paket'] : null;
                $jumlah = max(1, (int)($it['jumlah'] ?? 1));

                if ($idAlat !== null) {
                    $lock = $pdo->prepare('SELECT id_alat, nama_alat, harga_sewa, stok FROM alat WHERE id_alat = ? FOR UPDATE');
                    $lock->execute([$idAlat]);
                    $alatRow = $lock->fetch();
                    if (!$alatRow) {
                        throw new RuntimeException('Alat tidak ditemukan di database.');
                    }
                    if ((int)$alatRow['stok'] < $jumlah) {
                        throw new RuntimeException("Stok {$alatRow['nama_alat']} tidak mencukupi (tersisa {$alatRow['stok']} unit).");
                    }
                    $pdo->prepare('UPDATE alat SET stok = stok - ? WHERE id_alat = ?')->execute([$jumlah, $idAlat]);
                    $unitDaily = (float)$alatRow['harga_sewa'];
                    $subtotal = $unitDaily * $jumlah * $durasiHari;
                    $dailySum += $unitDaily * $jumlah;
                    $preparedDetails[] = [
                        'id_alat' => $idAlat,
                        'id_paket' => null,
                        'jumlah' => $jumlah,
                        'subtotal' => $subtotal,
                    ];
                } elseif ($idPaket !== null) {
                    $pStmt = $pdo->prepare('SELECT id_paket, nama_paket, durasi_hari, harga_paket FROM paket_sewa WHERE id_paket = ?');
                    $pStmt->execute([$idPaket]);
                    $paketRow = $pStmt->fetch();
                    if (!$paketRow) {
                        throw new RuntimeException('Paket sewa tidak ditemukan di database.');
                    }
                    $paketDurasi = max(1, (int)$paketRow['durasi_hari']);
                    $unitDaily = (float)$paketRow['harga_paket'] / $paketDurasi;
                    $subtotal = $unitDaily * $jumlah * $durasiHari;
                    $dailySum += $unitDaily * $jumlah;
                    $preparedDetails[] = [
                        'id_alat' => null,
                        'id_paket' => $idPaket,
                        'jumlah' => $jumlah,
                        'subtotal' => $subtotal,
                    ];
                }
            }

            $totalHarga = $dailySum * $durasiHari;

            // Update user contact details
            $pdo->prepare('UPDATE users SET no_hp = ?, alamat = ? WHERE id_user = ?')
                ->execute([$noHp, $alamat, $user['id_user']]);

            $insTx = $pdo->prepare(
                'INSERT INTO transaksi_sewa (id_user, tanggal_sewa, durasi_hari, total_harga, status, no_hp_penyewa, alamat_pengiriman)
                 VALUES (?, ?, ?, ?, "belum_bayar", ?, ?)'
            );
            $insTx->execute([
                $user['id_user'],
                $tanggalSewa,
                $durasiHari,
                $totalHarga,
                $noHp,
                $alamat,
            ]);
            $idTransaksi = (int)$pdo->lastInsertId();

            $insDet = $pdo->prepare(
                'INSERT INTO detail_transaksi (id_transaksi, id_alat, id_paket, jumlah, subtotal) VALUES (?, ?, ?, ?, ?)'
            );
            foreach ($preparedDetails as $det) {
                $insDet->execute([
                    $idTransaksi,
                    $det['id_alat'],
                    $det['id_paket'],
                    $det['jumlah'],
                    $det['subtotal'],
                ]);
            }

            $pdo->commit();

            $fetch = $pdo->prepare(
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t JOIN users u ON u.id_user = t.id_user WHERE t.id_transaksi = ?'
            );
            $fetch->execute([$idTransaksi]);
            $hydrated = hydrateTransactions($pdo, $fetch->fetchAll());

            jsonResponse([
                'ok' => true,
                'message' => 'Pengajuan sewa berhasil disimpan. Silakan lakukan pembayaran dan unggah bukti.',
                'transaksi' => $hydrated[0],
            ], 201);
        } catch (Throwable $txErr) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            jsonError($txErr->getMessage(), 400);
        }
    }

    // 2. Penyewa mengunggah bukti pembayaran (Upload Bukti Pembayaran)
    if ($action === 'upload_bukti') {
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account'));
        $buktiInput = trim((string)($in['bukti_bayar'] ?? ''));

        if ($idTransaksi <= 0) {
            jsonError('ID transaksi tidak valid.');
        }
        if ($buktiInput === '') {
            jsonError('Mohon unggah foto atau tangkapan layar bukti pembayaran terlebih dahulu.');
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) {
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403);
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'bukti_' . $idTransaksi);

        $upd = $pdo->prepare(
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_bayar = ?, waktu_bayar = NOW(), status = "menunggu_verifikasi"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]);

        jsonResponse([
            'ok' => true,
            'message' => 'Bukti pembayaran berhasil diunggah dan menunggu verifikasi Admin.',
            'bukti_bayar' => $buktiPath,
        ]);
    }

    // 3. Admin memverifikasi pembayaran (Verifikasi Transaksi & Pembayaran)
    if ($action === 'verifikasi_pembayaran') {
        if ($user['role'] !== 'admin') {
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran.', 403);
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }

        if ($keputusan === 'tolak') {
            $pdo->beginTransaction();
            $pdo->prepare('UPDATE transaksi_sewa SET status = "ditolak" WHERE id_transaksi = ?')->execute([$idTransaksi]);
            // Restore stock when rejected
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL');
            $dets->execute([$idTransaksi]);
            foreach ($dets->fetchAll() as $d) {
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?')
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]);
            }
            $pdo->commit();
            jsonResponse(['ok' => true, 'message' => 'Pembayaran ditolak dan stok alat telah dikembalikan.']);
        } else {
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dipesan" WHERE id_transaksi = ?')->execute([$idTransaksi]);
            jsonResponse(['ok' => true, 'message' => 'Pembayaran terverifikasi. Status pesanan kini "dipesan".']);
        }
    }

    // 4. Admin mengambil foto kondisi & memajukan status bertahap (dipesan -> disewa -> dikembalikan)
    // 4. Admin mengambil foto kondisi alat & memajukan status sewa (otomatis hitung denda jika terlambat)
    if ($action === 'update_kondisi') {
        if ($user['role'] !== 'admin') {
            jsonError('Hanya Admin yang dapat mengunggah foto kondisi & mengubah status sewa.', 403);
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        $statusKondisi = trim((string)($in['status_kondisi'] ?? 'Baik'));
        $catatan = trim((string)($in['catatan'] ?? ''));
        $fotoInput = trim((string)($in['foto_kondisi'] ?? ''));

        if ($idTransaksi <= 0) {
            jsonError('ID transaksi tidak valid.');
        }
        if ($fotoInput === '') {
            jsonError('Foto kondisi alat wajib diambil atau diunggah.');
        }

        $chk = $pdo->prepare('SELECT *, GREATEST(0, DATEDIFF(CURDATE(), DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY))) AS late_days FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }

        $currentStatus = (string)$tx['status'];
        $dendaNominal = 0.0;
        if ($currentStatus === 'dipesan') { // Jika baru serah terima awal, status naik ke disewa
            $nextStatus = 'disewa';
            $stageLabel = 'Serah Terima (' . $statusKondisi . ')';
        } elseif ($currentStatus === 'disewa') { // Jika pengembalian alat, cek apakah melewati jatuh tempo
            $lateDays = (int)($tx['late_days'] ?? 0); // Hitung selisih hari keterlambatan
            if ($lateDays > 0) {
                $dailyRate = (float)$tx['total_harga'] / max(1, (int)$tx['durasi_hari']); // Tarif sewa per hari
                $dendaNominal = round($dailyRate * $lateDays, 0); // Total denda = tarif harian x hari terlambat
                $nextStatus = 'menunggu_denda'; // Wajib bayar denda dulu sebelum status bisa selesai
                $stageLabel = 'Pengembalian Terlambat ' . $lateDays . ' Hari (' . $statusKondisi . ')';
            } else {
                $nextStatus = 'dikembalikan'; // Tepat waktu -> langsung selesai & stok akan dikembalikan
                $stageLabel = 'Pengembalian (' . $statusKondisi . ')';
            }
        } else {
            jsonError("Status saat ini ({$currentStatus}) tidak dapat dimajukan melalui kamera kondisi.");
        }

        $fotoPath = saveBase64Image($fotoInput, 'kondisi', 'kondisi_' . $idTransaksi);

        $pdo->beginTransaction();
        try {
            // Find primary id_alat if any
            $detStmt = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ?');
            $detStmt->execute([$idTransaksi]);
            $detRows = $detStmt->fetchAll();
            $primaryIdAlat = null;
            foreach ($detRows as $dr) {
                if ($dr['id_alat'] !== null) {
                    $primaryIdAlat = (int)$dr['id_alat'];
                    break;
                }
            }

            $insKondisi = $pdo->prepare(
                'INSERT INTO riwayat_kondisi (id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu)
                 VALUES (?, ?, ?, ?, ?, NOW())'
            );
            $insKondisi->execute([
                $idTransaksi,
                $primaryIdAlat,
                $stageLabel,
                $fotoPath,
                $catatan !== '' ? $catatan : "Kondisi alat: {$statusKondisi}",
            ]);

            if ($nextStatus === 'menunggu_denda') {
                $pdo->prepare('UPDATE transaksi_sewa SET status = ?, denda_nominal = ? WHERE id_transaksi = ?')
                    ->execute([$nextStatus, $dendaNominal, $idTransaksi]);
            } else {
                $pdo->prepare('UPDATE transaksi_sewa SET status = ? WHERE id_transaksi = ?')
                    ->execute([$nextStatus, $idTransaksi]);
            }

            // Restore stock upon tool return
            if ($nextStatus === 'dikembalikan') {
                foreach ($detRows as $dr) {
                    if ($dr['id_alat'] !== null) {
                        $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?')
                            ->execute([(int)$dr['jumlah'], (int)$dr['id_alat']]);
                    }
                }
            }

            $pdo->commit();
            jsonResponse([
                'ok' => true,
                'message' => "Foto kondisi tersimpan dan status berubah menjadi \"{$nextStatus}\".",
                'next_status' => $nextStatus,
                'foto_kondisi' => $fotoPath,
            ]);
        } catch (Throwable $err) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            jsonError('Gagal menyimpan riwayat kondisi: ' . $err->getMessage(), 500);
        }
    }

    // 5. Penyewa / Admin membatalkan transaksi yang belum dibayar atau ditolak -> pulihkan stok
    if ($action === 'cancel') {
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        if ($idTransaksi <= 0) {
            jsonError('ID transaksi tidak valid.');
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) {
            jsonError('Anda tidak berhak membatalkan transaksi ini.', 403);
        }
        if (!in_array($tx['status'], ['belum_bayar', 'ditolak'], true)) {
            jsonError('Hanya pesanan berstatus Belum Bayar atau Ditolak yang dapat dibatalkan.');
        }

        $pdo->beginTransaction();
        try {
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dibatalkan" WHERE id_transaksi = ?')
                ->execute([$idTransaksi]);
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL');
            $dets->execute([$idTransaksi]);
            foreach ($dets->fetchAll() as $d) {
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?')
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]);
            }
            $pdo->commit();
            jsonResponse([
                'ok' => true,
                'message' => 'Pesanan berhasil dibatalkan dan stok alat telah dikembalikan.',
            ]);
        } catch (Throwable $err) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            jsonError('Gagal membatalkan pesanan: ' . $err->getMessage(), 500);
        }
    }

    // 6. Penyewa mengunggah bukti pembayaran denda keterlambatan
    if ($action === 'upload_bukti_denda') {
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account'));
        $buktiInput = trim((string)($in['bukti_denda'] ?? $in['bukti_bayar'] ?? ''));

        if ($idTransaksi <= 0) {
            jsonError('ID transaksi tidak valid.');
        }
        if ($buktiInput === '') {
            jsonError('Mohon unggah bukti pembayaran denda terlebih dahulu.');
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) {
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403);
        }
        if ((string)$tx['status'] !== 'menunggu_denda') {
            jsonError('Transaksi ini tidak sedang menunggu pembayaran denda.');
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'denda_' . $idTransaksi);

        $upd = $pdo->prepare(
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_denda = ?, waktu_bayar = NOW(), status = "verifikasi_denda"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]);

        jsonResponse([
            'ok' => true,
            'message' => 'Bukti pembayaran denda berhasil diunggah dan menunggu verifikasi Admin.',
            'bukti_denda' => $buktiPath,
        ]);
    }

    // 7. Admin memverifikasi pembayaran denda -> selesaikan pesanan & kembalikan stok
    if ($action === 'verifikasi_denda') {
        if ($user['role'] !== 'admin') {
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran denda.', 403);
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0);
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1');
        $chk->execute([$idTransaksi]);
        $tx = $chk->fetch();
        if (!$tx) {
            jsonError('Transaksi tidak ditemukan.', 404);
        }

        if ($keputusan === 'tolak') {
            $pdo->prepare('UPDATE transaksi_sewa SET status = "menunggu_denda" WHERE id_transaksi = ?')
                ->execute([$idTransaksi]);
            jsonResponse([
                'ok' => true,
                'message' => 'Pembayaran denda ditolak. Penyewa diminta mengunggah bukti pembayaran denda yang valid.',
            ]);
        } else {
            $pdo->beginTransaction();
            try {
                $pdo->prepare('UPDATE transaksi_sewa SET status = "dikembalikan" WHERE id_transaksi = ?')
                    ->execute([$idTransaksi]);
                $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL');
                $dets->execute([$idTransaksi]);
                foreach ($dets->fetchAll() as $d) {
                    $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?')
                        ->execute([(int)$d['jumlah'], (int)$d['id_alat']]);
                }
                $pdo->commit();
                jsonResponse([
                    'ok' => true,
                    'message' => 'Pembayaran denda disetujui. Pesanan selesai dan stok alat telah dikembalikan.',
                ]);
            } catch (Throwable $err) {
                if ($pdo->inTransaction()) {
                    $pdo->rollBack();
                }
                jsonError('Gagal menyelesaikan verifikasi denda: ' . $err->getMessage(), 500);
            }
        }
    }

    jsonError('Aksi transaksi tidak dikenali.', 404);
} catch (Throwable $e) {
    jsonError('Kesalahan server transaksi: ' . $e->getMessage(), 500);
}
