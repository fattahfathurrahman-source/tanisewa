<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // Muat file konfigurasi dan helper utama API

try { // Blok eksekusi aman untuk menangkap error server
    $pdo = getPdo(); // Buka koneksi PDO ke database MySQL
    $tables = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN); // Ambil baris hasil query dari database MySQL
    jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
        'ok' => true, // Eksekusi instruksi backend PHP
        'service' => 'TaniSewa REST API (XAMPP PHP + MySQL)', // Eksekusi instruksi backend PHP
        'database' => DB_NAME, // Eksekusi instruksi backend PHP
        'tables' => $tables, // Eksekusi instruksi backend PHP
        'server_time' => date('Y-m-d H:i:s'), // Eksekusi instruksi backend PHP
    ]);
} catch (Throwable $e) { // Tangani error dan kembalikan respon JSON error
    jsonError('Koneksi database gagal: ' . $e->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
}
