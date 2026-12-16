import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tanisewa/main.dart';
import 'package:tanisewa/models/tanisewa_models.dart';
import 'package:tanisewa/services/local_storage_stub.dart';
import 'package:tanisewa/services/tanisewa_api.dart';
import 'package:tanisewa/state/tanisewa_state.dart';

void main() {
  testWidgets(
    'Unreplied chat badge, real photos, real-time Riwayat, and Admin Detail Transaksi work end-to-end',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      var txStatus = 'belum_bayar';
      String? buktiBayarPath;
      String? buktiDendaPath;
      var dendaNominal = 0;
      final kondisiLogs = <Map<String, dynamic>>[];
      var adminUnrepliedCount = 1; // 1 incoming chat from Penyewa waiting for Admin reply

      final mockHttp = MockClient((http.Request req) async {
        final path = req.url.path;
        final action = req.url.queryParameters['action'] ?? '';
        final body = req.body.isNotEmpty
            ? jsonDecode(req.body) as Map<String, dynamic>
            : <String, dynamic>{};

        if (path.endsWith('auth.php') && action == 'login') {
          final email = body['email'] as String;
          final isAdmin = email.contains('admin');
          return http.Response(
            jsonEncode({
              'ok': true,
              'token': isAdmin ? 'tok-admin' : 'tok-penyewa',
              'user': {
                'id_user': isAdmin ? 1 : 2,
                'nama': isAdmin ? 'Fatur Ceper' : 'Faiz Jati',
                'email': email,
                'role': isAdmin ? 'admin' : 'penyewa',
                'no_hp': '0812-3456-7890',
                'alamat': 'Dusun Krajan RT 02/04, Kec. Tumpang',
              },
            }),
            200,
          );
        }

        if (path.endsWith('auth.php') && action == 'logout') {
          return http.Response(jsonEncode({'ok': true}), 200);
        }

        if (path.endsWith('chat.php')) {
          if (req.method == 'POST') {
            // Admin / user replied -> unreplied badge clears to 0!
            adminUnrepliedCount = 0;
            return http.Response(
              jsonEncode({'ok': true, 'id_chat': 2, 'waktu': '2026-12-09 10:00:00'}),
              201,
            );
          }
          if (action == 'unread_count') {
            return http.Response(
              jsonEncode({'ok': true, 'unreplied_count': adminUnrepliedCount}),
              200,
            );
          }
          if (action == 'threads') {
            return http.Response(
              jsonEncode({
                'ok': true,
                'unreplied_count': adminUnrepliedCount,
                'threads': [
                  {
                    'id_user': 2,
                    'nama': 'Faiz Jati',
                    'email': 'faiz.jati@gmail.com',
                    'no_hp': '0812-3456-7890',
                    'pesan_terakhir': 'Halo Admin, apakah unit siap?',
                    'waktu_terakhir': '2026-12-09 09:50:00',
                    'unreplied_count': adminUnrepliedCount,
                  },
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'ok': true,
              'unreplied_count': adminUnrepliedCount,
              'partner': {
                'id_user': 2,
                'nama': 'Faiz Jati',
                'email': 'faiz.jati@gmail.com',
                'role': 'penyewa',
              },
              'messages': [
                {
                  'id_chat': 1,
                  'id_pengirim': 2,
                  'id_penerima': 1,
                  'nama_pengirim': 'Faiz Jati',
                  'role_pengirim': 'penyewa',
                  'pesan': 'Halo Admin, apakah unit siap?',
                  'waktu': '2026-12-09 09:50:00',
                },
              ],
            }),
            200,
          );
        }

        if (path.endsWith('katalog.php')) {
          return http.Response(
            jsonEncode({
              'ok': true,
              'kategori': [
                {'id_kategori': 1, 'nama_kategori': 'Olah Tanah'},
                {'id_kategori': 3, 'nama_kategori': 'Panen'},
              ],
              'alat': [
                {
                  'id_alat': 1,
                  'id_kategori': 1,
                  'nama_kategori': 'Olah Tanah',
                  'nama_alat': 'Traktor Quick G1000',
                  'harga_sewa': 250000,
                  'stok': 4,
                  'gambar': 'uploads/master/img_01_traktor_tangan_quick_g1000.jpg',
                  'deskripsi': 'Mesin diesel 8.5 HP siap pakai',
                },
              ],
              'paket': [
                {
                  'id_paket': 1,
                  'id_kategori': 3,
                  'nama_kategori': 'Panen',
                  'nama_paket': 'Paket Panen',
                  'durasi_hari': 1,
                  'harga_paket': 320000,
                  'gambar': 'uploads/master/img_03_paket_panen.jpg',
                  'deskripsi': 'Perontok Padi + Sabit',
                },
              ],
            }),
            200,
          );
        }

        Map<String, dynamic> currentTxJson() => {
              'id_transaksi': 1,
              'id_user': 2,
              'nama_penyewa': 'Faiz Jati',
              'email_penyewa': 'faiz.jati@gmail.com',
              'tanggal_sewa': '2026-12-09',
              'durasi_hari': 2,
              'total_harga': 500000,
              'status': txStatus,
              'metode_bayar': 'BRI Virtual Account',
              'bukti_bayar': buktiBayarPath,
              'denda_nominal': dendaNominal,
              'bukti_denda': buktiDendaPath,
              'no_hp_penyewa': '0812-3456-7890',
              'alamat_pengiriman': 'Dusun Krajan RT 02/04, Kec. Tumpang',
              'waktu_bayar': '2026-12-09 09:00:00',
              'created_at': '2026-12-09 08:55:00',
              'details': [
                {
                  'id_detail': 1,
                  'id_alat': 1,
                  'id_paket': null,
                  'nama_item': 'Traktor Quick G1000',
                  'gambar_item':
                      'uploads/master/img_01_traktor_tangan_quick_g1000.jpg',
                  'harga_satuan': 250000,
                  'jumlah': 1,
                  'subtotal': 500000,
                },
              ],
              'riwayat_kondisi': kondisiLogs,
            };

        if (path.endsWith('transaksi.php')) {
          if (req.method == 'GET') {
            return http.Response(
              jsonEncode({
                'ok': true,
                'transaksi': [currentTxJson()],
              }),
              200,
            );
          }
          if (action == 'create') {
            txStatus = 'belum_bayar';
            return http.Response(
              jsonEncode({'ok': true, 'transaksi': currentTxJson()}),
              201,
            );
          }
          if (action == 'upload_bukti') {
            txStatus = 'menunggu_verifikasi';
            buktiBayarPath = 'assets/images/img_02_foto_kondisi_awal.jpg';
            return http.Response(
              jsonEncode({'ok': true, 'bukti_bayar': buktiBayarPath}),
              200,
            );
          }
          if (action == 'verifikasi_pembayaran') {
            txStatus = 'dipesan';
            return http.Response(jsonEncode({'ok': true}), 200);
          }
          if (action == 'update_kondisi') {
            if (txStatus == 'dipesan') {
              txStatus = 'disewa';
            } else {
              // Simulate overdue return requiring penalty payment first
              txStatus = 'menunggu_denda';
              dendaNominal = 250000;
            }
            kondisiLogs.add({
              'id_riwayat': kondisiLogs.length + 1,
              'id_transaksi': 1,
              'id_alat': 1,
              'status_kondisi': txStatus == 'disewa'
                  ? 'Serah Terima (Baik)'
                  : 'Pengembalian Terlambat 1 Hari (Baik)',
              'foto_kondisi': 'assets/images/img_02_foto_kondisi_awal.jpg',
              'catatan': 'Kondisi mesin prima',
              'waktu': '2026-12-09 09:30:00',
            });
            return http.Response(
              jsonEncode({'ok': true, 'next_status': txStatus}),
              200,
            );
          }
          if (action == 'upload_bukti_denda') {
            txStatus = 'verifikasi_denda';
            buktiDendaPath = 'assets/images/img_02_foto_kondisi_awal.jpg';
            return http.Response(
              jsonEncode({'ok': true, 'bukti_denda': buktiDendaPath}),
              200,
            );
          }
          if (action == 'verifikasi_denda') {
            txStatus = body['keputusan'] == 'tolak'
                ? 'menunggu_denda'
                : 'dikembalikan';
            return http.Response(jsonEncode({'ok': true}), 200);
          }
        }

        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final state = TaniSewaState(
        storage: InMemoryStorageAdapter(),
        enableRealtimePolling: false,
        apiClient: TaniSewaApiClient(
          baseUrl: 'http://localhost/tanisewa_api',
          httpClient: mockHttp,
        ),
      );

      await tester.pumpWidget(TaniSewaApp(state: state));
      await tester.pumpAndSettle();

      // 1. Login as Admin and verify unreplied chat badge '1' appears on Chat icon
      await tester.enterText(
        find.byType(TextField).at(0),
        'admin@tanisewa.id',
      );
      await tester.enterText(find.byType(TextField).at(1), 'admin123');
      await tester.tap(find.text('Masuk sebagai Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Ringkasan Admin'), findsOneWidget);
      expect(state.unrepliedChatCount, 1);
      expect(find.text('1'), findsWidgets);

      // 2. Reply to chat -> unreplied badge clears to 0
      await state.sendChatMessage('Siap Pak Faiz, unit tersedia.');
      await tester.pumpAndSettle();
      expect(state.unrepliedChatCount, 0);

      // 3. Simulate uploaded bukti bayar & inspect full Admin Detail Transaksi screen
      txStatus = 'menunggu_verifikasi';
      buktiBayarPath = 'assets/images/img_02_foto_kondisi_awal.jpg';
      await state.refreshTransaksi();
      await tester.pumpAndSettle();

      expect(find.text('Detail'), findsOneWidget);
      await tester.ensureVisible(find.text('Detail'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Detail'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Transaksi'), findsOneWidget);
      expect(find.text('Informasi Penyewa & Lahan'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pembayaran & Bukti Transfer'),
        200,
      );
      expect(find.text('Pembayaran & Bukti Transfer'), findsOneWidget);

      // Approve payment directly from Admin Detail Transaksi screen
      await tester.tap(find.text('Setujui Pembayaran'));
      await tester.pumpAndSettle();
      expect(state.findTransaction(1)?.status.dbValue, 'dipesan');

      // 4. Advance to disewa -> overdue return moves to menunggu_denda (not dikembalikan)
      await state.advanceTransactionWithPhoto(
        idTransaksi: 1,
        fotoBase64: 'data:image/jpeg;base64,AA==',
        conditionLabel: 'Baik',
        catatan: 'Serah terima',
      );
      expect(state.findTransaction(1)?.status, TxStatus.disewa);

      await state.advanceTransactionWithPhoto(
        idTransaksi: 1,
        fotoBase64: 'data:image/jpeg;base64,AA==',
        conditionLabel: 'Baik',
        catatan: 'Terlambat 1 hari',
      );
      await tester.pumpAndSettle();
      expect(state.findTransaction(1)?.status, TxStatus.menungguDenda);
      expect(state.findTransaction(1)?.dendaNominal, 250000);
      expect(find.textContaining('Biaya Denda Keterlambatan'), findsOneWidget);

      // 5. Penyewa uploads penalty proof -> status verifikasi_denda -> Admin approves -> dikembalikan
      await state.uploadBuktiDenda(
        idTransaksi: 1,
        metodeBayar: 'BRI Virtual Account',
        buktiBase64: 'data:image/jpeg;base64,AA==',
      );
      await tester.pumpAndSettle();
      expect(state.findTransaction(1)?.status, TxStatus.verifikasiDenda);
      expect(find.text('Setujui Denda & Selesaikan'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Setujui Denda & Selesaikan'));
      await tester.tap(find.text('Setujui Denda & Selesaikan'));
      await tester.pumpAndSettle();
      expect(state.findTransaction(1)?.status, TxStatus.dikembalikan);
    },
  );
}
