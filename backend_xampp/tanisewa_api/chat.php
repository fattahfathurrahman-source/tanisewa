<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

/**
 * Counts how many trailing incoming messages in a 1-on-1 thread have NOT been replied to
 * by $viewerId yet. Once $viewerId sends a reply (so the latest message is from $viewerId),
 * the unreplied count becomes 0!
 */
function countUnrepliedInPair(PDO $pdo, int $viewerId, int $partnerId): int {
    if ($viewerId <= 0 || $partnerId <= 0) {
        return 0;
    }
    // Find id_chat of the latest message sent BY $viewerId TO $partnerId
    $lastReplyStmt = $pdo->prepare(
        'SELECT COALESCE(MAX(id_chat), 0) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ?'
    );
    $lastReplyStmt->execute([$viewerId, $partnerId]);
    $lastMyChatId = (int)$lastReplyStmt->fetchColumn();

    // Count incoming messages from $partnerId to $viewerId AFTER $lastMyChatId
    $incomingStmt = $pdo->prepare(
        'SELECT COUNT(*) FROM pesan_chat WHERE id_pengirim = ? AND id_penerima = ? AND id_chat > ?'
    );
    $incomingStmt->execute([$partnerId, $viewerId, $lastMyChatId]);
    return (int)$incomingStmt->fetchColumn();
}

try {
    $pdo = getPdo();
    $user = requireAuth($pdo);

    $adminRow = $pdo->query('SELECT id_user, nama, email FROM users WHERE role = "admin" ORDER BY id_user ASC LIMIT 1')->fetch();
    $adminId = $adminRow ? (int)$adminRow['id_user'] : 1;

    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $action = $_GET['action'] ?? 'messages';

        // Fast lightweight badge endpoint: returns unreplied message count for topbar icon
        if ($action === 'unread_count') {
            if ($user['role'] === 'admin') {
                $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN);
                $totalUnreplied = 0;
                $byPartner = [];
                foreach ($penyewaIds as $pid) {
                    $c = countUnrepliedInPair($pdo, $user['id_user'], (int)$pid);
                    if ($c > 0) {
                        $totalUnreplied += $c;
                        $byPartner[(int)$pid] = $c;
                    }
                }
                jsonResponse([
                    'ok' => true,
                    'unreplied_count' => $totalUnreplied,
                    'by_partner' => $byPartner,
                ]);
            } else {
                $count = countUnrepliedInPair($pdo, $user['id_user'], $adminId);
                jsonResponse([
                    'ok' => true,
                    'unreplied_count' => $count,
                ]);
            }
        }

        // Admin thread list: all registered penyewa with latest message + unreplied_count per tenant!
        if ($action === 'threads' && $user['role'] === 'admin') {
            $stmt = $pdo->prepare(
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
            $stmt->execute([$user['id_user'], $user['id_user'], $user['id_user'], $user['id_user']]);
            $threads = [];
            $totalUnreplied = 0;
            foreach ($stmt->fetchAll() as $t) {
                $pid = (int)$t['id_user'];
                $unreplied = countUnrepliedInPair($pdo, $user['id_user'], $pid);
                $totalUnreplied += $unreplied;
                $threads[] = [
                    'id_user' => $pid,
                    'nama' => $t['nama'],
                    'email' => $t['email'],
                    'no_hp' => (string)($t['no_hp'] ?? ''),
                    'pesan_terakhir' => (string)($t['pesan_terakhir'] ?? 'Belum ada percakapan'),
                    'waktu_terakhir' => $t['waktu_terakhir'],
                    'unreplied_count' => $unreplied,
                ];
            }
            jsonResponse([
                'ok' => true,
                'unreplied_count' => $totalUnreplied,
                'threads' => $threads,
            ]);
        }

        if ($user['role'] === 'admin') {
            $partnerId = (int)($_GET['partner_id'] ?? 0);
            if ($partnerId <= 0) {
                $firstPenyewa = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa" ORDER BY id_user ASC LIMIT 1')->fetch();
                $partnerId = $firstPenyewa ? (int)$firstPenyewa['id_user'] : 0;
            }
        } else {
            $partnerId = $adminId;
        }

        if ($partnerId <= 0) {
            jsonResponse(['ok' => true, 'messages' => [], 'partner' => null, 'unreplied_count' => 0]);
        }

        $pStmt = $pdo->prepare('SELECT id_user, nama, email, role FROM users WHERE id_user = ? LIMIT 1');
        $pStmt->execute([$partnerId]);
        $partner = $pStmt->fetch();

        $mStmt = $pdo->prepare(
            'SELECT c.id_chat, c.id_pengirim, c.id_penerima, c.pesan, c.waktu,
                    u.nama AS nama_pengirim, u.role AS role_pengirim
             FROM pesan_chat c
             JOIN users u ON u.id_user = c.id_pengirim
             WHERE (c.id_pengirim = ? AND c.id_penerima = ?)
                OR (c.id_pengirim = ? AND c.id_penerima = ?)
             ORDER BY c.waktu ASC, c.id_chat ASC'
        );
        $mStmt->execute([$user['id_user'], $partnerId, $partnerId, $user['id_user']]);

        $messages = [];
        foreach ($mStmt->fetchAll() as $m) {
            $messages[] = [
                'id_chat' => (int)$m['id_chat'],
                'id_pengirim' => (int)$m['id_pengirim'],
                'id_penerima' => (int)$m['id_penerima'],
                'nama_pengirim' => $m['nama_pengirim'],
                'role_pengirim' => $m['role_pengirim'],
                'pesan' => $m['pesan'],
                'waktu' => $m['waktu'],
            ];
        }

        if ($user['role'] === 'admin') {
            $penyewaIds = $pdo->query('SELECT id_user FROM users WHERE role = "penyewa"')->fetchAll(PDO::FETCH_COLUMN);
            $unrepliedTotal = 0;
            foreach ($penyewaIds as $pid) {
                $unrepliedTotal += countUnrepliedInPair($pdo, $user['id_user'], (int)$pid);
            }
        } else {
            $unrepliedTotal = countUnrepliedInPair($pdo, $user['id_user'], $adminId);
        }

        jsonResponse([
            'ok' => true,
            'unreplied_count' => $unrepliedTotal,
            'partner' => $partner ? [
                'id_user' => (int)$partner['id_user'],
                'nama' => $partner['nama'],
                'email' => $partner['email'],
                'role' => $partner['role'],
            ] : null,
            'messages' => $messages,
        ]);
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $in = readJsonInput();
        $pesan = trim((string)($in['pesan'] ?? ''));
        if ($pesan === '') {
            jsonError('Isi pesan tidak boleh kosong.');
        }

        if ($user['role'] === 'admin') {
            $idPenerima = (int)($in['id_penerima'] ?? 0);
            if ($idPenerima <= 0) {
                jsonError('Pilih penyewa penerima pesan terlebih dahulu.');
            }
        } else {
            $idPenerima = $adminId;
        }

        $ins = $pdo->prepare(
            'INSERT INTO pesan_chat (id_pengirim, id_penerima, pesan, waktu) VALUES (?, ?, ?, NOW())'
        );
        $ins->execute([$user['id_user'], $idPenerima, $pesan]);

        jsonResponse([
            'ok' => true,
            'id_chat' => (int)$pdo->lastInsertId(),
            'waktu' => date('Y-m-d H:i:s'),
        ], 201);
    }

    jsonError('Metode tidak didukung.', 405);
} catch (Throwable $e) {
    jsonError('Kesalahan server chat: ' . $e->getMessage(), 500);
}
