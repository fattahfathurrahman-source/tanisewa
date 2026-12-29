<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP

// Serves uploaded / master image files with clean CORS headers for Flutter Web & Mobile
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) { // Pengecekan kondisi logika endpoint
    header('Access-Control-Allow-Origin: *'); // Eksekusi instruksi backend PHP
    header('Access-Control-Allow-Methods: GET, OPTIONS'); // Eksekusi instruksi backend PHP
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token'); // Eksekusi instruksi backend PHP
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { // Pengecekan kondisi logika endpoint
    http_response_code(204); // Eksekusi instruksi backend PHP
    exit; // Eksekusi instruksi backend PHP
}

$rel = isset($_GET['f']) ? trim((string)$_GET['f']) : ''; // Eksekusi instruksi backend PHP
$rel = str_replace(['\\', '..'], ['/', ''], $rel); // Eksekusi instruksi backend PHP
$rel = ltrim($rel, '/'); // Eksekusi instruksi backend PHP

if ($rel === '' || !str_starts_with($rel, 'uploads/')) { // Pengecekan kondisi logika endpoint
    http_response_code(400); // Eksekusi instruksi backend PHP
    header('Content-Type: text/plain; charset=utf-8'); // Eksekusi instruksi backend PHP
    echo 'Invalid media path'; // Eksekusi instruksi backend PHP
    exit; // Eksekusi instruksi backend PHP
}

$fullPath = __DIR__ . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $rel); // Eksekusi instruksi backend PHP
if (!is_file($fullPath)) { // Pengecekan kondisi logika endpoint
    http_response_code(404); // Eksekusi instruksi backend PHP
    header('Content-Type: text/plain; charset=utf-8'); // Eksekusi instruksi backend PHP
    echo 'File not found'; // Eksekusi instruksi backend PHP
    exit; // Eksekusi instruksi backend PHP
}

$ext = strtolower(pathinfo($fullPath, PATHINFO_EXTENSION)); // Eksekusi instruksi backend PHP
$mime = match ($ext) { // Eksekusi instruksi backend PHP
    'png' => 'image/png', // Eksekusi instruksi backend PHP
    'webp' => 'image/webp', // Eksekusi instruksi backend PHP
    'gif' => 'image/gif', // Eksekusi instruksi backend PHP
    default => 'image/jpeg', // Eksekusi instruksi backend PHP
};

header('Content-Type: ' . $mime); // Eksekusi instruksi backend PHP
header('Content-Length: ' . (string)filesize($fullPath)); // Eksekusi instruksi backend PHP
header('Cache-Control: public, max-age=86400'); // Eksekusi instruksi backend PHP
readfile($fullPath); // Eksekusi instruksi backend PHP
exit; // Eksekusi instruksi backend PHP
