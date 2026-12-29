<?php
declare(strict_types=1); // Aktifkan mode tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // Muat file konfigurasi dan helper utama API

/**
 * Counts how many trailing incoming messages in a 1-on-1 thread have NOT been replied to
 * by $viewerId yet. Once $viewerId sends a reply (so the latest message is from $viewerId),
 * the unreplied count becomes 0!
 */
function countUnrepliedInPair(PDO $pdo, int $viewerId, int $partnerId): int { // Definisi fungsi pembantu di backend PHP
    if ($viewerId <= 0 || $partnerId <= 0) { // Pengecekan kondisi logika endpoint
        return 0; // Kembalikan nilai hasil fungsi
    }
    // Find id_chat of the latest message sent BY $viewerId TO $partnerId
    $lastReplyStmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
        'SELECT COALESCE(MAX(id_chat), 0) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ?' // Eksekusi instruksi backend PHP
    );
    $lastReplyStmt->execute([$viewerId, $partnerId]); // Jalankan query SQL dengan parameter yang diikat
    $lastMyChatId = (int)$lastReplyStmt->fetchColumn(); // Ambil baris hasil query dari database MySQL

    // Count incoming messages from $partnerId to $viewerId AFTER $lastMyChatId
    $incomingStmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
        'SELECT COUNT(*) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ? AND id_chat > ?' // Eksekusi instruksi backend PHP
    );
    $incomingStmt->execute([$partnerId, $viewerId, $lastMyChatId]); // Jalankan query SQL dengan parameter yang diikat
    return (int)$incomingStmt->fetchColumn(); // Ambil baris hasil query dari database MySQL
}

