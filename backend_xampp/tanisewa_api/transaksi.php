<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // Muat file konfigurasi dan helper utama API

/**
 * Hydrates detail_transaksi and riwayat_kondisi for a list of transaksi_sewa rows.
 */
function hydrateTransactions(PDO $pdo, array $txRows): array { // Definisi fungsi pembantu di backend PHP
    if (empty($txRows)) { // Pengecekan kondisi logika endpoint
        return []; // Kembalikan nilai hasil fungsi
    }
    $ids = array_map(fn($r) => (int)$r['id_transaksi'], $txRows); // Eksekusi instruksi backend PHP
    $placeholders = implode(',', array_fill(0, count($ids), '?')); // Eksekusi instruksi backend PHP

    $detailStmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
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
    $detailStmt->execute($ids); // Jalankan query SQL dengan parameter yang diikat
    $detailsByTx = []; // Eksekusi instruksi backend PHP
    foreach ($detailStmt->fetchAll() as $d) { // Ambil baris hasil query dari database MySQL
        $txId = (int)$d['id_transaksi']; // Eksekusi instruksi backend PHP
        $detailsByTx[$txId][] = [ // Eksekusi instruksi backend PHP
            'id_detail' => (int)$d['id_detail'], // Eksekusi instruksi backend PHP
            'id_alat' => $d['id_alat'] !== null ? (int)$d['id_alat'] : null, // Eksekusi instruksi backend PHP
            'id_paket' => $d['id_paket'] !== null ? (int)$d['id_paket'] : null, // Eksekusi instruksi backend PHP
            'nama_item' => $d['nama_item'], // Eksekusi instruksi backend PHP
            'gambar_item' => $d['gambar_item'], // Eksekusi instruksi backend PHP
            'harga_satuan' => (float)$d['harga_satuan'], // Eksekusi instruksi backend PHP
            'jumlah' => (int)$d['jumlah'], // Eksekusi instruksi backend PHP
            'subtotal' => (float)$d['subtotal'], // Eksekusi instruksi backend PHP
        ];
    }

    $kondisiStmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
        "SELECT id_riwayat, id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu
         FROM riwayat_kondisi
         WHERE id_transaksi IN ($placeholders)
         ORDER BY waktu ASC, id_riwayat ASC"
    );
    $kondisiStmt->execute($ids); // Jalankan query SQL dengan parameter yang diikat
    $kondisiByTx = []; // Eksekusi instruksi backend PHP
    foreach ($kondisiStmt->fetchAll() as $k) { // Ambil baris hasil query dari database MySQL
        $txId = (int)$k['id_transaksi']; // Eksekusi instruksi backend PHP
        $kondisiByTx[$txId][] = [ // Eksekusi instruksi backend PHP
            'id_riwayat' => (int)$k['id_riwayat'], // Eksekusi instruksi backend PHP
            'id_alat' => $k['id_alat'] !== null ? (int)$k['id_alat'] : null, // Eksekusi instruksi backend PHP
            'status_kondisi' => $k['status_kondisi'], // Eksekusi instruksi backend PHP
            'foto_kondisi' => $k['foto_kondisi'], // Eksekusi instruksi backend PHP
            'catatan' => (string)($k['catatan'] ?? ''), // Eksekusi instruksi backend PHP
            'waktu' => $k['waktu'], // Eksekusi instruksi backend PHP
        ];
    }

    $result = []; // Eksekusi instruksi backend PHP
    foreach ($txRows as $r) { // Perulangan memproses setiap baris data
        $txId = (int)$r['id_transaksi']; // Eksekusi instruksi backend PHP
        $result[] = [ // Eksekusi instruksi backend PHP
            'id_transaksi' => $txId, // Eksekusi instruksi backend PHP
            'id_user' => (int)$r['id_user'], // Eksekusi instruksi backend PHP
            'nama_penyewa' => $r['nama_penyewa'], // Eksekusi instruksi backend PHP
            'email_penyewa' => $r['email_penyewa'], // Eksekusi instruksi backend PHP
            'tanggal_sewa' => $r['tanggal_sewa'], // Eksekusi instruksi backend PHP
            'durasi_hari' => (int)$r['durasi_hari'], // Eksekusi instruksi backend PHP
            'total_harga' => (float)$r['total_harga'], // Eksekusi instruksi backend PHP
            'status' => $r['status'], // Eksekusi instruksi backend PHP
            'metode_bayar' => (string)($r['metode_bayar'] ?? ''), // Eksekusi instruksi backend PHP
            'bukti_bayar' => $r['bukti_bayar'], // Eksekusi instruksi backend PHP
            'denda_nominal' => (float)($r['denda_nominal'] ?? 0), // Eksekusi instruksi backend PHP
            'bukti_denda' => $r['bukti_denda'], // Eksekusi instruksi backend PHP
            'no_hp_penyewa' => (string)($r['no_hp_penyewa'] ?? $r['user_hp'] ?? ''), // Eksekusi instruksi backend PHP
            'alamat_pengiriman' => (string)($r['alamat_pengiriman'] ?? $r['user_alamat'] ?? ''), // Eksekusi instruksi backend PHP
            'waktu_bayar' => $r['waktu_bayar'], // Eksekusi instruksi backend PHP
            'created_at' => $r['created_at'], // Eksekusi instruksi backend PHP
            'details' => $detailsByTx[$txId] ?? [], // Eksekusi instruksi backend PHP
            'riwayat_kondisi' => $kondisiByTx[$txId] ?? [], // Eksekusi instruksi backend PHP
        ];
    }
    return $result; // Kembalikan nilai hasil fungsi
}

