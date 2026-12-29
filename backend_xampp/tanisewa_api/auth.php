<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // panggil file pengaturan koneksi database

try { // coba jalankan perintah di bawah ini
    $pdo = getPdo(); // buka sambungan ke database MySQL
    $action = $_GET['action'] ?? 'me'; // olah isi variabel $action

    // Endpoint registrasi akun baru khusus Penyewa
    if ($action === 'register' && $_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $in = readJsonInput(); // ambil data JSON yang dikirim dari aplikasi
        $nama = trim((string)($in['nama'] ?? '')); // olah isi variabel $nama
        $email = strtolower(trim((string)($in['email'] ?? ''))); // olah isi variabel $email
        $password = (string)($in['password'] ?? ''); // olah isi variabel $password
        $noHp = trim((string)($in['no_hp'] ?? '')); // olah isi variabel $noHp
        $alamat = trim((string)($in['alamat'] ?? '')); // olah isi variabel $alamat

        if ($nama === '') { // cek kondisi sebelum lanjut
            jsonError('Nama lengkap wajib diisi.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if ($email === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) { // cek kondisi sebelum lanjut
            jsonError('Format email tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }
        if (strlen($password) < 6) { // cek kondisi sebelum lanjut
            jsonError('Password minimal 6 karakter.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $chk = $pdo->prepare('SELECT id_user FROM users WHERE email = ? LIMIT 1'); // siapkan perintah SQL ke database
        $chk->execute([$email]); // jalankan perintah SQL tadi dengan datanya
        if ($chk->fetch()) { // ambil hasil datanya dari database
            jsonError('Email sudah terdaftar. Silakan masuk atau gunakan email lain.', 409); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $hash = password_hash($password, PASSWORD_BCRYPT); // acak password sebelum disimpan ke database
        $token = bin2hex(random_bytes(32)); // olah isi variabel $token

        $ins = $pdo->prepare( // siapkan perintah SQL ke database
            'INSERT INTO users (nama, email, password, role, no_hp, alamat, api_token) VALUES (?, ?, ?, "penyewa", ?, ?, ?)' // jalankan perintah PHP ini
        );
        $ins->execute([ // jalankan perintah SQL tadi dengan datanya
            $nama, // olah isi variabel $nama,
            $email, // olah isi variabel $email,
            $hash, // olah isi variabel $hash,
            $noHp !== '' ? $noHp : null, // olah isi variabel $noHp !
            $alamat !== '' ? $alamat : null, // olah isi variabel $alamat !
            $token, // olah isi variabel $token,
        ]);

        $id = (int)$pdo->lastInsertId(); // olah isi variabel $id
        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'message' => 'Pendaftaran akun penyewa berhasil.', // jalankan perintah PHP ini
            'token' => $token, // jalankan perintah PHP ini
            'user' => [ // jalankan perintah PHP ini
                'id_user' => $id, // jalankan perintah PHP ini
                'nama' => $nama, // jalankan perintah PHP ini
                'email' => $email, // jalankan perintah PHP ini
                'role' => 'penyewa', // jalankan perintah PHP ini
                'no_hp' => $noHp, // jalankan perintah PHP ini
                'alamat' => $alamat, // jalankan perintah PHP ini
            ],
        ], 201); // jalankan perintah PHP ini
    }

    // Endpoint login untuk Penyewa dan Admin
    if ($action === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $in = readJsonInput(); // Baca body JSON dari aplikasi
        $email = strtolower(trim((string)($in['email'] ?? ''))); // Normalisasi email ke huruf kecil
        $password = (string)($in['password'] ?? ''); // Ambil password yang diinput
        $expectedRole = isset($in['expected_role']) ? trim((string)$in['expected_role']) : null; // Role yang dipilih di tombol login

        if ($email === '' || $password === '') { // cek kondisi sebelum lanjut
            jsonError('Email dan password wajib diisi.'); // Tolak jika email atau password kosong
        }

        $stmt = $pdo->prepare('SELECT * FROM users WHERE email = ? LIMIT 1'); // Cari user berdasarkan email
        $stmt->execute([$email]); // jalankan perintah SQL tadi dengan datanya
        $user = $stmt->fetch(); // ambil hasil datanya dari database

        if (!$user || !password_verify($password, (string)$user['password'])) { // Cocokkan hash password dengan bcrypt
            jsonError('Email atau password salah.', 401); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        if ($expectedRole !== null && $expectedRole !== '' && $user['role'] !== $expectedRole) { // Pastikan role akun sesuai tombol login
            $label = $expectedRole === 'admin' ? 'Admin' : 'Penyewa'; // olah isi variabel $label
            jsonError("Akun {$user['email']} terdaftar sebagai {$user['role']}, bukan {$label}.", 403); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $token = bin2hex(random_bytes(32)); // Buat token acak untuk sesi login user
        $upd = $pdo->prepare('UPDATE users SET api_token = ? WHERE id_user = ?'); // Simpan token sesi ke tabel users
        $upd->execute([$token, $user['id_user']]); // jalankan perintah SQL tadi dengan datanya

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'message' => 'Login berhasil.', // jalankan perintah PHP ini
            'token' => $token, // jalankan perintah PHP ini
            'user' => [ // jalankan perintah PHP ini
                'id_user' => (int)$user['id_user'], // jalankan perintah PHP ini
                'nama' => $user['nama'], // jalankan perintah PHP ini
                'email' => $user['email'], // jalankan perintah PHP ini
                'role' => $user['role'], // jalankan perintah PHP ini
                'no_hp' => (string)($user['no_hp'] ?? ''), // jalankan perintah PHP ini
                'alamat' => (string)($user['alamat'] ?? ''), // jalankan perintah PHP ini
            ],
        ]);
    }

    if ($action === 'update_profile' && $_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $user = requireAuth($pdo); // pastikan user sudah login dan tokennya sah
        $in = readJsonInput(); // ambil data JSON yang dikirim dari aplikasi
        $nama = trim((string)($in['nama'] ?? '')); // olah isi variabel $nama
        $noHp = trim((string)($in['no_hp'] ?? '')); // olah isi variabel $noHp
        $alamat = trim((string)($in['alamat'] ?? '')); // olah isi variabel $alamat

        if ($nama === '') { // cek kondisi sebelum lanjut
            jsonError('Nama lengkap tidak boleh kosong.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $upd = $pdo->prepare('UPDATE users SET nama = ?, no_hp = ?, alamat = ? WHERE id_user = ?'); // siapkan perintah SQL ke database
        $upd->execute([ // jalankan perintah SQL tadi dengan datanya
            $nama, // olah isi variabel $nama,
            $noHp !== '' ? $noHp : null, // olah isi variabel $noHp !
            $alamat !== '' ? $alamat : null, // olah isi variabel $alamat !
            $user['id_user'], // olah isi variabel $user['id_user'],
        ]);

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'message' => 'Profil berhasil diperbarui.', // jalankan perintah PHP ini
            'user' => [ // jalankan perintah PHP ini
                'id_user' => $user['id_user'], // jalankan perintah PHP ini
                'nama' => $nama, // jalankan perintah PHP ini
                'email' => $user['email'], // jalankan perintah PHP ini
                'role' => $user['role'], // jalankan perintah PHP ini
                'no_hp' => $noHp, // jalankan perintah PHP ini
                'alamat' => $alamat, // jalankan perintah PHP ini
            ],
        ]);
    }

    // Endpoint ubah password akun user yang sedang login
    if ($action === 'change_password' && $_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $user = requireAuth($pdo); // Wajib login (cek token sesi)
        $in = readJsonInput(); // Baca password lama & baru dari JSON
        $current = (string)($in['current_password'] ?? ''); // olah isi variabel $current
        $next = (string)($in['new_password'] ?? ''); // olah isi variabel $next

        if ($current === '' || strlen($next) < 6) { // Validasi panjang password baru minimal 6 karakter
            jsonError('Password lama wajib diisi dan password baru minimal 6 karakter.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $stmt = $pdo->prepare('SELECT password FROM users WHERE id_user = ? LIMIT 1'); // Ambil hash password lama dari DB
        $stmt->execute([$user['id_user']]); // jalankan perintah SQL tadi dengan datanya
        $row = $stmt->fetch(); // ambil hasil datanya dari database
        if (!$row || !password_verify($current, (string)$row['password'])) { // Pastikan password lama cocok
            jsonError('Password lama tidak sesuai.', 401); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        $hash = password_hash($next, PASSWORD_BCRYPT); // Enkripsi password baru sebelum disimpan
        $pdo->prepare('UPDATE users SET password = ? WHERE id_user = ?')->execute([$hash, $user['id_user']]); // Simpan password baru ke tabel users

        jsonResponse(['ok' => true, 'message' => 'Password akun berhasil diubah.']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
    }

    if ($action === 'logout' && $_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $token = getBearerToken(); // olah isi variabel $token
        if ($token) { // cek kondisi sebelum lanjut
            $upd = $pdo->prepare('UPDATE users SET api_token = NULL WHERE api_token = ?'); // siapkan perintah SQL ke database
            $upd->execute([$token]); // jalankan perintah SQL tadi dengan datanya
        }
        jsonResponse(['ok' => true, 'message' => 'Berhasil keluar.']); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
    }

    // Default: GET ?action=me
    $user = requireAuth($pdo); // pastikan user sudah login dan tokennya sah
    jsonResponse(['ok' => true, 'user' => $user]); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
} catch (Throwable $e) { // kalau ada error, kirim pesan gagalnya
    jsonError('Kesalahan server auth: ' . $e->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
}
