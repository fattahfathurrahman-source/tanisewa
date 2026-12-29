<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // Muat file konfigurasi dan helper utama API

try { // Blok eksekusi aman untuk menangkap error server
    $pdo = getPdo(); // Buka koneksi PDO ke database MySQL
    $action = $_GET['action'] ?? 'me'; // Eksekusi instruksi backend PHP

    // Endpoint registrasi akun baru khusus Penyewa
    if ($action === 'register' && $_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $in = readJsonInput(); // Baca dan parse data JSON yang dikirim dari aplikasi
        $nama = trim((string)($in['nama'] ?? '')); // Eksekusi instruksi backend PHP
        $email = strtolower(trim((string)($in['email'] ?? ''))); // Eksekusi instruksi backend PHP
        $password = (string)($in['password'] ?? ''); // Eksekusi instruksi backend PHP
        $noHp = trim((string)($in['no_hp'] ?? '')); // Eksekusi instruksi backend PHP
        $alamat = trim((string)($in['alamat'] ?? '')); // Eksekusi instruksi backend PHP

        if ($nama === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nama lengkap wajib diisi.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if ($email === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) { // Pengecekan kondisi logika endpoint
            jsonError('Format email tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
        }
        if (strlen($password) < 6) { // Pengecekan kondisi logika endpoint
            jsonError('Password minimal 6 karakter.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $chk = $pdo->prepare('SELECT id_user FROM users WHERE email = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $chk->execute([$email]); // Jalankan query SQL dengan parameter yang diikat
        if ($chk->fetch()) { // Ambil baris hasil query dari database MySQL
            jsonError('Email sudah terdaftar. Silakan masuk atau gunakan email lain.', 409); // Kirim pesan error berformat JSON ke aplikasi
        }

        $hash = password_hash($password, PASSWORD_BCRYPT); // Enkripsi password menggunakan hash bcrypt
        $token = bin2hex(random_bytes(32)); // Eksekusi instruksi backend PHP

        $ins = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
            'INSERT INTO users (nama, email, password, role, no_hp, alamat, api_token) VALUES (?, ?, ?, "penyewa", ?, ?, ?)' // Eksekusi instruksi backend PHP
        );
        $ins->execute([ // Jalankan query SQL dengan parameter yang diikat
            $nama, // Eksekusi instruksi backend PHP
            $email, // Eksekusi instruksi backend PHP
            $hash, // Eksekusi instruksi backend PHP
            $noHp !== '' ? $noHp : null, // Eksekusi instruksi backend PHP
            $alamat !== '' ? $alamat : null, // Eksekusi instruksi backend PHP
            $token, // Eksekusi instruksi backend PHP
        ]);

        $id = (int)$pdo->lastInsertId(); // Eksekusi instruksi backend PHP
        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'message' => 'Pendaftaran akun penyewa berhasil.', // Eksekusi instruksi backend PHP
            'token' => $token, // Eksekusi instruksi backend PHP
            'user' => [ // Eksekusi instruksi backend PHP
                'id_user' => $id, // Eksekusi instruksi backend PHP
                'nama' => $nama, // Eksekusi instruksi backend PHP
                'email' => $email, // Eksekusi instruksi backend PHP
                'role' => 'penyewa', // Eksekusi instruksi backend PHP
                'no_hp' => $noHp, // Eksekusi instruksi backend PHP
                'alamat' => $alamat, // Eksekusi instruksi backend PHP
            ],
        ], 201); // Eksekusi instruksi backend PHP
    }

    // Endpoint login untuk Penyewa dan Admin
    if ($action === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $in = readJsonInput(); // Baca body JSON dari aplikasi
        $email = strtolower(trim((string)($in['email'] ?? ''))); // Normalisasi email ke huruf kecil
        $password = (string)($in['password'] ?? ''); // Ambil password yang diinput
        $expectedRole = isset($in['expected_role']) ? trim((string)$in['expected_role']) : null; // Role yang dipilih di tombol login

        if ($email === '' || $password === '') { // Pengecekan kondisi logika endpoint
            jsonError('Email dan password wajib diisi.'); // Tolak jika email atau password kosong
        }

        $stmt = $pdo->prepare('SELECT * FROM users WHERE email = ? LIMIT 1'); // Cari user berdasarkan email
        $stmt->execute([$email]); // Jalankan query SQL dengan parameter yang diikat
        $user = $stmt->fetch(); // Ambil baris hasil query dari database MySQL

        if (!$user || !password_verify($password, (string)$user['password'])) { // Cocokkan hash password dengan bcrypt
            jsonError('Email atau password salah.', 401); // Kirim pesan error berformat JSON ke aplikasi
        }

        if ($expectedRole !== null && $expectedRole !== '' && $user['role'] !== $expectedRole) { // Pastikan role akun sesuai tombol login
            $label = $expectedRole === 'admin' ? 'Admin' : 'Penyewa'; // Eksekusi instruksi backend PHP
            jsonError("Akun {$user['email']} terdaftar sebagai {$user['role']}, bukan {$label}.", 403); // Kirim pesan error berformat JSON ke aplikasi
        }

        $token = bin2hex(random_bytes(32)); // Buat token acak untuk sesi login user
        $upd = $pdo->prepare('UPDATE users SET api_token = ? WHERE id_user = ?'); // Simpan token sesi ke tabel users
        $upd->execute([$token, $user['id_user']]); // Jalankan query SQL dengan parameter yang diikat

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'message' => 'Login berhasil.', // Eksekusi instruksi backend PHP
            'token' => $token, // Eksekusi instruksi backend PHP
            'user' => [ // Eksekusi instruksi backend PHP
                'id_user' => (int)$user['id_user'], // Eksekusi instruksi backend PHP
                'nama' => $user['nama'], // Eksekusi instruksi backend PHP
                'email' => $user['email'], // Eksekusi instruksi backend PHP
                'role' => $user['role'], // Eksekusi instruksi backend PHP
                'no_hp' => (string)($user['no_hp'] ?? ''), // Eksekusi instruksi backend PHP
                'alamat' => (string)($user['alamat'] ?? ''), // Eksekusi instruksi backend PHP
            ],
        ]);
    }

    if ($action === 'update_profile' && $_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $user = requireAuth($pdo); // Verifikasi token login user yang sedang mengakses API
        $in = readJsonInput(); // Baca dan parse data JSON yang dikirim dari aplikasi
        $nama = trim((string)($in['nama'] ?? '')); // Eksekusi instruksi backend PHP
        $noHp = trim((string)($in['no_hp'] ?? '')); // Eksekusi instruksi backend PHP
        $alamat = trim((string)($in['alamat'] ?? '')); // Eksekusi instruksi backend PHP

        if ($nama === '') { // Pengecekan kondisi logika endpoint
            jsonError('Nama lengkap tidak boleh kosong.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $upd = $pdo->prepare('UPDATE users SET nama = ?, no_hp = ?, alamat = ? WHERE id_user = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $upd->execute([ // Jalankan query SQL dengan parameter yang diikat
            $nama, // Eksekusi instruksi backend PHP
            $noHp !== '' ? $noHp : null, // Eksekusi instruksi backend PHP
            $alamat !== '' ? $alamat : null, // Eksekusi instruksi backend PHP
            $user['id_user'], // Eksekusi instruksi backend PHP
        ]);

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'message' => 'Profil berhasil diperbarui.', // Eksekusi instruksi backend PHP
            'user' => [ // Eksekusi instruksi backend PHP
                'id_user' => $user['id_user'], // Eksekusi instruksi backend PHP
                'nama' => $nama, // Eksekusi instruksi backend PHP
                'email' => $user['email'], // Eksekusi instruksi backend PHP
                'role' => $user['role'], // Eksekusi instruksi backend PHP
                'no_hp' => $noHp, // Eksekusi instruksi backend PHP
                'alamat' => $alamat, // Eksekusi instruksi backend PHP
            ],
        ]);
    }

    // Endpoint ubah password akun user yang sedang login
    if ($action === 'change_password' && $_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $user = requireAuth($pdo); // Wajib login (cek token sesi)
        $in = readJsonInput(); // Baca password lama & baru dari JSON
        $current = (string)($in['current_password'] ?? ''); // Eksekusi instruksi backend PHP
        $next = (string)($in['new_password'] ?? ''); // Eksekusi instruksi backend PHP

        if ($current === '' || strlen($next) < 6) { // Validasi panjang password baru minimal 6 karakter
            jsonError('Password lama wajib diisi dan password baru minimal 6 karakter.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        $stmt = $pdo->prepare('SELECT password FROM users WHERE id_user = ? LIMIT 1'); // Ambil hash password lama dari DB
        $stmt->execute([$user['id_user']]); // Jalankan query SQL dengan parameter yang diikat
        $row = $stmt->fetch(); // Ambil baris hasil query dari database MySQL
        if (!$row || !password_verify($current, (string)$row['password'])) { // Pastikan password lama cocok
            jsonError('Password lama tidak sesuai.', 401); // Kirim pesan error berformat JSON ke aplikasi
        }

        $hash = password_hash($next, PASSWORD_BCRYPT); // Enkripsi password baru sebelum disimpan
        $pdo->prepare('UPDATE users SET password = ? WHERE id_user = ?')->execute([$hash, $user['id_user']]); // Simpan password baru ke tabel users

        jsonResponse(['ok' => true, 'message' => 'Password akun berhasil diubah.']); // Kirim hasil respon sukses berformat JSON ke aplikasi
    }

    if ($action === 'logout' && $_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $token = getBearerToken(); // Eksekusi instruksi backend PHP
        if ($token) { // Pengecekan kondisi logika endpoint
            $upd = $pdo->prepare('UPDATE users SET api_token = NULL WHERE api_token = ?'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
            $upd->execute([$token]); // Jalankan query SQL dengan parameter yang diikat
        }
        jsonResponse(['ok' => true, 'message' => 'Berhasil keluar.']); // Kirim hasil respon sukses berformat JSON ke aplikasi
    }

    // Default: GET ?action=me
    $user = requireAuth($pdo); // Verifikasi token login user yang sedang mengakses API
    jsonResponse(['ok' => true, 'user' => $user]); // Kirim hasil respon sukses berformat JSON ke aplikasi
} catch (Throwable $e) { // Tangani error dan kembalikan respon JSON error
    jsonError('Kesalahan server auth: ' . $e->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
}
