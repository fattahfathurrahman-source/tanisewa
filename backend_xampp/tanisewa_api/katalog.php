<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // panggil file pengaturan koneksi database

try { // coba jalankan perintah di bawah ini
    $pdo = getPdo(); // buka sambungan ke database MySQL

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // cek kondisi sebelum lanjut
        $kategori = $pdo->query('SELECT id_kategori, nama_kategori FROM kategori_alat ORDER BY id_kategori ASC')->fetchAll(); // ambil hasil datanya dari database
        foreach ($kategori as &$kat) { // ulang untuk setiap baris data
            $kat['id_kategori'] = (int)$kat['id_kategori']; // olah isi variabel $kat['id_kategori']
        }

        $alatRows = $pdo->query( // olah isi variabel $alatRows
            'SELECT a.id_alat, a.id_kategori, k.nama_kategori, a.nama_alat, a.harga_sewa, a.stok, a.gambar, a.deskripsi
             FROM alat a
             JOIN kategori_alat k ON k.id_kategori = a.id_kategori
             ORDER BY a.id_alat DESC'
        )->fetchAll(); // ambil hasil datanya dari database
        foreach ($alatRows as &$a) { // ulang untuk setiap baris data
            $a['id_alat'] = (int)$a['id_alat']; // olah isi variabel $a['id_alat']
            $a['id_kategori'] = (int)$a['id_kategori']; // olah isi variabel $a['id_kategori']
            $a['harga_sewa'] = (float)$a['harga_sewa']; // olah isi variabel $a['harga_sewa']
            $a['stok'] = (int)$a['stok']; // olah isi variabel $a['stok']
        }

        $paketRows = $pdo->query( // olah isi variabel $paketRows
            'SELECT p.id_paket, p.id_kategori, COALESCE(k.nama_kategori, "Umum") AS nama_kategori,
                    p.nama_paket, p.durasi_hari, p.harga_paket, p.gambar, p.deskripsi
             FROM paket_sewa p
             LEFT JOIN kategori_alat k ON k.id_kategori = p.id_kategori
             ORDER BY p.id_paket DESC'
        )->fetchAll(); // ambil hasil datanya dari database
        foreach ($paketRows as &$p) { // ulang untuk setiap baris data
            $p['id_paket'] = (int)$p['id_paket']; // olah isi variabel $p['id_paket']
            $p['id_kategori'] = $p['id_kategori'] !== null ? (int)$p['id_kategori'] : null; // olah isi variabel $p['id_kategori']
            $p['durasi_hari'] = (int)$p['durasi_hari']; // olah isi variabel $p['durasi_hari']
            $p['harga_paket'] = (float)$p['harga_paket']; // olah isi variabel $p['harga_paket']
        }

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'kategori' => $kategori, // jalankan perintah PHP ini
            'alat' => $alatRows, // jalankan perintah PHP ini
            'paket' => $paketRows, // jalankan perintah PHP ini
        ]);
    }

    // Mutating master data requires Admin role
    requireAuth($pdo, 'admin'); // pastikan user sudah login dan tokennya sah
    $action = $_GET['action'] ?? ''; // olah isi variabel $action
    $in = readJsonInput(); // ambil data JSON yang dikirim dari aplikasi

    if ($action === 'save_alat') { // cek kondisi sebelum lanjut
        $idAlat = isset($in['id_alat']) && (int)$in['id_alat'] > 0 ? (int)$in['id_alat'] : null; // olah isi variabel $idAlat
        $idKategori = (int)($in['id_kategori'] ?? 1); // olah isi variabel $idKategori
        $namaAlat = trim((string)($in['nama_alat'] ?? '')); // olah isi variabel $namaAlat
        $hargaSewa = (float)($in['harga_sewa'] ?? 0); // olah isi variabel $hargaSewa
        $stok = max(0, (int)($in['stok'] ?? 0)); // olah isi variabel $stok
        $deskripsi = trim((string)($in['deskripsi'] ?? '')); // olah isi variabel $deskripsi
        $gambarInput = trim((string)($in['gambar'] ?? '')); // olah isi variabel $gambarInput

        if ($namaAlat === '') { // cek kondisi sebelum lanjut
            jsonError('Nama alat wajib diisi.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($hargaSewa <= 0) { // cek kondisi sebelum lanjut
            jsonError('Harga sewa harus lebih dari Rp 0.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'alat') : null; // simpan foto kiriman aplikasi ke folder uploads

        if ($idAlat !== null) { // cek kondisi sebelum lanjut
            if ($gambarPath !== null) { // cek kondisi sebelum lanjut
                $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, gambar = ?, deskripsi = ? WHERE id_alat = ?' // jalankan perintah PHP ini
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi, $idAlat]); // jalankan perintah SQL tadi dengan datanya
            } else { // jalankan perintah PHP ini
                $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, deskripsi = ? WHERE id_alat = ?' // jalankan perintah PHP ini
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $deskripsi, $idAlat]); // jalankan perintah SQL tadi dengan datanya
            }
            jsonResponse(['ok' => true, 'message' => 'Data alat berhasil diperbarui.', 'id_alat' => $idAlat]); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        } else { // jalankan perintah PHP ini
            $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                'INSERT INTO alat (id_kategori, nama_alat, harga_sewa, stok, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)' // jalankan perintah PHP ini
            );
            $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi]); // jalankan perintah SQL tadi dengan datanya
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => 'Master alat baru berhasil ditambahkan.', // jalankan perintah PHP ini
                'id_alat' => (int)$pdo->lastInsertId(), // jalankan perintah PHP ini
            ], 201); // jalankan perintah PHP ini
        }
    }

    if ($action === 'delete_alat') { // cek kondisi sebelum lanjut
        $idAlat = (int)($in['id_alat'] ?? ($_GET['id_alat'] ?? 0)); // olah isi variabel $idAlat
        if ($idAlat <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID alat tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $stmt = $pdo->prepare('DELETE FROM alat WHERE id_alat = ?'); // siapkan perintah SQL ke database
        $stmt->execute([$idAlat]); // jalankan perintah SQL tadi dengan datanya
        jsonResponse(['ok' => true, 'message' => 'Data alat berhasil dihapus.']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
    }

    if ($action === 'save_paket') { // cek kondisi sebelum lanjut
        $idPaket = isset($in['id_paket']) && (int)$in['id_paket'] > 0 ? (int)$in['id_paket'] : null; // olah isi variabel $idPaket
        $idKategori = isset($in['id_kategori']) && (int)$in['id_kategori'] > 0 ? (int)$in['id_kategori'] : null; // olah isi variabel $idKategori
        $namaPaket = trim((string)($in['nama_paket'] ?? '')); // olah isi variabel $namaPaket
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1)); // olah isi variabel $durasiHari
        $hargaPaket = (float)($in['harga_paket'] ?? 0); // olah isi variabel $hargaPaket
        $deskripsi = trim((string)($in['deskripsi'] ?? '')); // olah isi variabel $deskripsi
        $gambarInput = trim((string)($in['gambar'] ?? '')); // olah isi variabel $gambarInput

        if ($namaPaket === '') { // cek kondisi sebelum lanjut
            jsonError('Nama paket sewa wajib diisi.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($hargaPaket <= 0) { // cek kondisi sebelum lanjut
            jsonError('Harga paket harus lebih dari Rp 0.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'paket') : null; // simpan foto kiriman aplikasi ke folder uploads

        if ($idPaket !== null) { // cek kondisi sebelum lanjut
            if ($gambarPath !== null) { // cek kondisi sebelum lanjut
                $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, gambar = ?, deskripsi = ? WHERE id_paket = ?' // jalankan perintah PHP ini
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi, $idPaket]); // jalankan perintah SQL tadi dengan datanya
            } else { // jalankan perintah PHP ini
                $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, deskripsi = ? WHERE id_paket = ?' // jalankan perintah PHP ini
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $deskripsi, $idPaket]); // jalankan perintah SQL tadi dengan datanya
            }
            jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil diperbarui.', 'id_paket' => $idPaket]); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        } else { // jalankan perintah PHP ini
            $stmt = $pdo->prepare( // siapkan perintah SQL ke database
                'INSERT INTO paket_sewa (id_kategori, nama_paket, durasi_hari, harga_paket, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)' // jalankan perintah PHP ini
            );
            $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi]); // jalankan perintah SQL tadi dengan datanya
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'message' => 'Master paket baru berhasil ditambahkan.', // jalankan perintah PHP ini
                'id_paket' => (int)$pdo->lastInsertId(), // jalankan perintah PHP ini
            ], 201); // jalankan perintah PHP ini
        }
    }

    if ($action === 'delete_paket') { // cek kondisi sebelum lanjut
        $idPaket = (int)($in['id_paket'] ?? ($_GET['id_paket'] ?? 0)); // olah isi variabel $idPaket
        if ($idPaket <= 0) { // cek kondisi sebelum lanjut
            jsonError('ID paket tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $stmt = $pdo->prepare('DELETE FROM paket_sewa WHERE id_paket = ?'); // siapkan perintah SQL ke database
        $stmt->execute([$idPaket]); // jalankan perintah SQL tadi dengan datanya
        jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil dihapus.']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
    }

    if ($action === 'save_kategori') { // cek kondisi sebelum lanjut
        $namaKat = trim((string)($in['nama_kategori'] ?? '')); // olah isi variabel $namaKat
        if ($namaKat === '') { // cek kondisi sebelum lanjut
            jsonError('Nama kategori wajib diisi.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        $stmt = $pdo->prepare('INSERT INTO kategori_alat (nama_kategori) VALUES (?)'); // siapkan perintah SQL ke database
        $stmt->execute([$namaKat]); // jalankan perintah SQL tadi dengan datanya
        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'id_kategori' => (int)$pdo->lastInsertId(), // jalankan perintah PHP ini
            'nama_kategori' => $namaKat, // jalankan perintah PHP ini
        ], 201); // jalankan perintah PHP ini
    }

    jsonError('Aksi katalog tidak dikenali.', 404); // kirim pesan error ke aplikasi dalam bentuk JSON
} catch (Throwable $e) { // kalau ada error, kirim pesan gagalnya
    jsonError('Kesalahan server katalog: ' . $e->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
}
