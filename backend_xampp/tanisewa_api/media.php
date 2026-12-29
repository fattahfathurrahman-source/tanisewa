<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP

// Serves uploaded / master image files with clean CORS headers for Flutter Web & Mobile
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) { // cek kondisi sebelum lanjut
    header('Access-Control-Allow-Origin: *'); // jalankan perintah PHP ini
    header('Access-Control-Allow-Methods: GET, OPTIONS'); // jalankan perintah PHP ini
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token'); // jalankan perintah PHP ini
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { // cek kondisi sebelum lanjut
    http_response_code(204); // jalankan perintah PHP ini
    exit; // jalankan perintah PHP ini
}

$rel = isset($_GET['f']) ? trim((string)$_GET['f']) : ''; // olah isi variabel $rel
$rel = str_replace(['\\', '..'], ['/', ''], $rel); // olah isi variabel $rel
$rel = ltrim($rel, '/'); // olah isi variabel $rel

if ($rel === '' || !str_starts_with($rel, 'uploads/')) { // cek kondisi sebelum lanjut
    http_response_code(400); // jalankan perintah PHP ini
    header('Content-Type: text/plain; charset=utf-8'); // jalankan perintah PHP ini
    echo 'Invalid media path'; // jalankan perintah PHP ini
    exit; // jalankan perintah PHP ini
}

$fullPath = __DIR__ . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $rel); // olah isi variabel $fullPath
if (!is_file($fullPath)) { // cek kondisi sebelum lanjut
    http_response_code(404); // jalankan perintah PHP ini
    header('Content-Type: text/plain; charset=utf-8'); // jalankan perintah PHP ini
    echo 'File not found'; // jalankan perintah PHP ini
    exit; // jalankan perintah PHP ini
}

$ext = strtolower(pathinfo($fullPath, PATHINFO_EXTENSION)); // olah isi variabel $ext
$mime = match ($ext) { // olah isi variabel $mime
    'png' => 'image/png', // jalankan perintah PHP ini
    'webp' => 'image/webp', // jalankan perintah PHP ini
    'gif' => 'image/gif', // jalankan perintah PHP ini
    default => 'image/jpeg', // jalankan perintah PHP ini
};

header('Content-Type: ' . $mime); // jalankan perintah PHP ini
header('Content-Length: ' . (string)filesize($fullPath)); // jalankan perintah PHP ini
header('Cache-Control: public, max-age=86400'); // jalankan perintah PHP ini
readfile($fullPath); // jalankan perintah PHP ini
exit; // jalankan perintah PHP ini