try { // Blok eksekusi aman untuk menangkap error server
    $pdo = getPdo(); // Buka koneksi PDO ke database MySQL
    $user = requireAuth($pdo); // Verifikasi token login user yang sedang mengakses API

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // Pengecekan kondisi logika endpoint
        $action = $_GET['action'] ?? ''; // Eksekusi instruksi backend PHP
        if ($action === 'laporan') { // Pengecekan kondisi logika endpoint
            if ($user['role'] !== 'admin') { // Pengecekan kondisi logika endpoint
                jsonError('Hanya Admin yang dapat mengakses laporan pendapatan.', 403); // Kirim pesan error berformat JSON ke aplikasi
            }
            $summaryStmt = $pdo->query( // Eksekusi instruksi backend PHP
                "SELECT
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN total_harga ELSE 0 END), 0) AS total_pendapatan,
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan')
                                       AND YEAR(COALESCE(waktu_bayar, created_at)) = YEAR(CURDATE())
                                       AND MONTH(COALESCE(waktu_bayar, created_at)) = MONTH(CURDATE())
                                      THEN total_harga ELSE 0 END), 0) AS pendapatan_bulan_ini,
                    SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN 1 ELSE 0 END) AS total_transaksi_lunas,
                    SUM(CASE WHEN status = 'disewa' AND DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY) < CURDATE() THEN 1 ELSE 0 END) AS total_terlambat
                 FROM transaksi_sewa"
            )->fetch(); // Ambil baris hasil query dari database MySQL

            $topItems = $pdo->query( // Eksekusi instruksi backend PHP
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
            )->fetchAll(); // Ambil baris hasil query dari database MySQL

            foreach ($topItems as &$ti) { // Perulangan memproses setiap baris data
                $ti['total_unit'] = (int)$ti['total_unit']; // Eksekusi instruksi backend PHP
                $ti['total_order'] = (int)$ti['total_order']; // Eksekusi instruksi backend PHP
                $ti['total_omzet'] = (float)$ti['total_omzet']; // Eksekusi instruksi backend PHP
            }

            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'laporan' => [ // Eksekusi instruksi backend PHP
                    'total_pendapatan' => (float)($summaryStmt['total_pendapatan'] ?? 0), // Eksekusi instruksi backend PHP
                    'pendapatan_bulan_ini' => (float)($summaryStmt['pendapatan_bulan_ini'] ?? 0), // Eksekusi instruksi backend PHP
                    'total_transaksi_lunas' => (int)($summaryStmt['total_transaksi_lunas'] ?? 0), // Eksekusi instruksi backend PHP
                    'total_terlambat' => (int)($summaryStmt['total_terlambat'] ?? 0), // Eksekusi instruksi backend PHP
                    'top_items' => $topItems, // Eksekusi instruksi backend PHP
                ],
            ]);
        }

        if ($user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
            $stmt = $pdo->query( // Eksekusi instruksi backend PHP
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 ORDER BY t.id_transaksi DESC'
            );
            $rows = $stmt->fetchAll(); // Ambil baris hasil query dari database MySQL
        } else { // Eksekusi instruksi backend PHP
            $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 WHERE t.id_user = ?
                 ORDER BY t.id_transaksi DESC'
            );
            $stmt->execute([$user['id_user']]); // Jalankan query SQL dengan parameter yang diikat
            $rows = $stmt->fetchAll(); // Ambil baris hasil query dari database MySQL
        }

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'transaksi' => hydrateTransactions($pdo, $rows), // Eksekusi instruksi backend PHP
        ]);
    }

    $action = $_GET['action'] ?? ''; // Eksekusi instruksi backend PHP
    $in = readJsonInput(); // Baca dan parse data JSON yang dikirim dari aplikasi

    // 1. Penyewa mengajukan sewa baru (Ajukan Sewa)
    if ($action === 'create') { // Pengecekan kondisi logika endpoint
        $tanggalSewa = trim((string)($in['tanggal_sewa'] ?? date('Y-m-d'))); // Eksekusi instruksi backend PHP
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1)); // Eksekusi instruksi backend PHP
        $noHp = trim((string)($in['no_hp_penyewa'] ?? '')); // Eksekusi instruksi backend PHP
        $alamat = trim((string)($in['alamat_pengiriman'] ?? '')); // Eksekusi instruksi backend PHP
        $items = $in['items'] ?? []; // Eksekusi instruksi backend PHP

        if (!is_array($items) || count($items) === 0) { // Pengecekan kondisi logika endpoint
            jsonError('Pilih minimal 1 alat atau paket untuk disewa.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($noHp === '' || $alamat === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nomor HP dan alamat lahan/pengiriman wajib diisi.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $pdo->beginTransaction(); // Mulai transaksi database agar perubahan bersifat atomik
        try { // Blok eksekusi aman untuk menangkap error server
            $dailySum = 0.0; // Eksekusi instruksi backend PHP
            $preparedDetails = []; // Eksekusi instruksi backend PHP

            foreach ($items as $it) { // Perulangan memproses setiap baris data
                $idAlat = isset($it['id_alat']) && (int)$it['id_alat'] > 0 ? (int)$it['id_alat'] : null; // Eksekusi instruksi backend PHP
                $idPaket = isset($it['id_paket']) && (int)$it['id_paket'] > 0 ? (int)$it['id_paket'] : null; // Eksekusi instruksi backend PHP
                $jumlah = max(1, (int)($it['jumlah'] ?? 1)); // Eksekusi instruksi backend PHP

                if ($idAlat !== null) { // Pengecekan kondisi logika endpoint
                    $lock = $pdo->prepare('SELECT id_alat, nama_alat, harga_sewa, stok FROM alat WHERE id_alat = ? FOR UPDATE'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    $lock->execute([$idAlat]); // Jalankan query SQL dengan parameter yang diikat
                    $alatRow = $lock->fetch(); // Ambil baris hasil query dari database MySQL
                    if (!$alatRow) { // Pengecekan kondisi logika endpoint
                        throw new RuntimeException('Alat tidak ditemukan di database.'); // Eksekusi instruksi backend PHP
                    }
                    if ((int)$alatRow['stok'] < $jumlah) { // Pengecekan kondisi logika endpoint
                        throw new RuntimeException("Stok {$alatRow['nama_alat']} tidak mencukupi (tersisa {$alatRow['stok']} unit)."); // Eksekusi instruksi backend PHP
                    }
                    $pdo->prepare('UPDATE alat SET stok = stok - ? WHERE id_alat = ?')->execute([$jumlah, $idAlat]); // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    $unitDaily = (float)$alatRow['harga_sewa']; // Eksekusi instruksi backend PHP
                    $subtotal = $unitDaily * $jumlah * $durasiHari; // Eksekusi instruksi backend PHP
                    $dailySum += $unitDaily * $jumlah; // Eksekusi instruksi backend PHP
                    $preparedDetails[] = [ // Eksekusi instruksi backend PHP
                        'id_alat' => $idAlat, // Eksekusi instruksi backend PHP
                        'id_paket' => null, // Eksekusi instruksi backend PHP
                        'jumlah' => $jumlah, // Eksekusi instruksi backend PHP
                        'subtotal' => $subtotal, // Eksekusi instruksi backend PHP
                    ];
                } elseif ($idPaket !== null) { // Pengecekan kondisi logika endpoint
                    $pStmt = $pdo->prepare('SELECT id_paket, nama_paket, durasi_hari, harga_paket FROM paket_sewa WHERE id_paket = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    $pStmt->execute([$idPaket]); // Jalankan query SQL dengan parameter yang diikat
                    $paketRow = $pStmt->fetch(); // Ambil baris hasil query dari database MySQL
                    if (!$paketRow) { // Pengecekan kondisi logika endpoint
                        throw new RuntimeException('Paket sewa tidak ditemukan di database.'); // Eksekusi instruksi backend PHP
                    }
                    $paketDurasi = max(1, (int)$paketRow['durasi_hari']); // Eksekusi instruksi backend PHP
                    $unitDaily = (float)$paketRow['harga_paket'] / $paketDurasi; // Eksekusi instruksi backend PHP
                    $subtotal = $unitDaily * $jumlah * $durasiHari; // Eksekusi instruksi backend PHP
                    $dailySum += $unitDaily * $jumlah; // Eksekusi instruksi backend PHP
                    $preparedDetails[] = [ // Eksekusi instruksi backend PHP
                        'id_alat' => null, // Eksekusi instruksi backend PHP
                        'id_paket' => $idPaket, // Eksekusi instruksi backend PHP
                        'jumlah' => $jumlah, // Eksekusi instruksi backend PHP
                        'subtotal' => $subtotal, // Eksekusi instruksi backend PHP
                    ];
                }
            }

            $totalHarga = $dailySum * $durasiHari; // Eksekusi instruksi backend PHP

            // Update user contact details
            $pdo->prepare('UPDATE users SET no_hp = ?, alamat = ? WHERE id_user = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                ->execute([$noHp, $alamat, $user['id_user']]); // Jalankan query SQL dengan parameter yang diikat

            $insTx = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'INSERT INTO transaksi_sewa (id_user, tanggal_sewa, durasi_hari, total_harga, status, no_hp_penyewa, alamat_pengiriman)
                 VALUES (?, ?, ?, ?, "belum_bayar", ?, ?)'
            );
            $insTx->execute([ // Jalankan query SQL dengan parameter yang diikat
                $user['id_user'], // Eksekusi instruksi backend PHP
                $tanggalSewa, // Eksekusi instruksi backend PHP
                $durasiHari, // Eksekusi instruksi backend PHP
                $totalHarga, // Eksekusi instruksi backend PHP
                $noHp, // Eksekusi instruksi backend PHP
                $alamat, // Eksekusi instruksi backend PHP
            ]);
            $idTransaksi = (int)$pdo->lastInsertId(); // Eksekusi instruksi backend PHP

            $insDet = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'INSERT INTO detail_transaksi (id_transaksi, id_alat, id_paket, jumlah, subtotal) VALUES (?, ?, ?, ?, ?)' // Eksekusi instruksi backend PHP
            );
            foreach ($preparedDetails as $det) { // Perulangan memproses setiap baris data
                $insDet->execute([ // Jalankan query SQL dengan parameter yang diikat
                    $idTransaksi, // Eksekusi instruksi backend PHP
                    $det['id_alat'], // Eksekusi instruksi backend PHP
                    $det['id_paket'], // Eksekusi instruksi backend PHP
                    $det['jumlah'], // Eksekusi instruksi backend PHP
                    $det['subtotal'], // Eksekusi instruksi backend PHP
                ]);
            }

            $pdo->commit(); // Simpan permanen seluruh perubahan transaksi database

            $fetch = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t JOIN users u ON u.id_user = t.id_user WHERE t.id_transaksi = ?'
            );
            $fetch->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            $hydrated = hydrateTransactions($pdo, $fetch->fetchAll()); // Ambil baris hasil query dari database MySQL

            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => 'Pengajuan sewa berhasil disimpan. Silakan lakukan pembayaran dan unggah bukti.', // Eksekusi instruksi backend PHP
                'transaksi' => $hydrated[0], // Eksekusi instruksi backend PHP
            ], 201); // Eksekusi instruksi backend PHP
        } catch (Throwable $txErr) { // Tangani error dan kembalikan respon JSON error
            if ($pdo->inTransaction()) { // Pengecekan kondisi logika endpoint
                $pdo->rollBack(); // Batalkan perubahan database jika terjadi kegagalan
            }
            jsonError($txErr->getMessage(), 400); // Kirim pesan error berformat JSON ke aplikasi
        }
    }

    // 2. Penyewa mengunggah bukti pembayaran (Upload Bukti Pembayaran)
    if ($action === 'upload_bukti') { // Pengecekan kondisi logika endpoint
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account')); // Eksekusi instruksi backend PHP
        $buktiInput = trim((string)($in['bukti_bayar'] ?? '')); // Eksekusi instruksi backend PHP

        if ($idTransaksi <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID transaksi tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($buktiInput === '') { // Pengecekan kondisi logika endpoint
            jsonError('Mohon unggah foto atau tangkapan layar bukti pembayaran terlebih dahulu.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // Pengecekan kondisi logika endpoint
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'bukti_' . $idTransaksi); // Simpan gambar Base64 dari aplikasi ke folder uploads/

        $upd = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_bayar = ?, waktu_bayar = NOW(), status = "menunggu_verifikasi"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]); // Jalankan query SQL dengan parameter yang diikat

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'message' => 'Bukti pembayaran berhasil diunggah dan menunggu verifikasi Admin.', // Eksekusi instruksi backend PHP
            'bukti_bayar' => $buktiPath, // Eksekusi instruksi backend PHP
        ]);
    }

    // 3. Admin memverifikasi pembayaran (Verifikasi Transaksi & Pembayaran)
    if ($action === 'verifikasi_pembayaran') { // Pengecekan kondisi logika endpoint
        if ($user['role'] !== 'admin') { // Pengecekan kondisi logika endpoint
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }

        if ($keputusan === 'tolak') { // Pengecekan kondisi logika endpoint
            $pdo->beginTransaction(); // Mulai transaksi database agar perubahan bersifat atomik
            $pdo->prepare('UPDATE transaksi_sewa SET status = "ditolak" WHERE id_transaksi = ?')->execute([$idTransaksi]); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            // Restore stock when rejected
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            $dets->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            foreach ($dets->fetchAll() as $d) { // Ambil baris hasil query dari database MySQL
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // Jalankan query SQL dengan parameter yang diikat
            }
            $pdo->commit(); // Simpan permanen seluruh perubahan transaksi database
            jsonResponse(['ok' => true, 'message' => 'Pembayaran ditolak dan stok alat telah dikembalikan.']); // Kirim hasil respon sukses berformat JSON ke aplikasi
        } else { // Eksekusi instruksi backend PHP
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dipesan" WHERE id_transaksi = ?')->execute([$idTransaksi]); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            jsonResponse(['ok' => true, 'message' => 'Pembayaran terverifikasi. Status pesanan kini "dipesan".']); // Kirim hasil respon sukses berformat JSON ke aplikasi
        }
    }

    // 4. Admin mengambil foto kondisi & memajukan status bertahap (dipesan -> disewa -> dikembalikan)
    // 4. Admin mengambil foto kondisi alat & memajukan status sewa (otomatis hitung denda jika terlambat)
    if ($action === 'update_kondisi') { // Pengecekan kondisi logika endpoint
        if ($user['role'] !== 'admin') { // Pengecekan kondisi logika endpoint
            jsonError('Hanya Admin yang dapat mengunggah foto kondisi & mengubah status sewa.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        $statusKondisi = trim((string)($in['status_kondisi'] ?? 'Baik')); // Eksekusi instruksi backend PHP
        $catatan = trim((string)($in['catatan'] ?? '')); // Eksekusi instruksi backend PHP
        $fotoInput = trim((string)($in['foto_kondisi'] ?? '')); // Eksekusi instruksi backend PHP

        if ($idTransaksi <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID transaksi tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($fotoInput === '') { // Pengecekan kondisi logika endpoint
            jsonError('Foto kondisi alat wajib diambil atau diunggah.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $chk = $pdo->prepare('SELECT *, GREATEST(0, DATEDIFF(CURDATE(), DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY))) AS late_days FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }

        $currentStatus = (string)$tx['status']; // Eksekusi instruksi backend PHP
        $dendaNominal = 0.0; // Eksekusi instruksi backend PHP
        if ($currentStatus === 'dipesan') { // Jika baru serah terima awal, status naik ke disewa
            $nextStatus = 'disewa'; // Eksekusi instruksi backend PHP
            $stageLabel = 'Serah Terima (' . $statusKondisi . ')'; // Eksekusi instruksi backend PHP
        } elseif ($currentStatus === 'disewa') { // Jika pengembalian alat, cek apakah melewati jatuh tempo
            $lateDays = (int)($tx['late_days'] ?? 0); // Hitung selisih hari keterlambatan
            if ($lateDays > 0) { // Pengecekan kondisi logika endpoint
                $dailyRate = (float)$tx['total_harga'] / max(1, (int)$tx['durasi_hari']); // Tarif sewa per hari
                $dendaNominal = round($dailyRate * $lateDays, 0); // Total denda = tarif harian x hari terlambat
                $nextStatus = 'menunggu_denda'; // Wajib bayar denda dulu sebelum status bisa selesai
                $stageLabel = 'Pengembalian Terlambat ' . $lateDays . ' Hari (' . $statusKondisi . ')'; // Eksekusi instruksi backend PHP
            } else { // Eksekusi instruksi backend PHP
                $nextStatus = 'dikembalikan'; // Tepat waktu -> langsung selesai & stok akan dikembalikan
                $stageLabel = 'Pengembalian (' . $statusKondisi . ')'; // Eksekusi instruksi backend PHP
            }
        } else { // Eksekusi instruksi backend PHP
            jsonError("Status saat ini ({$currentStatus}) tidak dapat dimajukan melalui kamera kondisi."); // Kirim pesan error berformat JSON ke aplikasi
        }

        $fotoPath = saveBase64Image($fotoInput, 'kondisi', 'kondisi_' . $idTransaksi); // Simpan gambar Base64 dari aplikasi ke folder uploads/

        $pdo->beginTransaction(); // Mulai transaksi database agar perubahan bersifat atomik
        try { // Blok eksekusi aman untuk menangkap error server
            // Find primary id_alat if any
            $detStmt = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            $detStmt->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            $detRows = $detStmt->fetchAll(); // Ambil baris hasil query dari database MySQL
            $primaryIdAlat = null; // Eksekusi instruksi backend PHP
            foreach ($detRows as $dr) { // Perulangan memproses setiap baris data
                if ($dr['id_alat'] !== null) { // Pengecekan kondisi logika endpoint
                    $primaryIdAlat = (int)$dr['id_alat']; // Eksekusi instruksi backend PHP
                    break; // Eksekusi instruksi backend PHP
                }
            }

            $insKondisi = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'INSERT INTO riwayat_kondisi (id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu)
                 VALUES (?, ?, ?, ?, ?, NOW())'
            );
            $insKondisi->execute([ // Jalankan query SQL dengan parameter yang diikat
                $idTransaksi, // Eksekusi instruksi backend PHP
                $primaryIdAlat, // Eksekusi instruksi backend PHP
                $stageLabel, // Eksekusi instruksi backend PHP
                $fotoPath, // Eksekusi instruksi backend PHP
                $catatan !== '' ? $catatan : "Kondisi alat: {$statusKondisi}", // Eksekusi instruksi backend PHP
            ]);

            if ($nextStatus === 'menunggu_denda') { // Pengecekan kondisi logika endpoint
                $pdo->prepare('UPDATE transaksi_sewa SET status = ?, denda_nominal = ? WHERE id_transaksi = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    ->execute([$nextStatus, $dendaNominal, $idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            } else { // Eksekusi instruksi backend PHP
                $pdo->prepare('UPDATE transaksi_sewa SET status = ? WHERE id_transaksi = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    ->execute([$nextStatus, $idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            }

            // Restore stock upon tool return
            if ($nextStatus === 'dikembalikan') { // Pengecekan kondisi logika endpoint
                foreach ($detRows as $dr) { // Perulangan memproses setiap baris data
                    if ($dr['id_alat'] !== null) { // Pengecekan kondisi logika endpoint
                        $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                            ->execute([(int)$dr['jumlah'], (int)$dr['id_alat']]); // Jalankan query SQL dengan parameter yang diikat
                    }
                }
            }

            $pdo->commit(); // Simpan permanen seluruh perubahan transaksi database
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => "Foto kondisi tersimpan dan status berubah menjadi \"{$nextStatus}\".", // Eksekusi instruksi backend PHP
                'next_status' => $nextStatus, // Eksekusi instruksi backend PHP
                'foto_kondisi' => $fotoPath, // Eksekusi instruksi backend PHP
            ]);
        } catch (Throwable $err) { // Tangani error dan kembalikan respon JSON error
            if ($pdo->inTransaction()) { // Pengecekan kondisi logika endpoint
                $pdo->rollBack(); // Batalkan perubahan database jika terjadi kegagalan
            }
            jsonError('Gagal menyimpan riwayat kondisi: ' . $err->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
        }
    }

    // 5. Penyewa / Admin membatalkan transaksi yang belum dibayar atau ditolak -> pulihkan stok
    if ($action === 'cancel') { // Pengecekan kondisi logika endpoint
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        if ($idTransaksi <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID transaksi tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // Pengecekan kondisi logika endpoint
            jsonError('Anda tidak berhak membatalkan transaksi ini.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }
        if (!in_array($tx['status'], ['belum_bayar', 'ditolak'], true)) { // Pengecekan kondisi logika endpoint
            jsonError('Hanya pesanan berstatus Belum Bayar atau Ditolak yang dapat dibatalkan.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $pdo->beginTransaction(); // Mulai transaksi database agar perubahan bersifat atomik
        try { // Blok eksekusi aman untuk menangkap error server
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dibatalkan" WHERE id_transaksi = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                ->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            $dets->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            foreach ($dets->fetchAll() as $d) { // Ambil baris hasil query dari database MySQL
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // Jalankan query SQL dengan parameter yang diikat
            }
            $pdo->commit(); // Simpan permanen seluruh perubahan transaksi database
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => 'Pesanan berhasil dibatalkan dan stok alat telah dikembalikan.', // Eksekusi instruksi backend PHP
            ]);
        } catch (Throwable $err) { // Tangani error dan kembalikan respon JSON error
            if ($pdo->inTransaction()) { // Pengecekan kondisi logika endpoint
                $pdo->rollBack(); // Batalkan perubahan database jika terjadi kegagalan
            }
            jsonError('Gagal membatalkan pesanan: ' . $err->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
        }
    }

    // 6. Penyewa mengunggah bukti pembayaran denda keterlambatan
    if ($action === 'upload_bukti_denda') { // Pengecekan kondisi logika endpoint
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account')); // Eksekusi instruksi backend PHP
        $buktiInput = trim((string)($in['bukti_denda'] ?? $in['bukti_bayar'] ?? '')); // Eksekusi instruksi backend PHP

        if ($idTransaksi <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID transaksi tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($buktiInput === '') { // Pengecekan kondisi logika endpoint
            jsonError('Mohon unggah bukti pembayaran denda terlebih dahulu.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // Pengecekan kondisi logika endpoint
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ((string)$tx['status'] !== 'menunggu_denda') { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi ini tidak sedang menunggu pembayaran denda.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'denda_' . $idTransaksi); // Simpan gambar Base64 dari aplikasi ke folder uploads/

        $upd = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_denda = ?, waktu_bayar = NOW(), status = "verifikasi_denda"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]); // Jalankan query SQL dengan parameter yang diikat

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'message' => 'Bukti pembayaran denda berhasil diunggah dan menunggu verifikasi Admin.', // Eksekusi instruksi backend PHP
            'bukti_denda' => $buktiPath, // Eksekusi instruksi backend PHP
        ]);
    }

    // 7. Admin memverifikasi pembayaran denda -> selesaikan pesanan & kembalikan stok
    if ($action === 'verifikasi_denda') { // Pengecekan kondisi logika endpoint
        if ($user['role'] !== 'admin') { // Pengecekan kondisi logika endpoint
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran denda.', 403); // Kirim pesan error berformat JSON ke aplikasi
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // Eksekusi instruksi backend PHP
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
        $tx = $chk->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$tx) { // Pengecekan kondisi logika endpoint
            jsonError('Transaksi tidak ditemukan.', 404); // Kirim pesan error berformat JSON ke aplikasi
        }

        if ($keputusan === 'tolak') { // Pengecekan kondisi logika endpoint
            $pdo->prepare('UPDATE transaksi_sewa SET status = "menunggu_denda" WHERE id_transaksi = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                ->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => 'Pembayaran denda ditolak. Penyewa diminta mengunggah bukti pembayaran denda yang valid.', // Eksekusi instruksi backend PHP
            ]);
        } else { // Eksekusi instruksi backend PHP
            $pdo->beginTransaction(); // Mulai transaksi database agar perubahan bersifat atomik
            try { // Blok eksekusi aman untuk menangkap error server
                $pdo->prepare('UPDATE transaksi_sewa SET status = "dikembalikan" WHERE id_transaksi = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    ->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
                $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
                $dets->execute([$idTransaksi]); // Jalankan query SQL dengan parameter yang diikat
                foreach ($dets->fetchAll() as $d) { // Ambil baris hasil query dari database MySQL
                    $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // Siapkan query SQL aman (prepared statement) anti SQL Injection
                        ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // Jalankan query SQL dengan parameter yang diikat
                }
                $pdo->commit(); // Simpan permanen seluruh perubahan transaksi database
                jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                    'ok' => true, // Eksekusi instruksi backend PHP
                    'message' => 'Pembayaran denda disetujui. Pesanan selesai dan stok alat telah dikembalikan.', // Eksekusi instruksi backend PHP
                ]);
            } catch (Throwable $err) { // Tangani error dan kembalikan respon JSON error
                if ($pdo->inTransaction()) { // Pengecekan kondisi logika endpoint
                    $pdo->rollBack(); // Batalkan perubahan database jika terjadi kegagalan
                }
                jsonError('Gagal menyelesaikan verifikasi denda: ' . $err->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
            }
        }
    }

    jsonError('Aksi transaksi tidak dikenali.', 404); // Kirim pesan error berformat JSON ke aplikasi
} catch (Throwable $e) { // Tangani error dan kembalikan respon JSON error
    jsonError('Kesalahan server transaksi: ' . $e->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
}
