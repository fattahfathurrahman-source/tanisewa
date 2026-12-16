<?php
declare(strict_types=1);

// Serves uploaded / master image files with clean CORS headers for Flutter Web & Mobile
if (!function_exists('apache_get_modules') || !in_array('mod_headers', apache_get_modules(), true)) {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Api-Token');
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$rel = isset($_GET['f']) ? trim((string)$_GET['f']) : '';
$rel = str_replace(['\\', '..'], ['/', ''], $rel);
$rel = ltrim($rel, '/');

if ($rel === '' || !str_starts_with($rel, 'uploads/')) {
    http_response_code(400);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Invalid media path';
    exit;
}

$fullPath = __DIR__ . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $rel);
if (!is_file($fullPath)) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'File not found';
    exit;
}

$ext = strtolower(pathinfo($fullPath, PATHINFO_EXTENSION));
$mime = match ($ext) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    'gif' => 'image/gif',
    default => 'image/jpeg',
};

header('Content-Type: ' . $mime);
header('Content-Length: ' . (string)filesize($fullPath));
header('Cache-Control: public, max-age=86400');
readfile($fullPath);
exit;
