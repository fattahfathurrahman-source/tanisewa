<?php
declare(strict_types=1);

// CORS headers are managed centrally in .htaccess; only emit via PHP if mod_headers isn't active
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token');
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

header('Content-Type: application/json; charset=utf-8');
date_default_timezone_set('Asia/Jakarta');

define('DB_HOST', getenv('MYSQLHOST') ?: (getenv('DB_HOST') ?: '127.0.0.1'));
define('DB_PORT', (int)(getenv('MYSQLPORT') ?: (getenv('DB_PORT') ?: 3306)));
define('DB_NAME', getenv('MYSQLDATABASE') ?: (getenv('DB_NAME') ?: 'tanisewa_db'));
define('DB_USER', getenv('MYSQLUSER') ?: (getenv('DB_USER') ?: 'root'));
define('DB_PASS', getenv('MYSQLPASSWORD') !== false ? (string)getenv('MYSQLPASSWORD') : (getenv('DB_PASS') !== false ? (string)getenv('DB_PASS') : ''));

function getPdo(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME);
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
    }
    return $pdo;
}

function jsonResponse(array $payload, int $statusCode = 200): never {
    http_response_code($statusCode);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function jsonError(string $message, int $statusCode = 400): never {
    jsonResponse(['ok' => false, 'message' => $message], $statusCode);
}

function readJsonInput(): array {
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return $_POST ?: [];
    }
    $decoded = json_decode($raw, true);
    if (is_array($decoded)) {
        return $decoded;
    }
    return $_POST ?: [];
}

function getBearerToken(): ?string {
    $headers = [];
    if (function_exists('getallheaders')) {
        foreach (getallheaders() as $k => $v) {
            $headers[strtolower((string)$k)] = $v;
        }
    }
    $auth = $headers['authorization'] ?? ($_SERVER['HTTP_AUTHORIZATION'] ?? '');
    if (preg_match('/Bearer\s+([A-Za-z0-9._-]+)/i', (string)$auth, $m)) {
        return $m[1];
    }
    $custom = $headers['x-api-token'] ?? ($_SERVER['HTTP_X_API_TOKEN'] ?? null);
    if ($custom) {
        return trim((string)$custom);
    }
    return isset($_GET['token']) ? trim((string)$_GET['token']) : null;
}

function requireAuth(PDO $pdo, ?string $requiredRole = null): array {
    $token = getBearerToken();
    if (!$token) {
        jsonError('Sesi login tidak ditemukan. Silakan masuk kembali.', 401);
    }
    $stmt = $pdo->prepare('SELECT id_user, nama, email, role, no_hp, alamat FROM users WHERE api_token = ? LIMIT 1');
    $stmt->execute([$token]);
    $user = $stmt->fetch();
    if (!$user) {
        jsonError('Sesi login tidak valid atau telah berakhir. Silakan masuk kembali.', 401);
    }
    if ($requiredRole !== null && $user['role'] !== $requiredRole) {
        jsonError('Akses ditolak: fitur ini khusus untuk ' . $requiredRole . '.', 403);
    }
    $user['id_user'] = (int)$user['id_user'];
    return $user;
}

/**
 * Saves a base64 data URI (`data:image/jpeg;base64,...`) into `uploads/$subDir/`
 * and returns the relative path (`uploads/$subDir/filename.jpg`).
 */
function saveBase64Image(string $dataUri, string $subDir, string $prefix = 'img'): string {
    if (!str_starts_with($dataUri, 'data:image')) {
        return $dataUri;
    }
    $parts = explode(',', $dataUri, 2);
    if (count($parts) !== 2) {
        jsonError('Format gambar tidak valid.');
    }
    $meta = $parts[0];
    $binary = base64_decode($parts[1], true);
    if ($binary === false || strlen($binary) === 0) {
        jsonError('Data gambar gagal didekode.');
    }

    $ext = 'jpg';
    if (str_contains($meta, 'image/png')) {
        $ext = 'png';
    } elseif (str_contains($meta, 'image/webp')) {
        $ext = 'webp';
    }

    $baseUploads = __DIR__ . DIRECTORY_SEPARATOR . 'uploads' . DIRECTORY_SEPARATOR . $subDir;
    if (!is_dir($baseUploads) && !mkdir($baseUploads, 0775, true) && !is_dir($baseUploads)) {
        jsonError('Gagal membuat direktori upload di server.', 500);
    }

    $filename = sprintf('%s_%s_%s.%s', $prefix, date('Ymd_His'), bin2hex(random_bytes(4)), $ext);
    $fullPath = $baseUploads . DIRECTORY_SEPARATOR . $filename;
    if (file_put_contents($fullPath, $binary) === false) {
        jsonError('Gagal menyimpan file gambar ke server.', 500);
    }

    return 'uploads/' . trim($subDir, '/') . '/' . $filename;
}
