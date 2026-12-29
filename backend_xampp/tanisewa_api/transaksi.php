<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // panggil file pengaturan koneksi database

/**
 * Hydrates detail_transaksi and riwayat_kondisi for a list of transaksi_sewa rows.
 */
function hydrateTransactions(PDO $pdo, array $txRows): array { // buat fungsi bantu hydrateTransactions
    if (empty($txRows)) { // cek kondisi sebelum lanjut
        return []; // kembalikan hasil fungsinya
    }
    $ids = array_map(fn($r) => (int)$r['id_transaksi'], $txRows); // olah isi variabel $ids
    $placeholders = implode(',', array_fill(0, count($ids), '?')); // olah isi variabel $placeholders

    $detailStmt = $pdo->prepare( // siapkan perintah SQL ke database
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
    $detailStmt->execute($ids); // jalankan perintah SQL tadi dengan datanya
    $detailsByTx = []; // olah isi variabel $detailsByTx
    foreach ($detailStmt->fetchAll() as $d) { // ambil hasil datanya dari database
        $txId = (int)$d['id_transaksi']; // olah isi variabel $txId
        $detailsByTx[$txId][] = [ // olah isi variabel $detailsByTx[$txId][]
            'id_detail' => (int)$d['id_detail'], // jalankan perintah PHP ini
            'id_alat' => $d['id_alat'] !== null ? (int)$d['id_alat'] : null, // jalankan perintah PHP ini
            'id_paket' => $d['id_paket'] !== null ? (int)$d['id_paket'] : null, // jalankan perintah PHP ini
            'nama_item' => $d['nama_item'], // jalankan perintah PHP ini
            'gambar_item' => $d['gambar_item'], // jalankan perintah PHP ini
            'harga_satuan' => (float)$d['harga_satuan'], // jalankan perintah PHP ini
            'jumlah' => (int)$d['jumlah'], // jalankan perintah PHP ini
            'subtotal' => (float)$d['subtotal'], // jalankan perintah PHP ini
        ];
    }

    $kondisiStmt = $pdo->prepare( // siapkan perintah SQL ke database
        "SELECT id_riwayat, id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu
         FROM riwayat_kondisi
         WHERE id_transaksi IN ($placeholders)
         ORDER BY waktu ASC, id_riwayat ASC"
    );
    $kondisiStmt->execute($ids); // jalankan perintah SQL tadi dengan datanya
    $kondisiByTx = []; // olah isi variabel $kondisiByTx
    foreach ($kondisiStmt->fetchAll() as $k) { // ambil hasil datanya dari database
        $txId = (int)$k['id_transaksi']; // olah isi variabel $txId
        $kondisiByTx[$txId][] = [ // olah isi variabel $kondisiByTx[$txId][]
            'id_riwayat' => (int)$k['id_riwayat'], // jalankan perintah PHP ini
            'id_alat' => $k['id_alat'] !== null ? (int)$k['id_alat'] : null, // jalankan perintah PHP ini
            'status_kondisi' => $k['status_kondisi'], // jalankan perintah PHP ini
            'foto_kondisi' => $k['foto_kondisi'], // jalankan perintah PHP ini
            'catatan' => (string)($k['catatan'] ?? ''), // jalankan perintah PHP ini
            'waktu' => $k['waktu'], // jalankan perintah PHP ini
        ];
    }

    $result = []; // olah isi variabel $result
    foreach ($txRows as $r) { // ulang untuk setiap baris data
        $txId = (int)$r['id_transaksi']; // olah isi variabel $txId
        $result[] = [ // olah isi variabel $result[]
            'id_transaksi' => $txId, // jalankan perintah PHP ini
            'id_user' => (int)$r['id_user'], // jalankan perintah PHP ini
            'nama_penyewa' => $r['nama_penyewa'], // jalankan perintah PHP ini
            'email_penyewa' => $r['email_penyewa'], // jalankan perintah PHP ini
            'tanggal_sewa' => $r['tanggal_sewa'], // jalankan perintah PHP ini
            'durasi_hari' => (int)$r['durasi_hari'], // jalankan perintah PHP ini
            'total_harga' => (float)$r['total_harga'], // jalankan perintah PHP ini
            'status' => $r['status'], // jalankan perintah PHP ini
            'metode_bayar' => (string)($r['metode_bayar'] ?? ''), // jalankan perintah PHP ini
            'bukti_bayar' => $r['bukti_bayar'], // jalankan perintah PHP ini
            'denda_nominal' => (float)($r['denda_nominal'] ?? 0), // jalankan perintah PHP ini
            'bukti_denda' => $r['bukti_denda'], // jalankan perintah PHP ini
            'no_hp_penyewa' => (string)($r['no_hp_penyewa'] ?? $r['user_hp'] ?? ''), // jalankan perintah PHP ini
            'alamat_pengiriman' => (string)($r['alamat_pengiriman'] ?? $r['user_alamat'] ?? ''), // jalankan perintah PHP ini
            'waktu_bayar' => $r['waktu_bayar'], // jalankan perintah PHP ini
            'created_at' => $r['created_at'], // jalankan perintah PHP ini
            'details' => $detailsByTx[$txId] ?? [], // jalankan perintah PHP ini
            'riwayat_kondisi' => $kondisiByTx[$txId] ?? [], // jalankan perintah PHP ini
        ];
    }
    return $result; // kembalikan hasil fungsinya
}

try { // coba jalankan perintah di bawah ini
    $pdo = getPdo(); // buka sambungan ke database MySQL
    $user = requireAuth($pdo); // pastikan user sudah login dan tokennya sah

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // cek kondisi sebelum lanjut
        $action = $_GET['action'] ?? ''; // olah isi variabel $action
        if ($action === 'laporan') { // cek kondisi sebelum lanjut
            if ($user['role'] !== 'admin') { // cek kondisi sebelum lanjut
                jsonError('Hanya Admin yang dapat mengakses laporan pendapatan.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
            }
            $summaryStmt = $pdo->query( // olah isi variabel $summaryStmt
                "SELECT
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN total_harga ELSE 0 END), 0) AS total_pendapatan,
                    COALESCE(SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan')
                                       AND YEAR(COALESCE(waktu_bayar, created_at)) = YEAR(CURDATE())
                                       AND MONTH(COALESCE(waktu_bayar, created_at)) = MONTH(CURDATE())
                                      THEN total_harga ELSE 0 END), 0) AS pendapatan_bulan_ini,
                    SUM(CASE WHEN status IN ('dipesan','disewa','dikembalikan') THEN 1 ELSE 0 END) AS total_transaksi_lunas,
                    SUM(CASE WHEN status = 'disewa' AND DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY) < CURDATE() THEN 1 ELSE 0 END) AS total_terlambat
                 FROM transaksi_sewa"
            )->fetch(); // ambil hasil datanya dari database

            $topItems = $pdo->query( // olah isi variabel $topItems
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
            )->fetchAll(); // ambil hasil datanya dari database

            foreach ($topItems as &$ti) { // ulang untuk setiap baris data
                $ti['total_unit'] = (int)$ti['total_unit']; // olah isi variabel $ti['total_unit']
                $ti['total_order'] = (int)$ti['total_order']; // olah isi variabel $ti['total_order']
                $ti['total_omzet'] = (float)$ti['total_omzet']; // olah isi variabel $ti['total_omzet']
            }

            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'laporan' => [ // jalankan perintah PHP ini
                    'total_pendapatan' => (float)($summaryStmt['total_pendapatan'] ?? 0), // jalankan perintah PHP ini
                    'pendapatan_bulan_ini' => (float)($summaryStmt['pendapatan_bulan_ini'] ?? 0), // jalankan perintah PHP ini
                    'total_transaksi_lunas' => (int)($summaryStmt['total_transaksi_lunas'] ?? 0), // jalankan perintah PHP ini
                    'total_terlambat' => (int)($summaryStmt['total_terlambat'] ?? 0), // jalankan perintah PHP ini
                    'top_items' => $topItems, // jalankan perintah PHP ini
                ],
            ]);
        }

        if ($user['role'] === 'admin') { // cek kondisi sebelum lanjut
            $stmt = $pdo->query( // olah isi variabel $stmt
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 ORDER BY t.id_transaksi DESC'
            );
            $rows = $stmt->fetchAll(); // ambil hasil datanya dari database
        } else { // jalankan perintah PHP ini
            $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t
                 JOIN users u ON u.id_user = t.id_user
                 WHERE t.id_user = ?
                 ORDER BY t.id_transaksi DESC'
            );
            $stmt->execute([$user['id_user']]); // jalankan perintah SQL tadi dengan datanya
            $rows = $stmt->fetchAll(); // ambil hasil datanya dari database
        }

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'transaksi' => hydrateTransactions($pdo, $rows), // jalankan perintah PHP ini
        ]);
    }

    $action = $_GET['action'] ?? ''; // olah isi variabel $action
    $in = readJsonInput(); // ambil data JSON yang dikirim dari aplikasi

    // 1. Penyewa mengajukan sewa baru (Ajukan Sewa)
    if ($action === 'create') { // cek kondisi sebelum lanjut
        $tanggalSewa = trim((string)($in['tanggal_sewa'] ?? date('Y-m-d'))); // olah isi variabel $tanggalSewa
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1)); // olah isi variabel $durasiHari
        $noHp = trim((string)($in['no_hp_penyewa'] ?? '')); // olah isi variabel $noHp
        $alamat = trim((string)($in['alamat_pengiriman'] ?? '')); // olah isi variabel $alamat
        $items = $in['items'] ?? []; // olah isi variabel $items

        if (!is_array($items) || count($items) === 0) { // cek kondisi sebelum lanjut
            jsonError('Pilih minimal 1 alat atau paket untuk disewa.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($noHp === '' || $alamat === '') { // cek kondisi sebelum lanjut
            jsonError('Nomor HP dan alamat lahan/pengiriman wajib diisi.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $pdo->beginTransaction(); // mulai transaksi database biar aman kalau gagal di tengah
        try { // coba jalankan perintah di bawah ini
            $dailySum = 0.0; // olah isi variabel $dailySum
            $preparedDetails = []; // olah isi variabel $preparedDetails

            foreach ($items as $it) { // ulang untuk setiap baris data
                $idAlat = isset($it['id_alat']) && (int)$it['id_alat'] > 0 ? (int)$it['id_alat'] : null; // olah isi variabel $idAlat
                $idPaket = isset($it['id_paket']) && (int)$it['id_paket'] > 0 ? (int)$it['id_paket'] : null; // olah isi variabel $idPaket
                $jumlah = max(1, (int)($it['jumlah'] ?? 1)); // olah isi variabel $jumlah

                if ($idAlat !== null) { // cek kondisi sebelum lanjut
                    $lock = $pdo->prepare('SELECT id_alat, nama_alat, harga_sewa, stok FROM alat WHERE id_alat = ? FOR UPDATE'); // siapkan perintah SQL ke database
                    $lock->execute([$idAlat]); // jalankan perintah SQL tadi dengan datanya
                    $alatRow = $lock->fetch(); // ambil hasil datanya dari database
                    if (!$alatRow) { // cek kondisi sebelum lanjut
                        throw new RuntimeException('Alat tidak ditemukan di database.'); // jalankan perintah PHP ini
                    }
                    if ((int)$alatRow['stok'] < $jumlah) { // cek kondisi sebelum lanjut
                        throw new RuntimeException("Stok {$alatRow['nama_alat']} tidak mencukupi (tersisa {$alatRow['stok']} unit)."); // jalankan perintah PHP ini
                    }
                    $pdo->prepare('UPDATE alat SET stok = stok - ? WHERE id_alat = ?')->execute([$jumlah, $idAlat]); // siapkan perintah SQL ke database
                    $unitDaily = (float)$alatRow['harga_sewa']; // olah isi variabel $unitDaily
                    $subtotal = $unitDaily * $jumlah * $durasiHari; // olah isi variabel $subtotal
                    $dailySum += $unitDaily * $jumlah; // olah isi variabel $dailySum +
                    $preparedDetails[] = [ // olah isi variabel $preparedDetails[]
                        'id_alat' => $idAlat, // jalankan perintah PHP ini
                        'id_paket' => null, // jalankan perintah PHP ini
                        'jumlah' => $jumlah, // jalankan perintah PHP ini
                        'subtotal' => $subtotal, // jalankan perintah PHP ini
                    ];
                } elseif ($idPaket !== null) { // cek kondisi sebelum lanjut
                    $pStmt = $pdo->prepare('SELECT id_paket, nama_paket, durasi_hari, harga_paket FROM paket_sewa WHERE id_paket = ?'); // siapkan perintah SQL ke database
                    $pStmt->execute([$idPaket]); // jalankan perintah SQL tadi dengan datanya
                    $paketRow = $pStmt->fetch(); // ambil hasil datanya dari database
                    if (!$paketRow) { // cek kondisi sebelum lanjut
                        throw new RuntimeException('Paket sewa tidak ditemukan di database.'); // jalankan perintah PHP ini
                    }
                    $paketDurasi = max(1, (int)$paketRow['durasi_hari']); // olah isi variabel $paketDurasi
                    $unitDaily = (float)$paketRow['harga_paket'] / $paketDurasi; // olah isi variabel $unitDaily
                    $subtotal = $unitDaily * $jumlah * $durasiHari; // olah isi variabel $subtotal
                    $dailySum += $unitDaily * $jumlah; // olah isi variabel $dailySum +
                    $preparedDetails[] = [ // olah isi variabel $preparedDetails[]
                        'id_alat' => null, // jalankan perintah PHP ini
                        'id_paket' => $idPaket, // jalankan perintah PHP ini
                        'jumlah' => $jumlah, // jalankan perintah PHP ini
                        'subtotal' => $subtotal, // jalankan perintah PHP ini
                    ];
                }
            }

            $totalHarga = $dailySum * $durasiHari; // olah isi variabel $totalHarga

            // Update user contact details
            $pdo->prepare('UPDATE users SET no_hp = ?, alamat = ? WHERE id_user = ?') // siapkan perintah SQL ke database
                ->execute([$noHp, $alamat, $user['id_user']]); // jalankan perintah SQL tadi dengan datanya

            $insTx = $pdo->prepare( // siapkan perintah SQL ke database
                'INSERT INTO transaksi_sewa (id_user, tanggal_sewa, durasi_hari, total_harga, status, no_hp_penyewa, alamat_pengiriman)
                 VALUES (?, ?, ?, ?, "belum_bayar", ?, ?)'
            );
            $insTx->execute([ // jalankan perintah SQL tadi dengan datanya
                $user['id_user'], // olah isi variabel $user['id_user'],
                $tanggalSewa, // olah isi variabel $tanggalSewa,
                $durasiHari, // olah isi variabel $durasiHari,
                $totalHarga, // olah isi variabel $totalHarga,
                $noHp, // olah isi variabel $noHp,
                $alamat, // olah isi variabel $alamat,
            ]);
            $idTransaksi = (int)$pdo->lastInsertId(); // olah isi variabel $idTransaksi

            $insDet = $pdo->prepare( // siapkan perintah SQL ke database
                'INSERT INTO detail_transaksi (id_transaksi, id_alat, id_paket, jumlah, subtotal) VALUES (?, ?, ?, ?, ?)' // jalankan perintah PHP ini
            );
            foreach ($preparedDetails as $det) { // ulang untuk setiap baris data
                $insDet->execute([ // jalankan perintah SQL tadi dengan datanya
                    $idTransaksi, // olah isi variabel $idTransaksi,
                    $det['id_alat'], // olah isi variabel $det['id_alat'],
                    $det['id_paket'], // olah isi variabel $det['id_paket'],
                    $det['jumlah'], // olah isi variabel $det['jumlah'],
                    $det['subtotal'], // olah isi variabel $det['subtotal'],
                ]);
            }

            $pdo->commit(); // simpan permanen semua perubahan ke database

            $fetch = $pdo->prepare( // siapkan perintah SQL ke database
                'SELECT t.*, u.nama AS nama_penyewa, u.email AS email_penyewa, u.no_hp AS user_hp, u.alamat AS user_alamat
                 FROM transaksi_sewa t JOIN users u ON u.id_user = t.id_user WHERE t.id_transaksi = ?'
            );
            $fetch->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            $hydrated = hydrateTransactions($pdo, $fetch->fetchAll()); // ambil hasil datanya dari database

            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => 'Pengajuan sewa berhasil disimpan. Silakan lakukan pembayaran dan unggah bukti.', // jalankan perintah PHP ini
                'transaksi' => $hydrated[0], // jalankan perintah PHP ini
            ], 201); // jalankan perintah PHP ini
        } catch (Throwable $txErr) { // kalau ada error, kirim pesan gagalnya
            if ($pdo->inTransaction()) { // cek kondisi sebelum lanjut
                $pdo->rollBack(); // batalkan semua perubahan kalau ada yang gagal
            }
            jsonError($txErr->getMessage(), 400); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
    }

    // 2. Penyewa mengunggah bukti pembayaran (Upload Bukti Pembayaran)
    if ($action === 'upload_bukti') { // cek kondisi sebelum lanjut
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account')); // olah isi variabel $metodeBayar
        $buktiInput = trim((string)($in['bukti_bayar'] ?? '')); // olah isi variabel $buktiInput

        if ($idTransaksi <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID transaksi tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($buktiInput === '') { // cek kondisi sebelum lanjut
            jsonError('Mohon unggah foto atau tangkapan layar bukti pembayaran terlebih dahulu.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // cek kondisi sebelum lanjut
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'bukti_' . $idTransaksi); // simpan foto kiriman aplikasi ke folder uploads

        $upd = $pdo->prepare( // siapkan perintah SQL ke database
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_bayar = ?, waktu_bayar = NOW(), status = "menunggu_verifikasi"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]); // jalankan perintah SQL tadi dengan datanya

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'message' => 'Bukti pembayaran berhasil diunggah dan menunggu verifikasi Admin.', // jalankan perintah PHP ini
            'bukti_bayar' => $buktiPath, // jalankan perintah PHP ini
        ]);
    }

    // 3. Admin memverifikasi pembayaran (Verifikasi Transaksi & Pembayaran)
    if ($action === 'verifikasi_pembayaran') { // cek kondisi sebelum lanjut
        if ($user['role'] !== 'admin') { // cek kondisi sebelum lanjut
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        if ($keputusan === 'tolak') { // cek kondisi sebelum lanjut
            $pdo->beginTransaction(); // mulai transaksi database biar aman kalau gagal di tengah
            $pdo->prepare('UPDATE transaksi_sewa SET status = "ditolak" WHERE id_transaksi = ?')->execute([$idTransaksi]); // siapkan perintah SQL ke database
            // Restore stock when rejected
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // siapkan perintah SQL ke database
            $dets->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            foreach ($dets->fetchAll() as $d) { // ambil hasil datanya dari database
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // siapkan perintah SQL ke database
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // jalankan perintah SQL tadi dengan datanya
            }
            $pdo->commit(); // simpan permanen semua perubahan ke database
            jsonResponse(['ok' => true, 'message' => 'Pembayaran ditolak dan stok alat telah dikembalikan.']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        } else { // jalankan perintah PHP ini
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dipesan" WHERE id_transaksi = ?')->execute([$idTransaksi]); // siapkan perintah SQL ke database
            jsonResponse(['ok' => true, 'message' => 'Pembayaran terverifikasi. Status pesanan kini "dipesan".']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        }
    }

    // 4. Admin mengambil foto kondisi & memajukan status bertahap (dipesan -> disewa -> dikembalikan)
    // 4. Admin mengambil foto kondisi alat & memajukan status sewa (otomatis hitung denda jika terlambat)
    if ($action === 'update_kondisi') { // cek kondisi sebelum lanjut
        if ($user['role'] !== 'admin') { // cek kondisi sebelum lanjut
            jsonError('Hanya Admin yang dapat mengunggah foto kondisi & mengubah status sewa.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        $statusKondisi = trim((string)($in['status_kondisi'] ?? 'Baik')); // olah isi variabel $statusKondisi
        $catatan = trim((string)($in['catatan'] ?? '')); // olah isi variabel $catatan
        $fotoInput = trim((string)($in['foto_kondisi'] ?? '')); // olah isi variabel $fotoInput

        if ($idTransaksi <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID transaksi tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($fotoInput === '') { // cek kondisi sebelum lanjut
            jsonError('Foto kondisi alat wajib diambil atau diunggah.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $chk = $pdo->prepare('SELECT *, GREATEST(0, DATEDIFF(CURDATE(), DATE_ADD(tanggal_sewa, INTERVAL durasi_hari DAY))) AS late_days FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $currentStatus = (string)$tx['status']; // olah isi variabel $currentStatus
        $dendaNominal = 0.0; // olah isi variabel $dendaNominal
        if ($currentStatus === 'dipesan') { // Jika baru serah terima awal, status naik ke disewa
            $nextStatus = 'disewa'; // olah isi variabel $nextStatus
            $stageLabel = 'Serah Terima (' . $statusKondisi . ')'; // olah isi variabel $stageLabel
        } elseif ($currentStatus === 'disewa') { // Jika pengembalian alat, cek apakah melewati jatuh tempo
            $lateDays = (int)($tx['late_days'] ?? 0); // Hitung selisih hari keterlambatan
            if ($lateDays > 0) { // cek kondisi sebelum lanjut
                $dailyRate = (float)$tx['total_harga'] / max(1, (int)$tx['durasi_hari']); // Tarif sewa per hari
                $dendaNominal = round($dailyRate * $lateDays, 0); // Total denda = tarif harian x hari terlambat
                $nextStatus = 'menunggu_denda'; // Wajib bayar denda dulu sebelum status bisa selesai
                $stageLabel = 'Pengembalian Terlambat ' . $lateDays . ' Hari (' . $statusKondisi . ')'; // olah isi variabel $stageLabel
            } else { // jalankan perintah PHP ini
                $nextStatus = 'dikembalikan'; // Tepat waktu -> langsung selesai & stok akan dikembalikan
                $stageLabel = 'Pengembalian (' . $statusKondisi . ')'; // olah isi variabel $stageLabel
            }
        } else { // jalankan perintah PHP ini
            jsonError("Status saat ini ({$currentStatus}) tidak dapat dimajukan melalui kamera kondisi."); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $fotoPath = saveBase64Image($fotoInput, 'kondisi', 'kondisi_' . $idTransaksi); // simpan foto kiriman aplikasi ke folder uploads

        $pdo->beginTransaction(); // mulai transaksi database biar aman kalau gagal di tengah
        try { // coba jalankan perintah di bawah ini
            // Find primary id_alat if any
            $detStmt = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ?'); // siapkan perintah SQL ke database
            $detStmt->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            $detRows = $detStmt->fetchAll(); // ambil hasil datanya dari database
            $primaryIdAlat = null; // olah isi variabel $primaryIdAlat
            foreach ($detRows as $dr) { // ulang untuk setiap baris data
                if ($dr['id_alat'] !== null) { // cek kondisi sebelum lanjut
                    $primaryIdAlat = (int)$dr['id_alat']; // olah isi variabel $primaryIdAlat
                    break; // jalankan perintah PHP ini
                }
            }

            $insKondisi = $pdo->prepare( // siapkan perintah SQL ke database
                'INSERT INTO riwayat_kondisi (id_transaksi, id_alat, status_kondisi, foto_kondisi, catatan, waktu)
                 VALUES (?, ?, ?, ?, ?, NOW())'
            );
            $insKondisi->execute([ // jalankan perintah SQL tadi dengan datanya
                $idTransaksi, // olah isi variabel $idTransaksi,
                $primaryIdAlat, // olah isi variabel $primaryIdAlat,
                $stageLabel, // olah isi variabel $stageLabel,
                $fotoPath, // olah isi variabel $fotoPath,
                $catatan !== '' ? $catatan : "Kondisi alat: {$statusKondisi}", // olah isi variabel $catatan !
            ]);

            if ($nextStatus === 'menunggu_denda') { // cek kondisi sebelum lanjut
                $pdo->prepare('UPDATE transaksi_sewa SET status = ?, denda_nominal = ? WHERE id_transaksi = ?') // siapkan perintah SQL ke database
                    ->execute([$nextStatus, $dendaNominal, $idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            } else { // jalankan perintah PHP ini
                $pdo->prepare('UPDATE transaksi_sewa SET status = ? WHERE id_transaksi = ?') // siapkan perintah SQL ke database
                    ->execute([$nextStatus, $idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            }

            // Restore stock upon tool return
            if ($nextStatus === 'dikembalikan') { // cek kondisi sebelum lanjut
                foreach ($detRows as $dr) { // ulang untuk setiap baris data
                    if ($dr['id_alat'] !== null) { // cek kondisi sebelum lanjut
                        $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // siapkan perintah SQL ke database
                            ->execute([(int)$dr['jumlah'], (int)$dr['id_alat']]); // jalankan perintah SQL tadi dengan datanya
                    }
                }
            }

            $pdo->commit(); // simpan permanen semua perubahan ke database
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => "Foto kondisi tersimpan dan status berubah menjadi \"{$nextStatus}\".", // jalankan perintah PHP ini
                'next_status' => $nextStatus, // jalankan perintah PHP ini
                'foto_kondisi' => $fotoPath, // jalankan perintah PHP ini
            ]);
        } catch (Throwable $err) { // kalau ada error, kirim pesan gagalnya
            if ($pdo->inTransaction()) { // cek kondisi sebelum lanjut
                $pdo->rollBack(); // batalkan semua perubahan kalau ada yang gagal
            }
            jsonError('Gagal menyimpan riwayat kondisi: ' . $err->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
    }

    // 5. Penyewa / Admin membatalkan transaksi yang belum dibayar atau ditolak -> pulihkan stok
    if ($action === 'cancel') { // cek kondisi sebelum lanjut
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        if ($idTransaksi <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID transaksi tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // cek kondisi sebelum lanjut
            jsonError('Anda tidak berhak membatalkan transaksi ini.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if (!in_array($tx['status'], ['belum_bayar', 'ditolak'], true)) { // cek kondisi sebelum lanjut
            jsonError('Hanya pesanan berstatus Belum Bayar atau Ditolak yang dapat dibatalkan.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $pdo->beginTransaction(); // mulai transaksi database biar aman kalau gagal di tengah
        try { // coba jalankan perintah di bawah ini
            $pdo->prepare('UPDATE transaksi_sewa SET status = "dibatalkan" WHERE id_transaksi = ?') // siapkan perintah SQL ke database
                ->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // siapkan perintah SQL ke database
            $dets->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            foreach ($dets->fetchAll() as $d) { // ambil hasil datanya dari database
                $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // siapkan perintah SQL ke database
                    ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // jalankan perintah SQL tadi dengan datanya
            }
            $pdo->commit(); // simpan permanen semua perubahan ke database
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => 'Pesanan berhasil dibatalkan dan stok alat telah dikembalikan.', // jalankan perintah PHP ini
            ]);
        } catch (Throwable $err) { // kalau ada error, kirim pesan gagalnya
            if ($pdo->inTransaction()) { // cek kondisi sebelum lanjut
                $pdo->rollBack(); // batalkan semua perubahan kalau ada yang gagal
            }
            jsonError('Gagal membatalkan pesanan: ' . $err->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
    }

    // 6. Penyewa mengunggah bukti pembayaran denda keterlambatan
    if ($action === 'upload_bukti_denda') { // cek kondisi sebelum lanjut
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        $metodeBayar = trim((string)($in['metode_bayar'] ?? 'BRI Virtual Account')); // olah isi variabel $metodeBayar
        $buktiInput = trim((string)($in['bukti_denda'] ?? $in['bukti_bayar'] ?? '')); // olah isi variabel $buktiInput

        if ($idTransaksi <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID transaksi tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($buktiInput === '') { // cek kondisi sebelum lanjut
            jsonError('Mohon unggah bukti pembayaran denda terlebih dahulu.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($user['role'] !== 'admin' && (int)$tx['id_user'] !== $user['id_user']) { // cek kondisi sebelum lanjut
            jsonError('Anda tidak berhak mengubah transaksi ini.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ((string)$tx['status'] !== 'menunggu_denda') { // cek kondisi sebelum lanjut
            jsonError('Transaksi ini tidak sedang menunggu pembayaran denda.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $buktiPath = saveBase64Image($buktiInput, 'bukti_bayar', 'denda_' . $idTransaksi); // simpan foto kiriman aplikasi ke folder uploads

        $upd = $pdo->prepare( // siapkan perintah SQL ke database
            'UPDATE transaksi_sewa
             SET metode_bayar = ?, bukti_denda = ?, waktu_bayar = NOW(), status = "verifikasi_denda"
             WHERE id_transaksi = ?'
        );
        $upd->execute([$metodeBayar, $buktiPath, $idTransaksi]); // jalankan perintah SQL tadi dengan datanya

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'message' => 'Bukti pembayaran denda berhasil diunggah dan menunggu verifikasi Admin.', // jalankan perintah PHP ini
            'bukti_denda' => $buktiPath, // jalankan perintah PHP ini
        ]);
    }

    // 7. Admin memverifikasi pembayaran denda -> selesaikan pesanan & kembalikan stok
    if ($action === 'verifikasi_denda') { // cek kondisi sebelum lanjut
        if ($user['role'] !== 'admin') { // cek kondisi sebelum lanjut
            jsonError('Hanya Admin yang dapat memverifikasi pembayaran denda.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $idTransaksi = (int)($in['id_transaksi'] ?? 0); // olah isi variabel $idTransaksi
        $keputusan = trim((string)($in['keputusan'] ?? 'setujui')); // 'setujui' | 'tolak'

        $chk = $pdo->prepare('SELECT * FROM transaksi_sewa WHERE id_transaksi = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
        $tx = $chk->fetch(); // ambil hasil datanya dari database
        if (!$tx) { // cek kondisi sebelum lanjut
            jsonError('Transaksi tidak ditemukan.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        if ($keputusan === 'tolak') { // cek kondisi sebelum lanjut
            $pdo->prepare('UPDATE transaksi_sewa SET status = "menunggu_denda" WHERE id_transaksi = ?') // siapkan perintah SQL ke database
                ->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => 'Pembayaran denda ditolak. Penyewa diminta mengunggah bukti pembayaran denda yang valid.', // jalankan perintah PHP ini
            ]);
        } else { // jalankan perintah PHP ini
            $pdo->beginTransaction(); // mulai transaksi database biar aman kalau gagal di tengah
            try { // coba jalankan perintah di bawah ini
                $pdo->prepare('UPDATE transaksi_sewa SET status = "dikembalikan" WHERE id_transaksi = ?') // siapkan perintah SQL ke database
                    ->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
                $dets = $pdo->prepare('SELECT id_alat, jumlah FROM detail_transaksi WHERE id_transaksi = ? AND id_alat IS NOT NULL'); // siapkan perintah SQL ke database
                $dets->execute([$idTransaksi]); // jalankan perintah SQL tadi dengan datanya
                foreach ($dets->fetchAll() as $d) { // ambil hasil datanya dari database
                    $pdo->prepare('UPDATE alat SET stok = stok + ? WHERE id_alat = ?') // siapkan perintah SQL ke database
                        ->execute([(int)$d['jumlah'], (int)$d['id_alat']]); // jalankan perintah SQL tadi dengan datanya
                }
                $pdo->commit(); // simpan permanen semua perubahan ke database
                jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                    'ok' => true, // jalankan perintah PHP ini
                    'message' => 'Pembayaran denda disetujui. Pesanan selesai dan stok alat telah dikembalikan.', // jalankan perintah PHP ini
                ]);
            } catch (Throwable $err) { // kalau ada error, kirim pesan gagalnya
                if ($pdo->inTransaction()) { // cek kondisi sebelum lanjut
                    $pdo->rollBack(); // batalkan semua perubahan kalau ada yang gagal
                }
                jsonError('Gagal menyelesaikan verifikasi denda: ' . $err->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
            }
        }
    }

    jsonError('Aksi transaksi tidak dikenali.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
} catch (Throwable $e) { // kalau ada error, kirim pesan gagalnya
    jsonError('Kesalahan server transaksi: ' . $e->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
}
