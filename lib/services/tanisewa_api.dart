import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/tanisewa_models.dart';
import 'supabase_backend.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class TaniSewaApiClient {
  String _baseUrl;
  String? authToken;
  final http.Client _http;

  TaniSewaApiClient({
    String? baseUrl,
    this.authToken,
    http.Client? httpClient,
  })  : _baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl()),
        _http = httpClient ?? http.Client();

  static String defaultBaseUrl() {
    if (kIsWeb &&
        Uri.base.host.isNotEmpty &&
        Uri.base.host != 'localhost' &&
        Uri.base.host != '127.0.0.1') {
      return SupabaseBackend.defaultUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/tanisewa_api';
    }
    return 'http://localhost/tanisewa_api';
  }

  bool get _useSupabase => SupabaseBackend.isSupabaseUrl(_baseUrl);
  SupabaseBackend get _sb =>
      SupabaseBackend(baseUrl: _baseUrl, httpClient: _http);

  static String _normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return defaultBaseUrl();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  String get baseUrl => _baseUrl;

  set baseUrl(String url) {
    _baseUrl = _normalizeBaseUrl(url);
  }

  /// Resolves relative `uploads/...` paths through `media.php` so CORS headers
  /// are guaranteed across Chrome Web, Windows Desktop, and Android.
  String resolveMediaUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    final p = path.trim();
    if (p.startsWith('http://') ||
        p.startsWith('https://') ||
        p.startsWith('data:image') ||
        p.startsWith('assets/')) {
      return p;
    }
    final clean = p.startsWith('/') ? p.substring(1) : p;
    return '$_baseUrl/media.php?f=${Uri.encodeComponent(clean)}';
  }

  /// Downloads raw image bytes over HTTP (CORS-clean for Flutter Web `Image.memory`).
  Future<Uint8List?> fetchImageBytes(String resolvedUrl) async {
    try {
      final resp = await _http
          .get(Uri.parse(resolvedUrl))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
        return resp.bodyBytes;
      }
    } catch (_) {}
    return null;
  }

  Map<String, String> _headers() {
    final h = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };
    if (authToken != null && authToken!.isNotEmpty) {
      h['Authorization'] = 'Bearer $authToken';
      h['X-Api-Token'] = authToken!;
    }
    return h;
  }

  Map<String, dynamic> _decodeResponse(http.Response resp) {
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      } else {
        throw const FormatException('Respon JSON tidak berbentuk objek.');
      }
    } catch (_) {
      throw ApiException(
        'Respon server tidak valid (HTTP ${resp.statusCode}). Pastikan Apache & MySQL di XAMPP sedang berjalan.',
        statusCode: resp.statusCode,
      );
    }

    if (resp.statusCode >= 400 || data['ok'] == false) {
      throw ApiException(
        (data['message'] as String?) ??
            'Permintaan gagal (HTTP ${resp.statusCode}).',
        statusCode: resp.statusCode,
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> _get(String endpointWithQuery) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery');
      final resp = await _http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 15));
      return _decodeResponse(resp);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.',
      );
    }
  }

  Future<Map<String, dynamic>> _post(
    String endpointWithQuery,
    Map<String, dynamic> body,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery');
      final resp = await _http
          .post(uri, headers: _headers(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 25));
      return _decodeResponse(resp);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.',
      );
    }
  }

  // Healthcheck
  Future<Map<String, dynamic>> checkHealth() =>
      _useSupabase ? _sb.checkHealth() : _get('index.php');

  // Auth
  Future<({String token, AppUser user})> login({
    required String email,
    required String password,
    String? expectedRole,
  }) async {
    if (_useSupabase) {
      final res = await _sb.login(
        email: email,
        password: password,
        expectedRole: expectedRole,
      );
      authToken = res.token;
      return res;
    }
    final res = await _post('auth.php?action=login', {
      'email': email,
      'password': password,
      'expected_role': ?expectedRole,
    });
    final token = res['token'] as String;
    authToken = token;
    return (
      token: token,
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>),
    );
  }

  Future<({String token, AppUser user})> register({
    required String nama,
    required String email,
    required String password,
    required String noHp,
    String? alamat,
  }) async {
    if (_useSupabase) {
      final res = await _sb.register(
        nama: nama,
        email: email,
        password: password,
        noHp: noHp,
        alamat: alamat,
      );
      authToken = res.token;
      return res;
    }
    final res = await _post('auth.php?action=register', {
      'nama': nama,
      'email': email,
      'password': password,
      'no_hp': noHp,
      'alamat': ?alamat,
    });
    final token = res['token'] as String;
    authToken = token;
    return (
      token: token,
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>),
    );
  }

  Future<AppUser> fetchMe() async {
    if (_useSupabase) return _sb.fetchMe(authToken);
    final res = await _get('auth.php?action=me');
    return AppUser.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<AppUser> updateProfile({
    required String nama,
    required String noHp,
    required String alamat,
  }) async {
    if (_useSupabase) {
      return _sb.updateProfile(
        authToken: authToken,
        nama: nama,
        noHp: noHp,
        alamat: alamat,
      );
    }
    final res = await _post('auth.php?action=update_profile', {
      'nama': nama,
      'no_hp': noHp,
      'alamat': alamat,
    });
    return AppUser.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_useSupabase) {
      return _sb.changePassword(
        authToken: authToken,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    }
    await _post('auth.php?action=change_password', {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }

  Future<void> logout() async {
    if (!_useSupabase) {
      try {
        await _post('auth.php?action=logout', {});
      } catch (_) {}
    }
    authToken = null;
  }

  // Katalog & Master Data
  Future<
      ({
        List<KategoriAlat> kategori,
        List<CatalogItem> alat,
        List<CatalogItem> paket,
      })> fetchKatalog() async {
    if (_useSupabase) return _sb.fetchKatalog();
    final res = await _get('katalog.php');
    final kategori = (res['kategori'] as List<dynamic>? ?? [])
        .map((e) => KategoriAlat.fromJson(e as Map<String, dynamic>))
        .toList();
    final alat = (res['alat'] as List<dynamic>? ?? [])
        .map((e) => CatalogItem.fromAlatJson(e as Map<String, dynamic>))
        .toList();
    final paket = (res['paket'] as List<dynamic>? ?? [])
        .map((e) => CatalogItem.fromPaketJson(e as Map<String, dynamic>))
        .toList();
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
    if (_useSupabase) {
      return _sb.saveAlat(
        idAlat: idAlat,
        idKategori: idKategori,
        namaAlat: namaAlat,
        hargaSewa: hargaSewa,
        stok: stok,
        deskripsi: deskripsi,
        gambar: gambar,
      );
    }
    await _post('katalog.php?action=save_alat', {
      'id_alat': ?idAlat,
      'id_kategori': idKategori,
      'nama_alat': namaAlat,
      'harga_sewa': hargaSewa,
      'stok': stok,
      'deskripsi': deskripsi,
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar,
    });
  }

  Future<void> deleteAlat(int idAlat) async {
    if (_useSupabase) return _sb.deleteAlat(idAlat);
    await _post('katalog.php?action=delete_alat', {'id_alat': idAlat});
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
    if (_useSupabase) {
      return _sb.savePaket(
        idPaket: idPaket,
        idKategori: idKategori,
        namaPaket: namaPaket,
        durasiHari: durasiHari,
        hargaPaket: hargaPaket,
        deskripsi: deskripsi,
        gambar: gambar,
      );
    }
    await _post('katalog.php?action=save_paket', {
      'id_paket': ?idPaket,
      'id_kategori': ?idKategori,
      'nama_paket': namaPaket,
      'durasi_hari': durasiHari,
      'harga_paket': hargaPaket,
      'deskripsi': deskripsi,
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar,
    });
  }

  Future<void> deletePaket(int idPaket) async {
    if (_useSupabase) return _sb.deletePaket(idPaket);
    await _post('katalog.php?action=delete_paket', {'id_paket': idPaket});
  }

  // Transaksi Sewa, Bukti Bayar & Riwayat Kondisi
  Future<List<RentalTransaction>> fetchTransaksi() async {
    if (_useSupabase) return _sb.fetchTransaksi(authToken);
    final res = await _get('transaksi.php');
    return (res['transaksi'] as List<dynamic>? ?? [])
        .map((e) => RentalTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<RentalTransaction> createTransaksi({
    required String tanggalSewaIso,
    required int durasiHari,
    required String noHpPenyewa,
    required String alamatPengiriman,
    required List<Map<String, dynamic>> items,
  }) async {
    if (_useSupabase) {
      return _sb.createTransaksi(
        authToken: authToken,
        tanggalSewaIso: tanggalSewaIso,
        durasiHari: durasiHari,
        noHpPenyewa: noHpPenyewa,
        alamatPengiriman: alamatPengiriman,
        items: items,
      );
    }
    final res = await _post('transaksi.php?action=create', {
      'tanggal_sewa': tanggalSewaIso,
      'durasi_hari': durasiHari,
      'no_hp_penyewa': noHpPenyewa,
      'alamat_pengiriman': alamatPengiriman,
      'items': items,
    });
    return RentalTransaction.fromJson(
      res['transaksi'] as Map<String, dynamic>,
    );
  }

  Future<void> uploadBuktiPembayaran({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    if (_useSupabase) {
      return _sb.uploadBuktiPembayaran(
        idTransaksi: idTransaksi,
        metodeBayar: metodeBayar,
        buktiBase64: buktiBase64,
      );
    }
    await _post('transaksi.php?action=upload_bukti', {
      'id_transaksi': idTransaksi,
      'metode_bayar': metodeBayar,
      'bukti_bayar': buktiBase64,
    });
  }

  Future<void> verifikasiPembayaran({
    required int idTransaksi,
    required String keputusan,
  }) async {
    if (_useSupabase) {
      return _sb.verifikasiPembayaran(
        idTransaksi: idTransaksi,
        keputusan: keputusan,
      );
    }
    await _post('transaksi.php?action=verifikasi_pembayaran', {
      'id_transaksi': idTransaksi,
      'keputusan': keputusan,
    });
  }

  Future<void> uploadBuktiDenda({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    if (_useSupabase) {
      return _sb.uploadBuktiDenda(
        idTransaksi: idTransaksi,
        metodeBayar: metodeBayar,
        buktiBase64: buktiBase64,
      );
    }
    await _post('transaksi.php?action=upload_bukti_denda', {
      'id_transaksi': idTransaksi,
      'metode_bayar': metodeBayar,
      'bukti_denda': buktiBase64,
    });
  }

  Future<void> verifikasiDenda({
    required int idTransaksi,
    required String keputusan,
  }) async {
    if (_useSupabase) {
      return _sb.verifikasiDenda(
        idTransaksi: idTransaksi,
        keputusan: keputusan,
      );
    }
    await _post('transaksi.php?action=verifikasi_denda', {
      'id_transaksi': idTransaksi,
      'keputusan': keputusan,
    });
  }

  Future<void> updateKondisiAlat({
    required int idTransaksi,
    required String statusKondisi,
    required String catatan,
    required String fotoBase64,
  }) async {
    if (_useSupabase) {
      return _sb.updateKondisiAlat(
        idTransaksi: idTransaksi,
        statusKondisi: statusKondisi,
        catatan: catatan,
        fotoBase64: fotoBase64,
      );
    }
    await _post('transaksi.php?action=update_kondisi', {
      'id_transaksi': idTransaksi,
      'status_kondisi': statusKondisi,
      'catatan': catatan,
      'foto_kondisi': fotoBase64,
    });
  }

  Future<void> cancelTransaksi(int idTransaksi) async {
    if (_useSupabase) return _sb.cancelTransaksi(idTransaksi);
    await _post('transaksi.php?action=cancel', {
      'id_transaksi': idTransaksi,
    });
  }

  Future<LaporanPendapatan> fetchLaporan() async {
    if (_useSupabase) return _sb.fetchLaporan();
    final res = await _get('transaksi.php?action=laporan');
    return LaporanPendapatan.fromJson(
      res['laporan'] as Map<String, dynamic>,
    );
  }

  // Chat Konsultasi (`pesan_chat`) & Unreplied Count Badge
  Future<int> fetchUnrepliedChatCount() async {
    if (_useSupabase) return _sb.fetchUnrepliedChatCount(authToken);
    final res = await _get('chat.php?action=unread_count');
    return (res['unreplied_count'] as num?)?.toInt() ?? 0;
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})>
      fetchChatThreads() async {
    if (_useSupabase) return _sb.fetchChatThreads(authToken);
    final res = await _get('chat.php?action=threads');
    final threads = (res['threads'] as List<dynamic>? ?? [])
        .map((e) => ChatThreadSummary.fromJson(e as Map<String, dynamic>))
        .toList();
    final total = (res['unreplied_count'] as num?)?.toInt() ??
        threads.fold<int>(0, (acc, t) => acc + t.unrepliedCount);
    return (unrepliedTotal: total, threads: threads);
  }

  Future<
      ({
        int unrepliedTotal,
        AppUser? partner,
        List<ChatMessage> messages,
      })> fetchChatMessages({int? partnerId}) async {
    if (_useSupabase) {
      return _sb.fetchChatMessages(
        authToken: authToken,
        partnerId: partnerId,
      );
    }
    final query = partnerId != null && partnerId > 0
        ? 'chat.php?partner_id=$partnerId'
        : 'chat.php';
    final res = await _get(query);
    final partnerJson = res['partner'] as Map<String, dynamic>?;
    final msgs = (res['messages'] as List<dynamic>? ?? [])
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      unrepliedTotal: (res['unreplied_count'] as num?)?.toInt() ?? 0,
      partner: partnerJson != null ? AppUser.fromJson(partnerJson) : null,
      messages: msgs,
    );
  }

  Future<void> sendChatMessage({
    required String pesan,
    int? idPenerima,
  }) async {
    if (_useSupabase) {
      return _sb.sendChatMessage(
        authToken: authToken,
        pesan: pesan,
        idPenerima: idPenerima,
      );
    }
    await _post('chat.php', {
      'pesan': pesan,
      'id_penerima': ?idPenerima,
    });
  }
}
