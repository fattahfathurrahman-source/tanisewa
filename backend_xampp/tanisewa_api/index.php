<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // panggil file pengaturan koneksi database

try { // coba jalankan perintah di bawah ini
    $pdo = getPdo(); // buka sambungan ke database MySQL
    $tables = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN); // ambil hasil datanya dari database
    jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        'ok' => true, // jalankan perintah PHP ini
        'service' => 'TaniSewa REST API (XAMPP PHP + MySQL)', // jalankan perintah PHP ini
        'database' => DB_NAME, // jalankan perintah PHP ini
        'tables' => $tables, // jalankan perintah PHP ini
        'server_time' => date('Y-m-d H:i:s'), // jalankan perintah PHP ini
    ]);
} catch (Throwable $e) { // kalau ada error, kirim pesan gagalnya
    jsonError('Koneksi database gagal: ' . $e->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
}
