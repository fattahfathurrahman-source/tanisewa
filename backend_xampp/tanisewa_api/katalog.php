<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

try {
    $pdo = getPdo();

    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $kategori = $pdo->query('SELECT id_kategori, nama_kategori FROM kategori_alat ORDER BY id_kategori ASC')->fetchAll();
        foreach ($kategori as &$kat) {
            $kat['id_kategori'] = (int)$kat['id_kategori'];
        }

        $alatRows = $pdo->query(
            'SELECT a.id_alat, a.id_kategori, k.nama_kategori, a.nama_alat, a.harga_sewa, a.stok, a.gambar, a.deskripsi
             FROM alat a
             JOIN kategori_alat k ON k.id_kategori = a.id_kategori
             ORDER BY a.id_alat DESC'
        )->fetchAll();
        foreach ($alatRows as &$a) {
            $a['id_alat'] = (int)$a['id_alat'];
            $a['id_kategori'] = (int)$a['id_kategori'];
            $a['harga_sewa'] = (float)$a['harga_sewa'];
            $a['stok'] = (int)$a['stok'];
        }

        $paketRows = $pdo->query(
            'SELECT p.id_paket, p.id_kategori, COALESCE(k.nama_kategori, "Umum") AS nama_kategori,
                    p.nama_paket, p.durasi_hari, p.harga_paket, p.gambar, p.deskripsi
             FROM paket_sewa p
             LEFT JOIN kategori_alat k ON k.id_kategori = p.id_kategori
             ORDER BY p.id_paket DESC'
        )->fetchAll();
        foreach ($paketRows as &$p) {
            $p['id_paket'] = (int)$p['id_paket'];
            $p['id_kategori'] = $p['id_kategori'] !== null ? (int)$p['id_kategori'] : null;
            $p['durasi_hari'] = (int)$p['durasi_hari'];
            $p['harga_paket'] = (float)$p['harga_paket'];
        }

        jsonResponse([
            'ok' => true,
            'kategori' => $kategori,
            'alat' => $alatRows,
            'paket' => $paketRows,
        ]);
    }

    // Mutating master data requires Admin role
    requireAuth($pdo, 'admin');
    $action = $_GET['action'] ?? '';
    $in = readJsonInput();

    if ($action === 'save_alat') {
        $idAlat = isset($in['id_alat']) && (int)$in['id_alat'] > 0 ? (int)$in['id_alat'] : null;
        $idKategori = (int)($in['id_kategori'] ?? 1);
        $namaAlat = trim((string)($in['nama_alat'] ?? ''));
        $hargaSewa = (float)($in['harga_sewa'] ?? 0);
        $stok = max(0, (int)($in['stok'] ?? 0));
        $deskripsi = trim((string)($in['deskripsi'] ?? ''));
        $gambarInput = trim((string)($in['gambar'] ?? ''));

        if ($namaAlat === '') {
            jsonError('Nama alat wajib diisi.');
        }
        if ($hargaSewa <= 0) {
            jsonError('Harga sewa harus lebih dari Rp 0.');
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'alat') : null;

        if ($idAlat !== null) {
            if ($gambarPath !== null) {
                $stmt = $pdo->prepare(
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, gambar = ?, deskripsi = ? WHERE id_alat = ?'
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi, $idAlat]);
            } else {
                $stmt = $pdo->prepare(
                    'UPDATE alat SET id_kategori = ?, nama_alat = ?, harga_sewa = ?, stok = ?, deskripsi = ? WHERE id_alat = ?'
                );
                $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $deskripsi, $idAlat]);
            }
            jsonResponse(['ok' => true, 'message' => 'Data alat berhasil diperbarui.', 'id_alat' => $idAlat]);
        } else {
            $stmt = $pdo->prepare(
                'INSERT INTO alat (id_kategori, nama_alat, harga_sewa, stok, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)'
            );
            $stmt->execute([$idKategori, $namaAlat, $hargaSewa, $stok, $gambarPath, $deskripsi]);
            jsonResponse([
                'ok' => true,
                'message' => 'Master alat baru berhasil ditambahkan.',
                'id_alat' => (int)$pdo->lastInsertId(),
            ], 201);
        }
    }

    if ($action === 'delete_alat') {
        $idAlat = (int)($in['id_alat'] ?? ($_GET['id_alat'] ?? 0));
        if ($idAlat <= 0) {
            jsonError('ID alat tidak valid.');
        }
        $stmt = $pdo->prepare('DELETE FROM alat WHERE id_alat = ?');
        $stmt->execute([$idAlat]);
        jsonResponse(['ok' => true, 'message' => 'Data alat berhasil dihapus.']);
    }

    if ($action === 'save_paket') {
        $idPaket = isset($in['id_paket']) && (int)$in['id_paket'] > 0 ? (int)$in['id_paket'] : null;
        $idKategori = isset($in['id_kategori']) && (int)$in['id_kategori'] > 0 ? (int)$in['id_kategori'] : null;
        $namaPaket = trim((string)($in['nama_paket'] ?? ''));
        $durasiHari = max(1, (int)($in['durasi_hari'] ?? 1));
        $hargaPaket = (float)($in['harga_paket'] ?? 0);
        $deskripsi = trim((string)($in['deskripsi'] ?? ''));
        $gambarInput = trim((string)($in['gambar'] ?? ''));

        if ($namaPaket === '') {
            jsonError('Nama paket sewa wajib diisi.');
        }
        if ($hargaPaket <= 0) {
            jsonError('Harga paket harus lebih dari Rp 0.');
        }

        $gambarPath = $gambarInput !== '' ? saveBase64Image($gambarInput, 'master', 'paket') : null;

        if ($idPaket !== null) {
            if ($gambarPath !== null) {
                $stmt = $pdo->prepare(
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, gambar = ?, deskripsi = ? WHERE id_paket = ?'
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi, $idPaket]);
            } else {
                $stmt = $pdo->prepare(
                    'UPDATE paket_sewa SET id_kategori = ?, nama_paket = ?, durasi_hari = ?, harga_paket = ?, deskripsi = ? WHERE id_paket = ?'
                );
                $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $deskripsi, $idPaket]);
            }
            jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil diperbarui.', 'id_paket' => $idPaket]);
        } else {
            $stmt = $pdo->prepare(
                'INSERT INTO paket_sewa (id_kategori, nama_paket, durasi_hari, harga_paket, gambar, deskripsi) VALUES (?, ?, ?, ?, ?, ?)'
            );
            $stmt->execute([$idKategori, $namaPaket, $durasiHari, $hargaPaket, $gambarPath, $deskripsi]);
            jsonResponse([
                'ok' => true,
                'message' => 'Master paket baru berhasil ditambahkan.',
                'id_paket' => (int)$pdo->lastInsertId(),
            ], 201);
        }
    }

    if ($action === 'delete_paket') {
        $idPaket = (int)($in['id_paket'] ?? ($_GET['id_paket'] ?? 0));
        if ($idPaket <= 0) {
            jsonError('ID paket tidak valid.');
        }
        $stmt = $pdo->prepare('DELETE FROM paket_sewa WHERE id_paket = ?');
        $stmt->execute([$idPaket]);
        jsonResponse(['ok' => true, 'message' => 'Data paket sewa berhasil dihapus.']);
    }

    if ($action === 'save_kategori') {
        $namaKat = trim((string)($in['nama_kategori'] ?? ''));
        if ($namaKat === '') {
            jsonError('Nama kategori wajib diisi.');
        }
        $stmt = $pdo->prepare('INSERT INTO kategori_alat (nama_kategori) VALUES (?)');
        $stmt->execute([$namaKat]);
        jsonResponse([
            'ok' => true,
            'id_kategori' => (int)$pdo->lastInsertId(),
            'nama_kategori' => $namaKat,
        ], 201);
    }

    jsonError('Aksi katalog tidak dikenali.', 404);
} catch (Throwable $e) {
    jsonError('Kesalahan server katalog: ' . $e->getMessage(), 500);
}
