<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP

// CORS headers are managed centrally in .htaccess; only emit via PHP if mod_headers isn't active
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) { // Pengecekan kondisi logika endpoint
    header('Access-Control-Allow-Origin: *'); // Eksekusi instruksi backend PHP
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS'); // Eksekusi instruksi backend PHP
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token'); // Eksekusi instruksi backend PHP
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { // Pengecekan kondisi logika endpoint
    http_response_code(204); // Eksekusi instruksi backend PHP
    exit; // Eksekusi instruksi backend PHP
}

header('Content-Type: application/json; charset=utf-8'); // Eksekusi instruksi backend PHP
date_default_timezone_set('Asia/Jakarta'); // Eksekusi instruksi backend PHP

define('DB_HOST', getenv('MYSQLHOST') ?: (getenv('DB_HOST') ?: '127.0.0.1')); // Eksekusi instruksi backend PHP
define('DB_PORT', (int)(getenv('MYSQLPORT') ?: (getenv('DB_PORT') ?: 3306))); // Eksekusi instruksi backend PHP
define('DB_NAME', getenv('MYSQLDATABASE') ?: (getenv('DB_NAME') ?: 'tanisewa_db')); // Eksekusi instruksi backend PHP
define('DB_USER', getenv('MYSQLUSER') ?: (getenv('DB_USER') ?: 'root')); // Eksekusi instruksi backend PHP
define('DB_PASS', getenv('MYSQLPASSWORD') !== false ? (string)getenv('MYSQLPASSWORD') : (getenv('DB_PASS') !== false ? (string)getenv('DB_PASS') : '')); // Eksekusi instruksi backend PHP

function getPdo(): PDO { // Definisi fungsi pembantu di backend PHP
    static $pdo = null; // Eksekusi instruksi backend PHP
    if ($pdo === null) { // Pengecekan kondisi logika endpoint
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME); // Eksekusi instruksi backend PHP
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [ // Eksekusi instruksi backend PHP
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, // Eksekusi instruksi backend PHP
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC, // Eksekusi instruksi backend PHP
            PDO::ATTR_EMULATE_PREPARES => false, // Eksekusi instruksi backend PHP
        ]);
    }
    return $pdo; // Kembalikan nilai hasil fungsi
}

function jsonResponse(array $payload, int $statusCode = 200): never { // Definisi fungsi pembantu di backend PHP
    http_response_code($statusCode); // Eksekusi instruksi backend PHP
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES); // Eksekusi instruksi backend PHP
    exit; // Eksekusi instruksi backend PHP
}

function jsonError(string $message, int $statusCode = 400): never { // Definisi fungsi pembantu di backend PHP
    jsonResponse(['ok' => false, 'message' => $message], $statusCode); // Kirim hasil respon sukses berformat JSON ke aplikasi
}

function readJsonInput(): array { // Definisi fungsi pembantu di backend PHP
    $raw = file_get_contents('php://input'); // Eksekusi instruksi backend PHP
    if ($raw === false || trim($raw) === '') { // Pengecekan kondisi logika endpoint
        return $_POST ?: []; // Kembalikan nilai hasil fungsi
    }
    $decoded = json_decode($raw, true); // Eksekusi instruksi backend PHP
    if (is_array($decoded)) { // Pengecekan kondisi logika endpoint
        return $decoded; // Kembalikan nilai hasil fungsi
    }
    return $_POST ?: []; // Kembalikan nilai hasil fungsi
}

function getBearerToken(): ?string { // Definisi fungsi pembantu di backend PHP
    $headers = []; // Eksekusi instruksi backend PHP
    if (function_exists('getallheaders')) { // Pengecekan kondisi logika endpoint
        foreach (getallheaders() as $k => $v) { // Perulangan memproses setiap baris data
            $headers[strtolower((string)$k)] = $v; // Eksekusi instruksi backend PHP
        }
    }
    $auth = $headers['authorization'] ?? ($_SERVER['HTTP_AUTHORIZATION'] ?? ''); // Eksekusi instruksi backend PHP
    if (preg_match('/Bearer\s+([A-Za-z0-9._-]+)/i', (string)$auth, $m)) { // Pengecekan kondisi logika endpoint
        return $m[1]; // Kembalikan nilai hasil fungsi
    }
    $custom = $headers['x-api-token'] ?? ($_SERVER['HTTP_X_API_TOKEN'] ?? null); // Eksekusi instruksi backend PHP
    if ($custom) { // Pengecekan kondisi logika endpoint
        return trim((string)$custom); // Kembalikan nilai hasil fungsi
    }
    return isset($_GET['token']) ? trim((string)$_GET['token']) : null; // Kembalikan nilai hasil fungsi
}

