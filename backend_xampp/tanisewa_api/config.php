<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP

// CORS headers are managed centrally in .htaccess; only emit via PHP if mod_headers isn't active
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) { // cek kondisi sebelum lanjut
    header('Access-Control-Allow-Origin: *'); // jalankan perintah PHP ini
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS'); // jalankan perintah PHP ini
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token'); // jalankan perintah PHP ini
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { // cek kondisi sebelum lanjut
    http_response_code(204); // jalankan perintah PHP ini
    exit; // jalankan perintah PHP ini
}

header('Content-Type: application/json; charset=utf-8'); // jalankan perintah PHP ini
date_default_timezone_set('Asia/Jakarta'); // jalankan perintah PHP ini

define('DB_HOST', getenv('MYSQLHOST') ?: (getenv('DB_HOST') ?: '127.0.0.1')); // jalankan perintah PHP ini
define('DB_PORT', (int)(getenv('MYSQLPORT') ?: (getenv('DB_PORT') ?: 3306))); // jalankan perintah PHP ini
define('DB_NAME', getenv('MYSQLDATABASE') ?: (getenv('DB_NAME') ?: 'tanisewa_db')); // jalankan perintah PHP ini
define('DB_USER', getenv('MYSQLUSER') ?: (getenv('DB_USER') ?: 'root')); // jalankan perintah PHP ini
define('DB_PASS', getenv('MYSQLPASSWORD') !== false ? (string)getenv('MYSQLPASSWORD') : (getenv('DB_PASS') !== false ? (string)getenv('DB_PASS') : '')); // jalankan perintah PHP ini

function getPdo(): PDO { // buat fungsi bantu getPdo
    static $pdo = null; // jalankan perintah PHP ini
    if ($pdo === null) { // cek kondisi sebelum lanjut
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME); // olah isi variabel $dsn
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [ // olah isi variabel $pdo
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, // jalankan perintah PHP ini
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC, // jalankan perintah PHP ini
            PDO::ATTR_EMULATE_PREPARES => false, // jalankan perintah PHP ini
        ]);
    }
    return $pdo; // kembalikan hasil fungsinya
}

function jsonResponse(array $payload, int $statusCode = 200): never { // buat fungsi bantu jsonResponse
    http_response_code($statusCode); // jalankan perintah PHP ini
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES); // jalankan perintah PHP ini
    exit; // jalankan perintah PHP ini
}

function jsonError(string $message, int $statusCode = 400): never { // buat fungsi bantu jsonError
    jsonResponse(['ok' => false, 'message' => $message], $statusCode); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
}

function readJsonInput(): array { // buat fungsi bantu readJsonInput
    $raw = file_get_contents('php://input'); // olah isi variabel $raw
    if ($raw === false || trim($raw) === '') { // cek kondisi sebelum lanjut
        return $_POST ?: []; // kembalikan hasil fungsinya
    }
    $decoded = json_decode($raw, true); // olah isi variabel $decoded
    if (is_array($decoded)) { // cek kondisi sebelum lanjut
        return $decoded; // kembalikan hasil fungsinya
    }
    return $_POST ?: []; // kembalikan hasil fungsinya
}

function getBearerToken(): ?string { // buat fungsi bantu getBearerToken
    $headers = []; // olah isi variabel $headers
    if (function_exists('getallheaders')) { // cek kondisi sebelum lanjut
        foreach (getallheaders() as $k => $v) { // ulang untuk setiap baris data
            $headers[strtolower((string)$k)] = $v; // olah isi variabel $headers[strtolower((string)$k)]
        }
    }
    $auth = $headers['authorization'] ?? ($_SERVER['HTTP_AUTHORIZATION'] ?? ''); // olah isi variabel $auth
    if (preg_match('/Bearer\s+([A-Za-z0-9._-]+)/i', (string)$auth, $m)) { // cek kondisi sebelum lanjut
        return $m[1]; // kembalikan hasil fungsinya
    }
    $custom = $headers['x-api-token'] ?? ($_SERVER['HTTP_X_API_TOKEN'] ?? null); // olah isi variabel $custom
    if ($custom) { // cek kondisi sebelum lanjut
        return trim((string)$custom); // kembalikan hasil fungsinya
    }
    return isset($_GET['token']) ? trim((string)$_GET['token']) : null; // kembalikan hasil fungsinya
}

