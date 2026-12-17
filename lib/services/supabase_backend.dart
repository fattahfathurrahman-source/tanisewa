import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/tanisewa_models.dart';
import 'tanisewa_api.dart';

/// Adapter that maps TaniSewa's API operations directly to Supabase PostgREST.
class SupabaseBackend {
  static const String defaultUrl = 'https://fpvvotrtjhwcumfrbhmq.supabase.co';
  static const String anonKey = 'sb_publishable_LKNlRw2H3Gx1kS7PWCB39A_XwcWZGtu';

  final String baseUrl;
  final http.Client httpClient;

  SupabaseBackend({required this.baseUrl, required this.httpClient});

  static bool isSupabaseUrl(String url) =>
      url.toLowerCase().contains('.supabase.co');

  Map<String, String> _headers({bool preferRepresentation = false}) => {
        'apikey': anonKey,
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (preferRepresentation) 'Prefer': 'return=representation',
      };

  int? _userIdFromToken(String? token) {
    if (token == null || !token.startsWith('sb-u-')) return null;
    return int.tryParse(token.substring(5));
  }

  Future<dynamic> _request(
    String method,
    String pathAndQuery, {
    Object? body,
    bool preferRepresentation = false,
  }) async {
    final uri = Uri.parse('$baseUrl/rest/v1/$pathAndQuery');
    late http.Response resp;
    final headers = _headers(preferRepresentation: preferRepresentation);
    try {
      switch (method) {
        case 'GET':
          resp = await httpClient
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          resp = await httpClient
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 25));
          break;
        case 'PATCH':
          resp = await httpClient
              .patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 25));
          break;
        case 'DELETE':
          resp = await httpClient
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw ApiException('Metode HTTP tidak didukung: $method');
      }
    } catch (e) {
      throw ApiException('Tidak dapat terhubung ke Supabase ($baseUrl): $e');
    }

    final raw = utf8.decode(resp.bodyBytes).trim();
    dynamic decoded;
    if (raw.isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = raw;
      }
    }

    if (resp.statusCode >= 400) {
      final msg = (decoded is Map && decoded['message'] != null)
          ? decoded['message'].toString()
          : 'Permintaan Supabase gagal (HTTP ${resp.statusCode}).';
      throw ApiException(msg, statusCode: resp.statusCode);
    }
    return decoded;
  }

  Future<List<Map<String, dynamic>>> _getList(String pathAndQuery) async {
    final res = await _request('GET', pathAndQuery);
    if (res is List) {
      return res.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  Future<Map<String, dynamic>> checkHealth() async {
    await _getList('kategori_alat?select=id_kategori&limit=1');
    return {
      'ok': true,
      'service': 'TaniSewa Cloud (Supabase PostgreSQL)',
      'database': 'supabase',
    };
  }

  Future<Map<String, dynamic>> _requireUser(String? authToken) async {
    final uid = _userIdFromToken(authToken);
    if (uid == null) {
      throw const ApiException('Sesi login tidak valid. Silakan masuk ulang.');
    }
    final rows = await _getList('users?id_user=eq.$uid&limit=1');
    if (rows.isEmpty) {
      throw const ApiException('Akun pengguna tidak ditemukan.');
    }
    return rows.first;
  }

  Future<({String token, AppUser user})> login({
    required String email,
    required String password,
    String? expectedRole,
  }) async {
    final encEmail = Uri.encodeQueryComponent(email.trim().toLowerCase());
    final rows = await _getList('users?email=ilike.$encEmail&limit=1');
    if (rows.isEmpty) {
      throw const ApiException('Email belum terdaftar.');
    }
    final u = rows.first;
    if ((u['password'] as String?) != password) {
      throw const ApiException('Password salah.');
    }
    if (expectedRole != null &&
        expectedRole.isNotEmpty &&
        u['role'] != expectedRole) {
      throw ApiException(
        'Akun ini terdaftar sebagai ${u['role']}, bukan $expectedRole.',
      );
    }
    final token = 'sb-u-${u['id_user']}';
    return (token: token, user: AppUser.fromJson(u));
  }

  Future<({String token, AppUser user})> register({
    required String nama,
    required String email,
    required String password,
    required String noHp,
    String? alamat,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final existing = await _getList(
      'users?email=ilike.${Uri.encodeQueryComponent(cleanEmail)}&select=id_user&limit=1',
    );
    if (existing.isNotEmpty) {
      throw const ApiException('Email sudah terdaftar. Silakan masuk.');
    }
    final inserted = await _request(
      'POST',
      'users',
      body: {
        'nama': nama.trim(),
        'email': cleanEmail,
        'password': password,
        'role': 'penyewa',
        'no_hp': noHp.trim(),
        'alamat': (alamat ?? '').trim(),
      },
      preferRepresentation: true,
    ) as List<dynamic>;
    final u = inserted.first as Map<String, dynamic>;
    final token = 'sb-u-${u['id_user']}';
    return (token: token, user: AppUser.fromJson(u));
  }

  Future<AppUser> fetchMe(String? authToken) async {
    final u = await _requireUser(authToken);
    return AppUser.fromJson(u);
  }

  Future<AppUser> updateProfile({
    required String? authToken,
    required String nama,
    required String noHp,
    required String alamat,
  }) async {
    final u = await _requireUser(authToken);
    final updated = await _request(
      'PATCH',
      'users?id_user=eq.${u['id_user']}',
      body: {
        'nama': nama.trim(),
        'no_hp': noHp.trim(),
        'alamat': alamat.trim(),
      },
      preferRepresentation: true,
    ) as List<dynamic>;
    return AppUser.fromJson(updated.first as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String? authToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    final u = await _requireUser(authToken);
    if ((u['password'] as String?) != currentPassword) {
      throw const ApiException('Password saat ini tidak sesuai.');
    }
    await _request(
      'PATCH',
      'users?id_user=eq.${u['id_user']}',
      body: {'password': newPassword},
    );
  }

  Future<
      ({
        List<KategoriAlat> kategori,
        List<CatalogItem> alat,
        List<CatalogItem> paket,
      })> fetchKatalog() async {
    final katRows = await _getList('kategori_alat?order=id_kategori.asc');
    final alatRows = await _getList('alat?order=id_alat.asc');
    final paketRows = await _getList('paket_sewa?order=id_paket.asc');

    final katNames = <int, String>{};
    final kategori = <KategoriAlat>[];
    for (final k in katRows) {
      final item = KategoriAlat.fromJson(k);
      katNames[item.idKategori] = item.namaKategori;
      kategori.add(item);
    }

    final alat = alatRows.map((a) {
      final m = Map<String, dynamic>.from(a);
      m['nama_kategori'] = katNames[(a['id_kategori'] as num?)?.toInt()] ?? '';
      return CatalogItem.fromAlatJson(m);
    }).toList();

    final paket = paketRows.map((p) {
      final m = Map<String, dynamic>.from(p);
      m['nama_kategori'] = katNames[(p['id_kategori'] as num?)?.toInt()] ?? '';
      return CatalogItem.fromPaketJson(m);
    }).toList();

    return (kategori: kategori, alat: alat, paket: paket);
  }

  Future<void> saveAlat({
    int? idAlat,
    required int idKategori,
    required String namaAlat,
    required int hargaSewa,
    required int stok,
    required String deskripsi,
    String? gambar,
  }) async {
    final payload = <String, dynamic>{
      'id_kategori': idKategori,
      'nama_alat': namaAlat,
      'harga_sewa': hargaSewa,
      'stok': stok,
      'deskripsi': deskripsi,
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar,
    };
    if (idAlat != null && idAlat > 0) {
      await _request('PATCH', 'alat?id_alat=eq.$idAlat', body: payload);
    } else {
      await _request('POST', 'alat', body: payload);
    }
  }

  Future<void> deleteAlat(int idAlat) async {
    await _request('DELETE', 'alat?id_alat=eq.$idAlat');
  }

  Future<void> savePaket({
    int? idPaket,
    int? idKategori,
    required String namaPaket,
    required int durasiHari,
    required int hargaPaket,
    required String deskripsi,
    String? gambar,
  }) async {
    final payload = <String, dynamic>{
      'id_kategori': idKategori,
      'nama_paket': namaPaket,
      'durasi_hari': durasiHari,
      'harga_paket': hargaPaket,
      'deskripsi': deskripsi,
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar,
    };
    if (idPaket != null && idPaket > 0) {
      await _request('PATCH', 'paket_sewa?id_paket=eq.$idPaket', body: payload);
    } else {
      await _request('POST', 'paket_sewa', body: payload);
    }
  }

  Future<void> deletePaket(int idPaket) async {
    await _request('DELETE', 'paket_sewa?id_paket=eq.$idPaket');
  }

  Future<List<RentalTransaction>> _hydrateTransactions(
    List<Map<String, dynamic>> txRows,
  ) async {
    if (txRows.isEmpty) return const [];
    final users = await _getList('users?select=id_user,nama,email,no_hp,alamat');
    final alatRows =
        await _getList('alat?select=id_alat,nama_alat,harga_sewa,gambar');
    final paketRows =
        await _getList('paket_sewa?select=id_paket,nama_paket,harga_paket,gambar');
    final detRows = await _getList('detail_transaksi?order=id_detail.asc');
    final kondRows = await _getList('riwayat_kondisi?order=id_riwayat.asc');

    final userById = {
      for (final u in users) (u['id_user'] as num).toInt(): u,
    };
    final alatById = {
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a,
    };
    final paketById = {
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p,
    };

    final detailsByTx = <int, List<Map<String, dynamic>>>{};
    for (final d in detRows) {
      final txId = (d['id_transaksi'] as num).toInt();
      final idAlat = (d['id_alat'] as num?)?.toInt();
      final idPaket = (d['id_paket'] as num?)?.toInt();
      final a = idAlat != null ? alatById[idAlat] : null;
      final p = idPaket != null ? paketById[idPaket] : null;
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1;
      final sub = (d['subtotal'] as num?)?.toDouble() ?? 0;
      final unit = a != null
          ? (a['harga_sewa'] as num?)?.toDouble() ?? 0
          : (p != null
              ? (p['harga_paket'] as num?)?.toDouble() ?? 0
              : (sub / max(1, qty)));
      detailsByTx.putIfAbsent(txId, () => []).add({
        'id_detail': d['id_detail'],
        'id_alat': idAlat,
        'id_paket': idPaket,
        'nama_item': a?['nama_alat'] ?? p?['nama_paket'] ?? 'Item Sewa',
        'gambar_item': a?['gambar'] ?? p?['gambar'] ?? '',
        'harga_satuan': unit,
        'jumlah': qty,
        'subtotal': sub,
      });
    }

    final kondByTx = <int, List<Map<String, dynamic>>>{};
    for (final k in kondRows) {
      final txId = (k['id_transaksi'] as num).toInt();
      kondByTx.putIfAbsent(txId, () => []).add(k);
    }

    return txRows.map((r) {
      final txId = (r['id_transaksi'] as num).toInt();
      final u = userById[(r['id_user'] as num).toInt()];
      return RentalTransaction.fromJson({
        'id_transaksi': txId,
        'id_user': r['id_user'],
        'nama_penyewa': u?['nama'] ?? 'Penyewa',
        'email_penyewa': u?['email'] ?? '',
        'tanggal_sewa': r['tanggal_sewa'],
        'durasi_hari': r['durasi_hari'],
        'total_harga': r['total_harga'],
        'status': r['status'],
        'metode_bayar': r['metode_bayar'] ?? '',
        'bukti_bayar': r['bukti_bayar'],
        'denda_nominal': r['denda_nominal'] ?? 0,
        'bukti_denda': r['bukti_denda'],
        'no_hp_penyewa': r['no_hp_penyewa'] ?? u?['no_hp'] ?? '-',
        'alamat_pengiriman': r['alamat_pengiriman'] ?? u?['alamat'] ?? '-',
        'waktu_bayar': r['waktu_bayar'],
        'created_at': r['created_at'],
        'details': detailsByTx[txId] ?? [],
        'riwayat_kondisi': kondByTx[txId] ?? [],
      });
    }).toList();
  }

  Future<List<RentalTransaction>> fetchTransaksi(String? authToken) async {
    final user = await _requireUser(authToken);
    final query = user['role'] == 'admin'
        ? 'transaksi_sewa?order=id_transaksi.desc'
        : 'transaksi_sewa?id_user=eq.${user['id_user']}&order=id_transaksi.desc';
    final rows = await _getList(query);
    return _hydrateTransactions(rows);
  }

  Future<RentalTransaction> createTransaksi({
    required String? authToken,
    required String tanggalSewaIso,
    required int durasiHari,
    required String noHpPenyewa,
    required String alamatPengiriman,
    required List<Map<String, dynamic>> items,
  }) async {
    final user = await _requireUser(authToken);
    final alatRows = await _getList('alat');
    final paketRows = await _getList('paket_sewa');
    final alatById = {
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a,
    };
    final paketById = {
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p,
    };

    double dailySum = 0;
    final preparedDetails = <Map<String, dynamic>>[];

    for (final item in items) {
      final qty = max(1, (item['jumlah'] as num?)?.toInt() ?? 1);
      final idAlat = (item['id_alat'] as num?)?.toInt();
      final idPaket = (item['id_paket'] as num?)?.toInt();
      if (idAlat != null) {
        final a = alatById[idAlat];
        if (a == null) throw const ApiException('Alat tidak ditemukan.');
        final stok = (a['stok'] as num).toInt();
        if (stok < qty) {
          throw ApiException('Stok ${a['nama_alat']} tidak mencukupi.');
        }
        final harga = (a['harga_sewa'] as num).toDouble();
        dailySum += harga * qty;
        preparedDetails.add({
          'id_alat': idAlat,
          'id_paket': null,
          'jumlah': qty,
          'subtotal': harga * qty * durasiHari,
        });
        await _request(
          'PATCH',
          'alat?id_alat=eq.$idAlat',
          body: {'stok': stok - qty},
        );
      } else if (idPaket != null) {
        final p = paketById[idPaket];
        if (p == null) throw const ApiException('Paket sewa tidak ditemukan.');
        final harga = (p['harga_paket'] as num).toDouble();
        dailySum += harga * qty;
        preparedDetails.add({
          'id_alat': null,
          'id_paket': idPaket,
          'jumlah': qty,
          'subtotal': harga * qty * durasiHari,
        });
      }
    }

    final totalHarga = dailySum * max(1, durasiHari);
    final insertedTx = await _request(
      'POST',
      'transaksi_sewa',
      body: {
        'id_user': user['id_user'],
        'tanggal_sewa': tanggalSewaIso,
        'durasi_hari': max(1, durasiHari),
        'total_harga': totalHarga,
        'status': 'belum_bayar',
        'no_hp_penyewa': noHpPenyewa,
        'alamat_pengiriman': alamatPengiriman,
      },
      preferRepresentation: true,
    ) as List<dynamic>;

    final txRow = insertedTx.first as Map<String, dynamic>;
    final idTransaksi = (txRow['id_transaksi'] as num).toInt();

    for (final det in preparedDetails) {
      await _request('POST', 'detail_transaksi', body: {
        'id_transaksi': idTransaksi,
        ...det,
      });
    }

    final hydrated = await _hydrateTransactions([txRow]);
    return hydrated.first;
  }

  Future<void> uploadBuktiPembayaran({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    await _request(
      'PATCH',
      'transaksi_sewa?id_transaksi=eq.$idTransaksi',
      body: {
        'metode_bayar': metodeBayar,
        'bukti_bayar': buktiBase64,
        'waktu_bayar': DateTime.now().toIso8601String(),
        'status': 'menunggu_verifikasi',
      },
    );
  }

  Future<void> _restoreStock(int idTransaksi) async {
    final dets = await _getList(
      'detail_transaksi?id_transaksi=eq.$idTransaksi&id_alat=not.is.null',
    );
    for (final d in dets) {
      final idAlat = (d['id_alat'] as num?)?.toInt();
      final qty = (d['jumlah'] as num?)?.toInt() ?? 0;
      if (idAlat != null && qty > 0) {
        final rows = await _getList('alat?id_alat=eq.$idAlat&limit=1');
        if (rows.isNotEmpty) {
          final currentStok = (rows.first['stok'] as num).toInt();
          await _request(
            'PATCH',
            'alat?id_alat=eq.$idAlat',
            body: {'stok': currentStok + qty},
          );
        }
      }
    }
  }

  Future<void> verifikasiPembayaran({
    required int idTransaksi,
    required String keputusan,
  }) async {
    if (keputusan == 'tolak') {
      await _request(
        'PATCH',
        'transaksi_sewa?id_transaksi=eq.$idTransaksi',
        body: {'status': 'ditolak'},
      );
      await _restoreStock(idTransaksi);
    } else {
      await _request(
        'PATCH',
        'transaksi_sewa?id_transaksi=eq.$idTransaksi',
        body: {'status': 'dipesan'},
      );
    }
  }

  Future<void> updateKondisiAlat({
    required int idTransaksi,
    required String statusKondisi,
    required String catatan,
    required String fotoBase64,
  }) async {
    final rows =
        await _getList('transaksi_sewa?id_transaksi=eq.$idTransaksi&limit=1');
    if (rows.isEmpty) throw const ApiException('Transaksi tidak ditemukan.');
    final tx = rows.first;
    final currentStatus = (tx['status'] as String?) ?? '';

    String nextStatus;
    String stageLabel;
    double dendaNominal = 0;

    if (currentStatus == 'dipesan') {
      nextStatus = 'disewa';
      stageLabel = 'Serah Terima ($statusKondisi)';
    } else if (currentStatus == 'disewa') {
      final start = DateTime.tryParse((tx['tanggal_sewa'] as String?) ?? '') ??
          DateTime.now();
      final durasi = max(1, (tx['durasi_hari'] as num?)?.toInt() ?? 1);
      final due = start.add(Duration(days: durasi));
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dueDay = DateTime(due.year, due.month, due.day);
      final lateDays = today.difference(dueDay).inDays;
      if (lateDays > 0) {
        final totalHarga = (tx['total_harga'] as num).toDouble();
        dendaNominal = ((totalHarga / durasi) * lateDays).roundToDouble();
        nextStatus = 'menunggu_denda';
        stageLabel = 'Pengembalian Terlambat $lateDays Hari ($statusKondisi)';
      } else {
        nextStatus = 'dikembalikan';
        stageLabel = 'Pengembalian ($statusKondisi)';
      }
    } else {
      throw ApiException(
        'Status saat ini ($currentStatus) tidak dapat dimajukan melalui kamera kondisi.',
      );
    }

    final dets =
        await _getList('detail_transaksi?id_transaksi=eq.$idTransaksi&limit=1');
    final firstAlatId =
        dets.isNotEmpty ? (dets.first['id_alat'] as num?)?.toInt() : null;

    await _request('POST', 'riwayat_kondisi', body: {
      'id_transaksi': idTransaksi,
      'id_alat': firstAlatId,
      'status_kondisi': stageLabel,
      'foto_kondisi': fotoBase64,
      'catatan': catatan,
    });

    await _request(
      'PATCH',
      'transaksi_sewa?id_transaksi=eq.$idTransaksi',
      body: {
        'status': nextStatus,
        if (nextStatus == 'menunggu_denda') 'denda_nominal': dendaNominal,
      },
    );

    if (nextStatus == 'dikembalikan') {
      await _restoreStock(idTransaksi);
    }
  }

  Future<void> uploadBuktiDenda({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    await _request(
      'PATCH',
      'transaksi_sewa?id_transaksi=eq.$idTransaksi',
      body: {
        'metode_bayar': metodeBayar,
        'bukti_denda': buktiBase64,
        'waktu_bayar': DateTime.now().toIso8601String(),
        'status': 'verifikasi_denda',
      },
    );
  }

  Future<void> verifikasiDenda({
    required int idTransaksi,
    required String keputusan,
  }) async {
    if (keputusan == 'tolak') {
      await _request(
        'PATCH',
        'transaksi_sewa?id_transaksi=eq.$idTransaksi',
        body: {'status': 'menunggu_denda'},
      );
    } else {
      await _request(
        'PATCH',
        'transaksi_sewa?id_transaksi=eq.$idTransaksi',
        body: {'status': 'dikembalikan'},
      );
      await _restoreStock(idTransaksi);
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async {
    await _request(
      'PATCH',
      'transaksi_sewa?id_transaksi=eq.$idTransaksi',
      body: {'status': 'dibatalkan'},
    );
    await _restoreStock(idTransaksi);
  }

  Future<LaporanPendapatan> fetchLaporan() async {
    final txs = await _getList('transaksi_sewa?order=tanggal_sewa.desc');
    final dets = await _getList('detail_transaksi');
    final alatRows = await _getList('alat?select=id_alat,nama_alat');
    final paketRows = await _getList('paket_sewa?select=id_paket,nama_paket');

    final alatNames = {
      for (final a in alatRows)
        (a['id_alat'] as num).toInt(): a['nama_alat'] as String,
    };
    final paketNames = {
      for (final p in paketRows)
        (p['id_paket'] as num).toInt(): p['nama_paket'] as String,
    };

    const paidStatuses = {
      'dipesan',
      'disewa',
      'menunggu_denda',
      'verifikasi_denda',
      'dikembalikan',
    };

    final now = DateTime.now();
    final currentYm =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';

    int totalPendapatan = 0;
    int pendapatanBulanIni = 0;
    int totalTransaksiLunas = 0;
    int totalTerlambat = 0;
    final paidTxIds = <int>{};

    for (final t in txs) {
      final st = (t['status'] as String?) ?? '';
      final txId = (t['id_transaksi'] as num).toInt();
      final total = (t['total_harga'] as num).round();
      final denda = (t['denda_nominal'] as num?)?.round() ?? 0;
      final tgl = (t['tanggal_sewa'] as String?) ?? '';

      if (paidStatuses.contains(st)) {
        paidTxIds.add(txId);
        totalTransaksiLunas++;
        totalPendapatan += total + denda;
        if (tgl.startsWith(currentYm)) {
          pendapatanBulanIni += total + denda;
        }
      }
      if (st == 'menunggu_denda' || st == 'verifikasi_denda' || denda > 0) {
        totalTerlambat++;
      } else if (st == 'disewa') {
        final start = DateTime.tryParse(tgl);
        final durasi = max(1, (t['durasi_hari'] as num?)?.toInt() ?? 1);
        if (start != null &&
            now.difference(start.add(Duration(days: durasi))).inDays > 0) {
          totalTerlambat++;
        }
      }
    }

    final itemStats = <String, ({int unit, Set<int> orders, int omzet})>{};
    for (final d in dets) {
      final txId = (d['id_transaksi'] as num).toInt();
      if (!paidTxIds.contains(txId)) continue;
      final idAlat = (d['id_alat'] as num?)?.toInt();
      final idPaket = (d['id_paket'] as num?)?.toInt();
      final name = idAlat != null
          ? (alatNames[idAlat] ?? 'Alat')
          : (paketNames[idPaket] ?? 'Paket');
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1;
      final sub = (d['subtotal'] as num?)?.round() ?? 0;
      final prev = itemStats[name] ?? (unit: 0, orders: <int>{}, omzet: 0);
      prev.orders.add(txId);
      itemStats[name] = (
        unit: prev.unit + qty,
        orders: prev.orders,
        omzet: prev.omzet + sub,
      );
    }

    final topItems = itemStats.entries
        .map((e) => TopRentedItem(
              namaItem: e.key,
              totalUnit: e.value.unit,
              totalOrder: e.value.orders.length,
              totalOmzet: e.value.omzet,
            ))
        .toList()
      ..sort((a, b) => b.totalOmzet.compareTo(a.totalOmzet));

    return LaporanPendapatan(
      totalPendapatan: totalPendapatan,
      pendapatanBulanIni: pendapatanBulanIni,
      totalTransaksiLunas: totalTransaksiLunas,
      totalTerlambat: totalTerlambat,
      topItems: topItems,
    );
  }

  Future<int> fetchUnrepliedChatCount(String? authToken) async {
    final res = await fetchChatThreads(authToken);
    return res.unrepliedTotal;
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})>
      fetchChatThreads(String? authToken) async {
    final user = await _requireUser(authToken);
    final myId = (user['id_user'] as num).toInt();
    final isAdmin = user['role'] == 'admin';
    final users = await _getList('users?select=id_user,nama,email,role,no_hp');
    final msgs = await _getList('pesan_chat?order=id_chat.asc');

    final userById = {
      for (final u in users) (u['id_user'] as num).toInt(): u,
    };

    if (!isAdmin) {
      final admin = users.firstWhere(
        (u) => u['role'] == 'admin',
        orElse: () => {'id_user': 1, 'nama': 'Admin', 'email': '', 'no_hp': ''},
      );
      final adminId = (admin['id_user'] as num).toInt();
      final myMsgs = msgs.where((m) {
        final s = (m['id_pengirim'] as num).toInt();
        final r = (m['id_penerima'] as num).toInt();
        return (s == myId && r == adminId) || (s == adminId && r == myId);
      }).toList();
      final unreplied =
          myMsgs.isNotEmpty && (myMsgs.last['id_pengirim'] as num).toInt() != myId
              ? 1
              : 0;
      return (
        unrepliedTotal: unreplied,
        threads: myMsgs.isEmpty
            ? <ChatThreadSummary>[]
            : [
                ChatThreadSummary(
                  idUser: adminId,
                  nama: (admin['nama'] as String?) ?? 'Admin',
                  email: (admin['email'] as String?) ?? '',
                  noHp: (admin['no_hp'] as String?) ?? '',
                  pesanTerakhir: (myMsgs.last['pesan'] as String?) ?? '',
                  waktuTerakhir: myMsgs.last['waktu'] as String?,
                  unrepliedCount: unreplied,
                ),
              ],
      );
    }

    final threads = <ChatThreadSummary>[];
    int totalUnreplied = 0;
    for (final u in users) {
      if (u['role'] == 'admin') continue;
      final uid = (u['id_user'] as num).toInt();
      final conv = msgs.where((m) {
        final s = (m['id_pengirim'] as num).toInt();
        final r = (m['id_penerima'] as num).toInt();
        return s == uid || r == uid;
      }).toList();
      if (conv.isEmpty) continue;
      final last = conv.last;
      final senderRole =
          userById[(last['id_pengirim'] as num).toInt()]?['role'] ?? '';
      final unreplied = senderRole == 'penyewa' ? 1 : 0;
      totalUnreplied += unreplied;
      threads.add(
        ChatThreadSummary(
          idUser: uid,
          nama: (u['nama'] as String?) ?? 'Penyewa',
          email: (u['email'] as String?) ?? '',
          noHp: (u['no_hp'] as String?) ?? '',
          pesanTerakhir: (last['pesan'] as String?) ?? '',
          waktuTerakhir: last['waktu'] as String?,
          unrepliedCount: unreplied,
        ),
      );
    }
    return (unrepliedTotal: totalUnreplied, threads: threads);
  }

  Future<
      ({
        int unrepliedTotal,
        AppUser? partner,
        List<ChatMessage> messages,
      })> fetchChatMessages({
    required String? authToken,
    int? partnerId,
  }) async {
    final user = await _requireUser(authToken);
    final myId = (user['id_user'] as num).toInt();
    final isAdmin = user['role'] == 'admin';
    final users = await _getList('users?select=id_user,nama,email,role,no_hp,alamat');
    final userById = {
      for (final u in users) (u['id_user'] as num).toInt(): u,
    };

    Map<String, dynamic>? partnerRow;
    if (!isAdmin) {
      partnerRow = users.firstWhere(
        (u) => u['role'] == 'admin',
        orElse: () => <String, dynamic>{},
      );
      if (partnerRow.isEmpty) partnerRow = null;
    } else if (partnerId != null && partnerId > 0) {
      partnerRow = userById[partnerId];
    } else {
      partnerRow = users.firstWhere(
        (u) => u['role'] == 'penyewa',
        orElse: () => <String, dynamic>{},
      );
      if (partnerRow.isEmpty) partnerRow = null;
    }

    final pid = (partnerRow?['id_user'] as num?)?.toInt();
    final allMsgs = await _getList('pesan_chat?order=id_chat.asc');
    final conv = pid == null
        ? <Map<String, dynamic>>[]
        : allMsgs.where((m) {
            final s = (m['id_pengirim'] as num).toInt();
            final r = (m['id_penerima'] as num).toInt();
            return (s == myId && r == pid) || (s == pid && r == myId);
          }).toList();

    final chatMsgs = conv.map((m) {
      final s = (m['id_pengirim'] as num).toInt();
      final sender = userById[s];
      return ChatMessage.fromJson({
        'id_chat': m['id_chat'],
        'id_pengirim': s,
        'id_penerima': m['id_penerima'],
        'nama_pengirim': sender?['nama'] ?? 'User',
        'role_pengirim': sender?['role'] ?? 'penyewa',
        'pesan': m['pesan'],
        'waktu': m['waktu'],
      });
    }).toList();

    final threadSummary = await fetchChatThreads(authToken);
    return (
      unrepliedTotal: threadSummary.unrepliedTotal,
      partner: partnerRow != null ? AppUser.fromJson(partnerRow) : null,
      messages: chatMsgs,
    );
  }

  Future<void> sendChatMessage({
    required String? authToken,
    required String pesan,
    int? idPenerima,
  }) async {
    final user = await _requireUser(authToken);
    final myId = (user['id_user'] as num).toInt();
    int? targetId = idPenerima;
    if (targetId == null || targetId <= 0) {
      final users = await _getList('users?select=id_user,role');
      final targetRole = user['role'] == 'admin' ? 'penyewa' : 'admin';
      final match = users.firstWhere(
        (u) => u['role'] == targetRole,
        orElse: () => <String, dynamic>{},
      );
      targetId = (match['id_user'] as num?)?.toInt();
    }
    if (targetId == null) {
      throw const ApiException('Penerima chat tidak ditemukan.');
    }
    await _request('POST', 'pesan_chat', body: {
      'id_pengirim': myId,
      'id_penerima': targetId,
      'pesan': pesan.trim(),
    });
  }
}
