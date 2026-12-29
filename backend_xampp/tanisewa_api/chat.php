<?php
declare(strict_types=1); // aktifkan aturan tipe data ketat di PHP
require_once __DIR__ . '/config.php'; // panggil file pengaturan koneksi database

/**
 * Counts how many trailing incoming messages in a 1-on-1 thread have NOT been replied to
 * by $viewerId yet. Once $viewerId sends a reply (so the latest message is from $viewerId),
 * the unreplied count becomes 0!
 */
function countUnrepliedInPair(PDO $pdo, int $viewerId, int $partnerId): int { // buat fungsi bantu countUnrepliedInPair
    if ($viewerId <= 0 || $partnerId <= 0) { // cek kondisi sebelum lanjut
        return 0; // kembalikan hasil fungsinya
    }
    // Find id_chat of the latest message sent BY $viewerId TO $partnerId
    $lastReplyStmt = $pdo->prepare( // siapkan perintah SQL ke database
        'SELECT COALESCE(MAX(id_chat), 0) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ?' // jalankan perintah PHP ini
    );
    $lastReplyStmt->execute([$viewerId, $partnerId]); // jalankan perintah SQL tadi dengan datanya
    $lastMyChatId = (int)$lastReplyStmt->fetchColumn(); // ambil hasil datanya dari database

    // Count incoming messages from $partnerId to $viewerId AFTER $lastMyChatId
    $incomingStmt = $pdo->prepare( // siapkan perintah SQL ke database
        'SELECT COUNT(*) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ? AND id_chat > ?' // jalankan perintah PHP ini
    );
    $incomingStmt->execute([$partnerId, $viewerId, $lastMyChatId]); // jalankan perintah SQL tadi dengan datanya
    return (int)$incomingStmt->fetchColumn(); // ambil hasil datanya dari database
}