function requireAuth(PDO $pdo, ?string $requiredRole = null): array { // buat fungsi bantu requireAuth
    $token = getBearerToken(); // olah isi variabel $token
    if (!$token) { // cek kondisi sebelum lanjut
        jsonError('Sesi login tidak ditemukan. Silakan masuk kembali.', 401); // kirim pesan error ke aplikasi dalam bentuk JSON
    }
    $stmt = $pdo->prepare('SELECT id_user, nama, email, role, no_hp, alamat FROM users WHERE api_token = ? LIMIT 1'); // siapkan perintah SQL ke database
    $stmt->execute([$token]); // jalankan perintah SQL tadi dengan datanya
    $user = $stmt->fetch(); // ambil hasil datanya dari database
    if (!$user) { // cek kondisi sebelum lanjut
        jsonError('Sesi login tidak valid atau telah berakhir. Silakan masuk kembali.', 401); // kirim pesan error ke aplikasi dalam bentuk JSON
    }
    if ($requiredRole !== null && $user['role'] !== $requiredRole) { // cek kondisi sebelum lanjut
        jsonError('Akses ditolak: fitur ini khusus untuk ' . $requiredRole . '.', 403); // kirim pesan error ke aplikasi dalam bentuk JSON
    }
    $user['id_user'] = (int)$user['id_user']; // olah isi variabel $user['id_user']
    return $user; // kembalikan hasil fungsinya
}

/**
 * Saves a base64 data URI (`data:image/jpeg;base64,...`) into `uploads/$subDir/`
 * and returns the relative path (`uploads/$subDir/filename.jpg`).
 */
function saveBase64Image(string $dataUri, string $subDir, string $prefix = 'img'): string { // buat fungsi bantu saveBase64Image
    if (!str_starts_with($dataUri, 'data:image')) { // cek kondisi sebelum lanjut
        return $dataUri; // kembalikan hasil fungsinya
    }
    $parts = explode(',', $dataUri, 2); // olah isi variabel $parts
    if (count($parts) !== 2) { // cek kondisi sebelum lanjut
        jsonError('Format gambar tidak valid.'); // kirim pesan error ke aplikasi dalam bentuk JSON
    }
    $meta = $parts[0]; // olah isi variabel $meta
    $binary = base64_decode($parts[1], true); // olah isi variabel $binary
    if ($binary === false || strlen($binary) === 0) { // cek kondisi sebelum lanjut
        jsonError('Data gambar gagal didekode.'); // kirim pesan error ke aplikasi dalam bentuk JSON
    }

    $ext = 'jpg'; // olah isi variabel $ext
    if (str_contains($meta, 'image/png')) { // cek kondisi sebelum lanjut
        $ext = 'png'; // olah isi variabel $ext
    } elseif (str_contains($meta, 'image/webp')) { // cek kondisi sebelum lanjut
        $ext = 'webp'; // olah isi variabel $ext
    }

    $baseUploads = __DIR__ . DIRECTORY_SEPARATOR . 'uploads' . DIRECTORY_SEPARATOR . $subDir; // olah isi variabel $baseUploads
    if (!is_dir($baseUploads) && !mkdir($baseUploads, 0775, true) && !is_dir($baseUploads)) { // cek kondisi sebelum lanjut
        jsonError('Gagal membuat direktori upload di server.', 500); // kirim pesan error ke aplikasi dalam bentuk JSON
    }

    $filename = sprintf('%s_%s_%s.%s', $prefix, date('Ymd_His'), bin2hex(random_bytes(4)), $ext); // olah isi variabel $filename
    $fullPath = $baseUploads . DIRECTORY_SEPARATOR . $filename; // olah isi variabel $fullPath
    if (file_put_contents($fullPath, $binary) === false) { // cek kondisi sebelum lanjut
        jsonError('Gagal menyimpan file gambar ke server.', 500); // kirim pesan error ke aplikasi dalam bentuk JSON
    }

    return 'uploads/' . trim($subDir, '/') . '/' . $filename; // kembalikan hasil fungsinya
}
