<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

try {
    $pdo = getPdo();
    $action = $_GET['action'] ?? 'me';

    if ($action === 'register' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $in = readJsonInput();
        $nama = trim((string)($in['nama'] ?? ''));
        $email = strtolower(trim((string)($in['email'] ?? '')));
        $password = (string)($in['password'] ?? '');
        $noHp = trim((string)($in['no_hp'] ?? ''));
        $alamat = trim((string)($in['alamat'] ?? ''));

        if ($nama === '') {
            jsonError('Nama lengkap wajib diisi.');
        }
        if ($email === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            jsonError('Format email tidak valid.');
        }
        if (strlen($password) < 6) {
            jsonError('Password minimal 6 karakter.');
        }

        $chk = $pdo->prepare('SELECT id_user FROM users WHERE email = ? LIMIT 1');
        $chk->execute([$email]);
        if ($chk->fetch()) {
            jsonError('Email sudah terdaftar. Silakan masuk atau gunakan email lain.', 409);
        }

        $hash = password_hash($password, PASSWORD_BCRYPT);
        $token = bin2hex(random_bytes(32));

        $ins = $pdo->prepare(
            'INSERT INTO users (nama, email, password, role, no_hp, alamat, api_token) VALUES (?, ?, ?, "penyewa", ?, ?, ?)'
        );
        $ins->execute([
            $nama,
            $email,
            $hash,
            $noHp !== '' ? $noHp : null,
            $alamat !== '' ? $alamat : null,
            $token,
        ]);

        $id = (int)$pdo->lastInsertId();
        jsonResponse([
            'ok' => true,
            'message' => 'Pendaftaran akun penyewa berhasil.',
            'token' => $token,
            'user' => [
                'id_user' => $id,
                'nama' => $nama,
                'email' => $email,
                'role' => 'penyewa',
                'no_hp' => $noHp,
                'alamat' => $alamat,
            ],
        ], 201);
    }

    if ($action === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $in = readJsonInput();
        $email = strtolower(trim((string)($in['email'] ?? '')));
        $password = (string)($in['password'] ?? '');
        $expectedRole = isset($in['expected_role']) ? trim((string)$in['expected_role']) : null;

        if ($email === '' || $password === '') {
            jsonError('Email dan password wajib diisi.');
        }

        $stmt = $pdo->prepare('SELECT * FROM users WHERE email = ? LIMIT 1');
        $stmt->execute([$email]);
        $user = $stmt->fetch();

        if (!$user || !password_verify($password, (string)$user['password'])) {
            jsonError('Email atau password salah.', 401);
        }

        if ($expectedRole !== null && $expectedRole !== '' && $user['role'] !== $expectedRole) {
            $label = $expectedRole === 'admin' ? 'Admin' : 'Penyewa';
            jsonError("Akun {$user['email']} terdaftar sebagai {$user['role']}, bukan {$label}.", 403);
        }

        $token = bin2hex(random_bytes(32));
        $upd = $pdo->prepare('UPDATE users SET api_token = ? WHERE id_user = ?');
        $upd->execute([$token, $user['id_user']]);

        jsonResponse([
            'ok' => true,
            'message' => 'Login berhasil.',
            'token' => $token,
            'user' => [
                'id_user' => (int)$user['id_user'],
                'nama' => $user['nama'],
                'email' => $user['email'],
                'role' => $user['role'],
                'no_hp' => (string)($user['no_hp'] ?? ''),
                'alamat' => (string)($user['alamat'] ?? ''),
            ],
        ]);
    }

    if ($action === 'update_profile' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $user = requireAuth($pdo);
        $in = readJsonInput();
        $nama = trim((string)($in['nama'] ?? ''));
        $noHp = trim((string)($in['no_hp'] ?? ''));
        $alamat = trim((string)($in['alamat'] ?? ''));

        if ($nama === '') {
            jsonError('Nama lengkap tidak boleh kosong.');
        }

        $upd = $pdo->prepare('UPDATE users SET nama = ?, no_hp = ?, alamat = ? WHERE id_user = ?');
        $upd->execute([
            $nama,
            $noHp !== '' ? $noHp : null,
            $alamat !== '' ? $alamat : null,
            $user['id_user'],
        ]);

        jsonResponse([
            'ok' => true,
            'message' => 'Profil berhasil diperbarui.',
            'user' => [
                'id_user' => $user['id_user'],
                'nama' => $nama,
                'email' => $user['email'],
                'role' => $user['role'],
                'no_hp' => $noHp,
                'alamat' => $alamat,
            ],
        ]);
    }

    if ($action === 'change_password' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $user = requireAuth($pdo);
        $in = readJsonInput();
        $current = (string)($in['current_password'] ?? '');
        $next = (string)($in['new_password'] ?? '');

        if ($current === '' || strlen($next) < 6) {
            jsonError('Password lama wajib diisi dan password baru minimal 6 karakter.');
        }

        $stmt = $pdo->prepare('SELECT password FROM users WHERE id_user = ? LIMIT 1');
        $stmt->execute([$user['id_user']]);
        $row = $stmt->fetch();
        if (!$row || !password_verify($current, (string)$row['password'])) {
            jsonError('Password lama tidak sesuai.', 401);
        }

        $hash = password_hash($next, PASSWORD_BCRYPT);
        $pdo->prepare('UPDATE users SET password = ? WHERE id_user = ?')->execute([$hash, $user['id_user']]);

        jsonResponse(['ok' => true, 'message' => 'Password akun berhasil diubah.']);
    }

    if ($action === 'logout' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $token = getBearerToken();
        if ($token) {
            $upd = $pdo->prepare('UPDATE users SET api_token = NULL WHERE api_token = ?');
            $upd->execute([$token]);
        }
        jsonResponse(['ok' => true, 'message' => 'Berhasil keluar.']);
    }

    // Default: GET ?action=me
    $user = requireAuth($pdo);
    jsonResponse(['ok' => true, 'user' => $user]);
} catch (Throwable $e) {
    jsonError('Kesalahan server auth: ' . $e->getMessage(), 500);
}