try { // coba jalankan perintah di bawah ini
    $pdo = getPdo(); // buka sambungan ke database MySQL
    $user = requireAuth($pdo); // pastikan user sudah login dan tokennya sah

    $adminRow = $pdo->query('SELECT id_user, nama, email FROM users WHERE role = "admin" ORDER BY id_user ASC LIMIT 1')->fetch(); // ambil hasil datanya dari database
    $adminId = $adminRow ? (int)$adminRow['id_user'] : 1; // olah isi variabel $adminId

    if ($_SERVER['REQUEST_METHOD'] === 'GET') { // cek kondisi sebelum lanjut
        $action = $_GET['action'] ?? 'messages'; // olah isi variabel $action

        // Fast lightweight badge endpoint: returns unreplied message count for topbar icon
        if ($action === 'unread_count') { // cek kondisi sebelum lanjut
            if ($user['role'] === 'admin') { // cek kondisi sebelum lanjut
                $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN); // ambil hasil datanya dari database
                $totalUnreplied = 0; // olah isi variabel $totalUnreplied
                $byPartner = []; // olah isi variabel $byPartner
                foreach ($penyewaIds as $pid) { // ulang untuk setiap baris data
                    $c = countUnrepliedInPair($pdo, $user['id_user'], (int)$pid); // olah isi variabel $c
                    if ($c > 0) { // cek kondisi sebelum lanjut
                        $totalUnreplied += $c; // olah isi variabel $totalUnreplied +
                        $byPartner[(int)$pid] = $c; // olah isi variabel $byPartner[(int)$pid]
                    }
                }
                jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                    'ok' => true, // jalankan perintah PHP ini
                    'unreplied_count' => $totalUnreplied, // jalankan perintah PHP ini
                    'by_partner' => $byPartner, // jalankan perintah PHP ini
                ]);
            } else { // jalankan perintah PHP ini
                $count = countUnrepliedInPair($pdo, $user['id_user'], $adminId); // olah isi variabel $count
                jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                    'ok' => true, // jalankan perintah PHP ini
                    'unreplied_count' => $count, // jalankan perintah PHP ini
                ]);
            }
        }

        // Admin thread list: all registered penyewa with latest message + unreplied_count per tenant!
        if ($action === 'threads' && $user['role'] === 'admin') { // cek kondisi sebelum lanjut
            $stmt = $pdo->prepare( // siapkan perintah SQL ke database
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
            $stmt->execute([$user['id_user'], $user['id_user'], $user['id_user'], $user['id_user']]); // jalankan perintah SQL tadi dengan datanya
            $threads = []; // olah isi variabel $threads
            $totalUnreplied = 0; // olah isi variabel $totalUnreplied
            foreach ($stmt->fetchAll() as $t) { // ambil hasil datanya dari database
                $pid = (int)$t['id_user']; // olah isi variabel $pid
                $unreplied = countUnrepliedInPair($pdo, $user['id_user'], $pid); // olah isi variabel $unreplied
                $totalUnreplied += $unreplied; // olah isi variabel $totalUnreplied +
                $threads[] = [ // olah isi variabel $threads[]
                    'id_user' => $pid, // jalankan perintah PHP ini
                    'nama' => $t['nama'], // jalankan perintah PHP ini
                    'email' => $t['email'], // jalankan perintah PHP ini
                    'no_hp' => (string)($t['no_hp'] ?? ''), // jalankan perintah PHP ini
                    'pesan_terakhir' => (string)($t['pesan_terakhir'] ?? 'Belum ada percakapan'), // jalankan perintah PHP ini
                    'waktu_terakhir' => $t['waktu_terakhir'], // jalankan perintah PHP ini
                    'unreplied_count' => $unreplied, // jalankan perintah PHP ini
                ];
            }
            jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
                'ok' => true, // jalankan perintah PHP ini
                'unreplied_count' => $totalUnreplied, // jalankan perintah PHP ini
                'threads' => $threads, // jalankan perintah PHP ini
            ]);
        }

        if ($user['role'] === 'admin') { // cek kondisi sebelum lanjut
            $partnerId = (int)($_GET['partner_id'] ?? 0); // olah isi variabel $partnerId
            if ($partnerId <= 0) { // cek kondisi sebelum lanjut
                $firstPenyewa = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa" ORDER BY id_user ASC LIMIT 1')->fetch(); // ambil hasil datanya dari database
                $partnerId = $firstPenyewa ? (int)$firstPenyewa['id_user'] : 0; // olah isi variabel $partnerId
            }
        } else { // jalankan perintah PHP ini
            $partnerId = $adminId; // olah isi variabel $partnerId
        }

        if ($partnerId <= 0) { // cek kondisi sebelum lanjut
            jsonResponse(['ok' => true, 'messages' => [], 'partner' => null, 'unreplied_count' => 0]); // kirim jawaban sukses ke aplikasi dalam bentuk JSON
        }

        $pStmt = $pdo->prepare('SELECT id_user, nama, email, role FROM users WHERE id_user = ? LIMIT 1'); // siapkan perintah SQL ke database
        $pStmt->execute([$partnerId]); // jalankan perintah SQL tadi dengan datanya
        $partner = $pStmt->fetch(); // ambil hasil datanya dari database

        $mStmt = $pdo->prepare( // siapkan perintah SQL ke database
            'SELECT c.id_chat, c.id_pengirim, c.id_penerima, c.pesan, c.waktu,
                    u.nama AS nama_pengirim, u.role AS role_pengirim
             FROM pesan_chat c
             JOIN users u ON u.id_user = c.id_pengirim
             WHERE (c.id_pengirim = ? AND c.id_penerima = ?)
                OR (c.id_pengirim = ? AND c.id_penerima = ?)
             ORDER BY c.waktu ASC, c.id_chat ASC'
        );
        $mStmt->execute([$user['id_user'], $partnerId, $partnerId, $user['id_user']]); // jalankan perintah SQL tadi dengan datanya

        $messages = []; // olah isi variabel $messages
        foreach ($mStmt->fetchAll() as $m) { // ambil hasil datanya dari database
            $messages[] = [ // olah isi variabel $messages[]
                'id_chat' => (int)$m['id_chat'], // jalankan perintah PHP ini
                'id_pengirim' => (int)$m['id_pengirim'], // jalankan perintah PHP ini
                'id_penerima' => (int)$m['id_penerima'], // jalankan perintah PHP ini
                'nama_pengirim' => $m['nama_pengirim'], // jalankan perintah PHP ini
                'role_pengirim' => $m['role_pengirim'], // jalankan perintah PHP ini
                'pesan' => $m['pesan'], // jalankan perintah PHP ini
                'waktu' => $m['waktu'], // jalankan perintah PHP ini
            ];
        }

        if ($user['role'] === 'admin') { // cek kondisi sebelum lanjut
            $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN); // ambil hasil datanya dari database
            $unrepliedTotal = 0; // olah isi variabel $unrepliedTotal
            foreach ($penyewaIds as $pid) { // ulang untuk setiap baris data
                $unrepliedTotal += countUnrepliedInPair($pdo, $user['id_user'], (int)$pid); // olah isi variabel $unrepliedTotal +
            }
        } else { // jalankan perintah PHP ini
            $unrepliedTotal = countUnrepliedInPair($pdo, $user['id_user'], $adminId); // olah isi variabel $unrepliedTotal
        }

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'unreplied_count' => $unrepliedTotal, // jalankan perintah PHP ini
            'partner' => $partner ? [ // jalankan perintah PHP ini
                'id_user' => (int)$partner['id_user'], // jalankan perintah PHP ini
                'nama' => $partner['nama'], // jalankan perintah PHP ini
                'email' => $partner['email'], // jalankan perintah PHP ini
                'role' => $partner['role'], // jalankan perintah PHP ini
            ] : null, // jalankan perintah PHP ini
            'messages' => $messages, // jalankan perintah PHP ini
        ]);
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST') { // cek kondisi sebelum lanjut
        $in = readJsonInput(); // ambil data JSON yang dikirim dari aplikasi
        $pesan = trim((string)($in['pesan'] ?? '')); // olah isi variabel $pesan
        if ($pesan === '') { // cek kondisi sebelum lanjut
            jsonError('Isi pesan tidak boleh kosong.'); // kirim pesan error ke aplikasi dalam bentuk JSON
        }

        if ($user['role'] === 'admin') { // cek kondisi sebelum lanjut
            $idPenerima = (int)($in['id_penerima'] ?? 0); // olah isi variabel $idPenerima
            if ($idPenerima <= 0) { // cek kondisi sebelum lanjut
                jsonError('Pilih penyewa penerima pesan terlebih dahulu.'); // kirim pesan error ke aplikasi dalam bentuk JSON
            }
        } else { // jalankan perintah PHP ini
            $idPenerima = $adminId; // olah isi variabel $idPenerima
        }

        $ins = $pdo->prepare( // siapkan perintah SQL ke database
            'INSERT INTO pesan_chat (id_pengirim, id_penerima, pesan, waktu) VALUES (?, ?, ?, NOW())' // jalankan perintah PHP ini
        );
        $ins->execute([$user['id_user'], $idPenerima, $pesan]); // jalankan perintah SQL tadi dengan datanya

        jsonResponse([ // kirim jawaban sukses ke aplikasi dalam bentuk JSON
            'ok' => true, // jalankan perintah PHP ini
            'id_chat' => (int)$pdo->lastInsertId(), // jalankan perintah PHP ini
            'waktu' => date('Y-m-d H:i:s'), // jalankan perintah PHP ini
        ], 201); // jalankan perintah PHP ini
    }

    jsonError('Metode tidak didukung.', 405); // kirim pesan error ke aplikasi dalam bentuk JSON
} catch (Throwable $e) { // kalau ada error, kirim pesan gagalnya
    jsonError('Kesalahan server chat: ' . $e->getMessage(), 500); // kirim pesan error ke aplikasi dalam bentuk JSON
}