function requireAuth(PDO $pdo, ?string $requiredRole = null): array { // Definisi fungsi pembantu di backend PHP
    $token = getBearerToken(); // Eksekusi instruksi backend PHP
    if (!$token) { // Pengecekan kondisi logika endpoint
        jsonError('Sesi login tidak ditemukan. Silakan masuk kembali.', 401); // Kirim pesan error berformat JSON ke aplikasi
    }
    $stmt = $pdo->prepare('SELECT id_user, nama, email, role, no_hp, alamat FROM users WHERE api_token = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
    $stmt->execute([$token]); // Jalankan query SQL dengan parameter yang diikat
    $user = $stmt->fetch(); // Ambil baris hasil query dari database MySQL
    if (!$user) { // Pengecekan kondisi logika endpoint
        jsonError('Sesi login tidak valid atau telah berakhir. Silakan masuk kembali.', 401); // Kirim pesan error berformat JSON ke aplikasi
    }
    if ($requiredRole !== null && $user['role'] !== $requiredRole) { // Pengecekan kondisi logika endpoint
        jsonError('Akses ditolak: fitur ini khusus untuk ' . $requiredRole . '.', 403); // Kirim pesan error berformat JSON ke aplikasi
    }
    $user['id_user'] = (int)$user['id_user']; // Eksekusi instruksi backend PHP
    return $user; // Kembalikan nilai hasil fungsi
}

/**
 * Saves a base64 data URI (`data:image/jpeg;base64,...`) into `uploads/$subDir/`
 * and returns the relative path (`uploads/$subDir/filename.jpg`).
 */
function saveBase64Image(string $dataUri, string $subDir, string $prefix = 'img'): string { // Definisi fungsi pembantu di backend PHP
    if (!str_starts_with($dataUri, 'data:image')) { // Pengecekan kondisi logika endpoint
        return $dataUri; // Kembalikan nilai hasil fungsi
    }
    $parts = explode(',', $dataUri, 2); // Eksekusi instruksi backend PHP
    if (count($parts) !== 2) { // Pengecekan kondisi logika endpoint
        jsonError('Format gambar tidak valid.'); // Kirim pesan error berformat JSON ke aplikasi
    }
    $meta = $parts[0]; // Eksekusi instruksi backend PHP
    $binary = base64_decode($parts[1], true); // Eksekusi instruksi backend PHP
    if ($binary === false || strlen($binary) === 0) { // Pengecekan kondisi logika endpoint
        jsonError('Data gambar gagal didekode.'); // Kirim pesan error berformat JSON ke aplikasi
    }

    $ext = 'jpg'; // Eksekusi instruksi backend PHP
    if (str_contains($meta, 'image/png')) { // Pengecekan kondisi logika endpoint
        $ext = 'png'; // Eksekusi instruksi backend PHP
    } elseif (str_contains($meta, 'image/webp')) { // Pengecekan kondisi logika endpoint
        $ext = 'webp'; // Eksekusi instruksi backend PHP
    }

    $baseUploads = __DIR__ . DIRECTORY_SEPARATOR . 'uploads' . DIRECTORY_SEPARATOR . $subDir; // Eksekusi instruksi backend PHP
    if (!is_dir($baseUploads) && !mkdir($baseUploads, 0775, true) && !is_dir($baseUploads)) { // Pengecekan kondisi logika endpoint
        jsonError('Gagal membuat direktori upload di server.', 500); // Kirim pesan error berformat JSON ke aplikasi
    }

    $filename = sprintf('%s_%s_%s.%s', $prefix, date('Ymd_His'), bin2hex(random_bytes(4)), $ext); // Eksekusi instruksi backend PHP
    $fullPath = $baseUploads . DIRECTORY_SEPARATOR . $filename; // Eksekusi instruksi backend PHP
    if (file_put_contents($fullPath, $binary) === false) { // Pengecekan kondisi logika endpoint
        jsonError('Gagal menyimpan file gambar ke server.', 500); // Kirim pesan error berformat JSON ke aplikasi
    }

    return 'uploads/' . trim($subDir, '/') . '/' . $filename; // Kembalikan nilai hasil fungsi
}