try { // Blok eksekusi aman untuk menangkap error server
    $pdo = getPdo(); // Buka koneksi PDO ke database MySQL
    $user = requireAuth($pdo); // Verifikasi token login user yang sedang mengakses API

    $adminRow = $pdo->query('SELECT id_user, nama, email FROM users WHERE role = "admin" ORDER BY id_user ASC LIMIT 1')->fetch(); // Ambil baris hasil query dari database MySQL
    $adminId = $adminRow ? (int)$adminRow['id_user'] : 1; // Eksekusi instruksi backend PHP

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // Pengecekan kondisi logika endpoint
        $action = $_GET['action'] ?? 'messages'; // Eksekusi instruksi backend PHP

        // Fast lightweight badge endpoint: returns unreplied message count for topbar icon
        if ($action === 'unread_count') { // Pengecekan kondisi logika endpoint
            if ($user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
                $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN); // Ambil baris hasil query dari database MySQL
                $totalUnreplied = 0; // Eksekusi instruksi backend PHP
                $byPartner = []; // Eksekusi instruksi backend PHP
                foreach ($penyewaIds as $pid) { // Perulangan memproses setiap baris data
                    $c = countUnrepliedInPair($pdo, $user['id_user'], (int)$pid); // Eksekusi instruksi backend PHP
                    if ($c > 0) { // Pengecekan kondisi logika endpoint
                        $totalUnreplied += $c; // Eksekusi instruksi backend PHP
                        $byPartner[(int)$pid] = $c; // Eksekusi instruksi backend PHP
                    }
                }
                jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                    'ok' => true, // Eksekusi instruksi backend PHP
                    'unreplied_count' => $totalUnreplied, // Eksekusi instruksi backend PHP
                    'by_partner' => $byPartner, // Eksekusi instruksi backend PHP
                ]);
            } else { // Eksekusi instruksi backend PHP
                $count = countUnrepliedInPair($pdo, $user['id_user'], $adminId); // Eksekusi instruksi backend PHP
                jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                    'ok' => true, // Eksekusi instruksi backend PHP
                    'unreplied_count' => $count, // Eksekusi instruksi backend PHP
                ]);
            }
        }

        // Admin thread list: all registered penyewa with latest message + unreplied_count per tenant!
        if ($action === 'threads' && $user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
            $stmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
                'SELECT u.id_user, u.nama, u.email, u.no_hp,
                        (SELECT p.pesan FROM pesan_chat p
                         WHERE (p.id_pengirim = u.id_user AND p.id_penerima = ?)
                            OR (p.id_pengirim = ? AND p.id_penerima = u.id_user)
                         ORDER BY p.id_chat DESC LIMIT 1) AS pesan_terakhir,
                        (SELECT p.waktu FROM pesan_chat p
                         WHERE (p.id_pengirim = u.id_user AND p.id_penerima = ?)
                            OR (p.id_pengirim = ? AND p.id_penerima = u.id_user)
                         ORDER BY p.id_chat DESC LIMIT 1) AS waktu_terakhir
                 FROM users u
                 WHERE u.role = "penyewa"
                 ORDER BY COALESCE(waktu_terakhir, u.created_at) DESC'
            );
            $stmt->execute([$user['id_user'], $user['id_user'], $user['id_user'], $user['id_user']]); // Jalankan query SQL dengan parameter yang diikat
            $threads = []; // Eksekusi instruksi backend PHP
            $totalUnreplied = 0; // Eksekusi instruksi backend PHP
            foreach ($stmt->fetchAll() as $t) { // Ambil baris hasil query dari database MySQL
                $pid = (int)$t['id_user']; // Eksekusi instruksi backend PHP
                $unreplied = countUnrepliedInPair($pdo, $user['id_user'], $pid); // Eksekusi instruksi backend PHP
                $totalUnreplied += $unreplied; // Eksekusi instruksi backend PHP
                $threads[] = [ // Eksekusi instruksi backend PHP
                    'id_user' => $pid, // Eksekusi instruksi backend PHP
                    'nama' => $t['nama'], // Eksekusi instruksi backend PHP
                    'email' => $t['email'], // Eksekusi instruksi backend PHP
                    'no_hp' => (string)($t['no_hp'] ?? ''), // Eksekusi instruksi backend PHP
                    'pesan_terakhir' => (string)($t['pesan_terakhir'] ?? 'Belum ada percakapan'), // Eksekusi instruksi backend PHP
                    'waktu_terakhir' => $t['waktu_terakhir'], // Eksekusi instruksi backend PHP
                    'unreplied_count' => $unreplied, // Eksekusi instruksi backend PHP
                ];
            }
            jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
                'ok' => true, // Eksekusi instruksi backend PHP
                'unreplied_count' => $totalUnreplied, // Eksekusi instruksi backend PHP
                'threads' => $threads, // Eksekusi instruksi backend PHP
            ]);
        }

        if ($user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
            $partnerId = (int)($_GET['partner_id'] ?? 0); // Eksekusi instruksi backend PHP
            if ($partnerId <= 0) { // Pengecekan kondisi logika endpoint
                $firstPenyewa = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa" ORDER BY id_user ASC LIMIT 1')->fetch(); // Ambil baris hasil query dari database MySQL
                $partnerId = $firstPenyewa ? (int)$firstPenyewa['id_user'] : 0; // Eksekusi instruksi backend PHP
            }
        } else { // Eksekusi instruksi backend PHP
            $partnerId = $adminId; // Eksekusi instruksi backend PHP
        }

        if ($partnerId <= 0) { // Pengecekan kondisi logika endpoint
            jsonResponse(['ok' => true, 'messages' => [], 'partner' => null, 'unreplied_count' => 0]); // Kirim hasil respon sukses berformat JSON ke aplikasi
        }

        $pStmt = $pdo->prepare('SELECT id_user, nama, email, role FROM users WHERE id_user = ? LIMIT 1'); // Siapkan query SQL aman (prepared statement) anti SQL Injection
        $pStmt->execute([$partnerId]); // Jalankan query SQL dengan parameter yang diikat
        $partner = $pStmt->fetch(); // Ambil baris hasil query dari database MySQL

        $mStmt = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
            'SELECT c.id_chat, c.id_pengirim, c.id_penerima, c.pesan, c.waktu,
                    u.nama AS nama_pengirim, u.role AS role_pengirim
             FROM pesan_chat c
             JOIN users u ON u.id_user = c.id_pengirim
             WHERE (c.id_pengirim = ? AND c.id_penerima = ?)
                OR (c.id_pengirim = ? AND c.id_penerima = ?)
             ORDER BY c.waktu ASC, c.id_chat ASC'
        );
        $mStmt->execute([$user['id_user'], $partnerId, $partnerId, $user['id_user']]); // Jalankan query SQL dengan parameter yang diikat

        $messages = []; // Eksekusi instruksi backend PHP
        foreach ($mStmt->fetchAll() as $m) { // Ambil baris hasil query dari database MySQL
            $messages[] = [ // Eksekusi instruksi backend PHP
                'id_chat' => (int)$m['id_chat'], // Eksekusi instruksi backend PHP
                'id_pengirim' => (int)$m['id_pengirim'], // Eksekusi instruksi backend PHP
                'id_penerima' => (int)$m['id_penerima'], // Eksekusi instruksi backend PHP
                'nama_pengirim' => $m['nama_pengirim'], // Eksekusi instruksi backend PHP
                'role_pengirim' => $m['role_pengirim'], // Eksekusi instruksi backend PHP
                'pesan' => $m['pesan'], // Eksekusi instruksi backend PHP
                'waktu' => $m['waktu'], // Eksekusi instruksi backend PHP
            ];
        }

        if ($user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
            $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN); // Ambil baris hasil query dari database MySQL
            $unrepliedTotal = 0; // Eksekusi instruksi backend PHP
            foreach ($penyewaIds as $pid) { // Perulangan memproses setiap baris data
                $unrepliedTotal += countUnrepliedInPair($pdo, $user['id_user'], (int)$pid); // Eksekusi instruksi backend PHP
            }
        } else { // Eksekusi instruksi backend PHP
            $unrepliedTotal = countUnrepliedInPair($pdo, $user['id_user'], $adminId); // Eksekusi instruksi backend PHP
        }

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'unreplied_count' => $unrepliedTotal, // Eksekusi instruksi backend PHP
            'partner' => $partner ? [ // Eksekusi instruksi backend PHP
                'id_user' => (int)$partner['id_user'], // Eksekusi instruksi backend PHP
                'nama' => $partner['nama'], // Eksekusi instruksi backend PHP
                'email' => $partner['email'], // Eksekusi instruksi backend PHP
                'role' => $partner['role'], // Eksekusi instruksi backend PHP
            ] : null, // Eksekusi instruksi backend PHP
            'messages' => $messages, // Eksekusi instruksi backend PHP
        ]);
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST') { // Pengecekan kondisi logika endpoint
        $in = readJsonInput(); // Baca dan parse data JSON yang dikirim dari aplikasi
        $pesan = trim((string)($in['pesan'] ?? '')); // Eksekusi instruksi backend PHP
        if ($pesan === '') { // Pengecekan kondisi logika endpoint
            jsonError('Isi pesan tidak boleh kosong.'); // Kirim pesan error berformat JSON ke aplikasi
        }

        if ($user['role'] === 'admin') { // Pengecekan kondisi logika endpoint
            $idPenerima = (int)($in['id_penerima'] ?? 0); // Eksekusi instruksi backend PHP
            if ($idPenerima <= 0) { // Pengecekan kondisi logika endpoint
                jsonError('Pilih penyewa penerima pesan terlebih dahulu.'); // Kirim pesan error berformat JSON ke aplikasi
            }
        } else { // Eksekusi instruksi backend PHP
            $idPenerima = $adminId; // Eksekusi instruksi backend PHP
        }

        $ins = $pdo->prepare( // Siapkan query SQL aman (prepared statement) anti SQL Injection
            'INSERT INTO pesan_chat (id_pengirim, id_penerima, pesan, waktu) VALUES (?, ?, ?, NOW())' // Eksekusi instruksi backend PHP
        );
        $ins->execute([$user['id_user'], $idPenerima, $pesan]); // Jalankan query SQL dengan parameter yang diikat

        jsonResponse([ // Kirim hasil respon sukses berformat JSON ke aplikasi
            'ok' => true, // Eksekusi instruksi backend PHP
            'id_chat' => (int)$pdo->lastInsertId(), // Eksekusi instruksi backend PHP
            'waktu' => date('Y-m-d H:i:s'), // Eksekusi instruksi backend PHP
        ], 201); // Eksekusi instruksi backend PHP
    }

    jsonError('Metode tidak didukung.', 405); // Kirim pesan error berformat JSON ke aplikasi
} catch (Throwable $e) { // Tangani error dan kembalikan respon JSON error
    jsonError('Kesalahan server chat: ' . $e->getMessage(), 500); // Kirim pesan error berformat JSON ke aplikasi
}
