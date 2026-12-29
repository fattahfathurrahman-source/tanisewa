<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // Muat file konfigurasi dan helper utama API

try { // Blok eksekusi aman untuk menangkap error server
    $pdo = getPdo(); // Buka koneksi PDO ke database MySQL

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // Pengecekan kondisi logika endpoint
        $kategori = $pdo->query('SELECT id_kategori, nama_kategori FROM kategori_alat ORDER BY id_kategori ASC')->fetchAll(); // Ambil baris hasil query dari database MySQL
        foreach ($kategori as &$kat) { // Perulangan memproses setiap baris data
            $kat['id_kategori'] = (int)$kat['id_kategori']; // Eksekusi instruksi backend PHP
        }

        $alatRows = $pdo->query( // Eksekusi instruksi backend PHP
            'SELECT a.id_alat, a.id_kategori, k.nama_kategori, a.nama_alat, a.harga_sewa, a.stok, a.gambar, a.deskripsi
             FROM alat a
             JOIN kategori_alat k ON k.id_kategori = a.id_kategori
             ORDER BY a.id_alat DESC'
        )->fetchAll(); // Ambil baris hasil query dari database MySQL
        foreach ($alatRows as &$a) { // Perulangan memproses setiap baris data
            $a['id_alat'] = (int)$a['id_alat']; // Eksekusi instruksi backend PHP
            $a['id_kategori'] = (int)$a['id_kategori']; // Eksekusi instruksi backend PHP
            $a['harga_sewa'] = (float)$a['harga_sewa']; // Eksekusi instruksi backend PHP
            $a['stok'] = (int)$a['stok']; // Eksekusi instruksi backend PHP
        }

        $paketRows = $pdo->query( // Eksekusi instruksi backend PHP
            'SELECT p.id_paket, p.id_kategori, COALESCE(k.nama_kategori, "Umum") AS nama_kategori,
                    p.nama_paket, p.durasi_hari, p.harga_paket, p.gambar, p.deskripsi
             FROM paket_sewa p
             LEFT JOIN kategori_alat k ON k.id_kategori = p.id_kategori
             ORDER BY p.id_paket DESC'
        )->fetchAll(); // Ambil baris hasil query dari database MySQL
        foreach ($paketRows as &$p) { // Perulangan memproses setiap baris data
            $p['id_paket'] = (int)$p['id_paket']; // Eksekusi instruksi backend PHP
            $p['id_kategori'] = $p['id_kategori'] !== null ? (int)$p['id_kategori'] : null; // Eksekusi instruksi backend PHP
            $p['durasi_hari'] = (int)$p['durasi_hari']; // Eksekusi instruksi backend PHP
            $p['harga_paket'] = (float)$p['harga_paket']; // Eksekusi instruksi backend PHP
        }

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'kategori' => $kategori, // Eksekusi instruksi backend PHP
            'alat' => $alatRows, // Eksekusi instruksi backend PHP
            'paket' => $paketRows, // Eksekusi instruksi backend PHP
        ]);
    }

    // Mutating master data requires Admin role
    requireAuth($pdo, 'admin'); // Verifikasi token login user yang sedang mengakses API
    $action = $_GET['action'] ?? ''; // Eksekusi instruksi backend PHP
    $in = readJsonInput(); // Baca dan parse data JSON yang dikirim dari aplikasi

    if ($action === 'save_alat') { // Pengecekan kondisi logika endpoint
        $idAlat = isset($in['id_alat']) && (int)$in['id_alat'] > 0 ? (int)$in['id_alat'] : null; // Eksekusi instruksi backend PHP
        $idKategori = (int)($in['id_kategori'] ?? 1); // Eksekusi instruksi backend PHP
        $namaAlat = trim((string)($in['nama_alat'] ?? '')); // Eksekusi instruksi backend PHP
        $hargaSewa = (float)($in['harga_sewa'] ?? 0); // Eksekusi instruksi backend PHP
        $stok = max(0, (int)($in['stok'] ?? 0)); // Eksekusi instruksi backend PHP
        $deskripsi = trim((string)($in['deskripsi'] ?? '')); // Eksekusi instruksi backend PHP
        $gambarInput = trim((string)($in['gambar'] ?? '')); // Eksekusi instruksi backend PHP

        if ($namaAlat === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nama alat wajib diisi.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($hargaSewa <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('Harga sewa harus lebih dari Rp 0.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'alat') : null; // Simpan gambar Base64 dari aplikasi ke folder uploads/

        if ($idAlat !== null) { // Pengecekan kondisi logika endpoint
            if ($gambarPath !== null) { // Pengecekan kondisi logika endpoint
                $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, gambar = ?, deskripsi = ? WHERE id_alat = ?' // Eksekusi instruksi backend PHP
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi, $idAlat]); // Jalankan query SQL dengan parameter yang diikat
            } else { // Eksekusi instruksi backend PHP
                $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, deskripsi = ? WHERE id_alat = ?' // Eksekusi instruksi backend PHP
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $deskripsi, $idAlat]); // Jalankan query SQL dengan parameter yang diikat
            }
            jsonResponse(['ok' => true, 'message' => 'Data alat berhasil diperbarui.', 'id_alat' => $idAlat]); // Kirim hasil respon sukses berformat JSON ke aplikasi
        } else { // Eksekusi instruksi backend PHP
            $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'INSERT INTO alat (id_kategori, nama_alat, harga_sewa, stok, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)' // Eksekusi instruksi backend PHP
            );
            $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi]); // Jalankan query SQL dengan parameter yang diikat
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => 'Master alat baru berhasil ditambahkan.', // Eksekusi instruksi backend PHP
                'id_alat' => (int)$pdo->lastInsertId(), // Eksekusi instruksi backend PHP
            ], 201); // Eksekusi instruksi backend PHP
        }
    }

    if ($action === 'delete_alat') { // Pengecekan kondisi logika endpoint
        $idAlat = (int)($in['id_alat'] ?? ($_GET['id_alat'] ?? 0)); // Eksekusi instruksi backend PHP
        if ($idAlat <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID alat tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        $stmt = $pdo->prepare('DELETE FROM alat WHERE id_alat = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $stmt->execute([$idAlat]); // Jalankan query SQL dengan parameter yang diikat
        jsonResponse(['ok' => true, 'message' => 'Data alat berhasil dihapus.']); // Kirim hasil respon sukses berformat JSON ke aplikasi
    }

    if ($action === 'save_paket') { // Pengecekan kondisi logika endpoint
        $idPaket = isset($in['id_paket']) && (int)$in['id_paket'] > 0 ? (int)$in['id_paket'] : null; // Eksekusi instruksi backend PHP
        $idKategori = isset($in['id_kategori']) && (int)$in['id_kategori'] > 0 ? (int)$in['id_kategori'] : null; // Eksekusi instruksi backend PHP
        $namaPaket = trim((string)($in['nama_paket'] ?? '')); // Eksekusi instruksi backend PHP
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1)); // Eksekusi instruksi backend PHP
        $hargaPaket = (float)($in['harga_paket'] ?? 0); // Eksekusi instruksi backend PHP
        $deskripsi = trim((string)($in['deskripsi'] ?? '')); // Eksekusi instruksi backend PHP
        $gambarInput = trim((string)($in['gambar'] ?? '')); // Eksekusi instruksi backend PHP

        if ($namaPaket === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nama paket sewa wajib diisi.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($hargaPaket <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('Harga paket harus lebih dari Rp 0.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'paket') : null; // Simpan gambar Base64 dari aplikasi ke folder uploads/

        if ($idPaket !== null) { // Pengecekan kondisi logika endpoint
            if ($gambarPath !== null) { // Pengecekan kondisi logika endpoint
                $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, gambar = ?, deskripsi = ? WHERE id_paket = ?' // Eksekusi instruksi backend PHP
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi, $idPaket]); // Jalankan query SQL dengan parameter yang diikat
            } else { // Eksekusi instruksi backend PHP
                $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, deskripsi = ? WHERE id_paket = ?' // Eksekusi instruksi backend PHP
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $deskripsi, $idPaket]); // Jalankan query SQL dengan parameter yang diikat
            }
            jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil diperbarui.', 'id_paket' => $idPaket]); // Kirim hasil respon sukses berformat JSON ke aplikasi
        } else { // Eksekusi instruksi backend PHP
            $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'INSERT INTO paket_sewa (id_kategori, nama_paket, durasi_hari, harga_paket, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)' // Eksekusi instruksi backend PHP
            );
            $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi]); // Jalankan query SQL dengan parameter yang diikat
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'message' => 'Master paket baru berhasil ditambahkan.', // Eksekusi instruksi backend PHP
                'id_paket' => (int)$pdo->lastInsertId(), // Eksekusi instruksi backend PHP
            ], 201); // Eksekusi instruksi backend PHP
        }
    }

    if ($action === 'delete_paket') { // Pengecekan kondisi logika endpoint
        $idPaket = (int)($in['id_paket'] ?? ($_GET['id_paket'] ?? 0)); // Eksekusi instruksi backend PHP
        if ($idPaket <= 0) { // Pengecekan kondisi logika endpoint
            jsonError('ID paket tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        $stmt = $pdo->prepare('DELETE FROM paket_sewa WHERE id_paket = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $stmt->execute([$idPaket]); // Jalankan query SQL dengan parameter yang diikat
        jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil dihapus.']); // Kirim hasil respon sukses berformat JSON ke aplikasi
    }

    if ($action === 'save_kategori') { // Pengecekan kondisi logika endpoint
        $namaKat = trim((string)($in['nama_kategori'] ?? '')); // Eksekusi instruksi backend PHP
        if ($namaKat === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nama kategori wajib diisi.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        $stmt = $pdo->prepare('INSERT INTO kategori_alat (nama_kategori) VALUES (?)'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $stmt->execute([$namaKat]); // Jalankan query SQL dengan parameter yang diikat
        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'id_kategori' => (int)$pdo->lastInsertId(), // Eksekusi instruksi backend PHP
            'nama_kategori' => $namaKat, // Eksekusi instruksi backend PHP
        ], 201); // Eksekusi instruksi backend PHP
    }

    jsonError('Aksi katalog tidak dikenali.', 404); // Kirim pesan error berformat JSON ke aplikasi
} catch (Throwable $e) { // Tangani error dan kembalikan respon JSON error
    jsonError('Kesalahan server katalog: ' . $e->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
}
