<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

try {
    $pdo = getPdo();
    $tables = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN);
    jsonResponse([
        'ok' => true,
        'service' => 'TaniSewa REST API (XAMPP PHP + MySQL)',
        'database' => DB_NAME,
        'tables' => $tables,
        'server_time' => date('Y-m-d H:i:s'),
    ]);
} catch (Throwable $e) {
    jsonError('Koneksi database gagal: ' . $e->getMessage(), 500);
}
