import 'dart:convert'; // Import pustaka/modul dart:convert

import 'package:flutter/foundation.dart'; // Import pustaka/modul package:flutter/foundation.dart
import 'package:http/http.dart' as http; // Import pustaka/modul package:http/http.dart

import '../models/tanisewa_models.dart'; // Import pustaka/modul ../models/tanisewa_models.dart
import 'supabase_backend.dart'; // Import pustaka/modul supabase_backend.dart

class ApiException implements Exception { // Definisi class ApiException
  final String message; // Inisialisasi nilai variabel
  final int? statusCode; // Inisialisasi nilai variabel

  const ApiException(this.message, {this.statusCode}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  String toString() => message; // Eksekusi pernyataan/properti program
}

class TaniSewaApiClient { // Definisi class TaniSewaApiClient
  String _baseUrl; // Eksekusi pernyataan/properti program
  String? authToken; // Eksekusi pernyataan/properti program
  final http.Client _http; // Inisialisasi nilai variabel

  TaniSewaApiClient({ // Eksekusi pernyataan/properti program
    String? baseUrl, // Eksekusi pernyataan/properti program
    this.authToken, // Parameter properti yang diterima oleh class ini
    http.Client? httpClient, // Eksekusi pernyataan/properti program
  })  : _baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl()), // Eksekusi pernyataan/properti program
        _http = httpClient ?? http.Client(); // Eksekusi pernyataan/properti program

  static String defaultBaseUrl() { // Eksekusi pernyataan/properti program
    if (kIsWeb && // Pengecekan kondisi percabangan
        Uri.base.host.isNotEmpty && // Eksekusi pernyataan/properti program
        Uri.base.host != 'localhost' && // Eksekusi pernyataan/properti program
        Uri.base.host != '127.0.0.1') { // Eksekusi pernyataan/properti program
      return SupabaseBackend.defaultUrl; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) { // Pengecekan kondisi percabangan
      return 'http://10.0.2.2/tanisewa_api'; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    return 'http://localhost/tanisewa_api'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  bool get _useSupabase => SupabaseBackend.isSupabaseUrl(_baseUrl); // Eksekusi pernyataan/properti program
  SupabaseBackend get _sb => // Eksekusi pernyataan/properti program
      SupabaseBackend(baseUrl: _baseUrl, httpClient: _http); // Eksekusi pernyataan/properti program

  static String _normalizeBaseUrl(String raw) { // Eksekusi pernyataan/properti program
    var trimmed = raw.trim(); // Inisialisasi nilai trimmed
    if (trimmed.isEmpty) return defaultBaseUrl(); // Pengecekan kondisi percabangan
    while (trimmed.endsWith('/')) { // Eksekusi pernyataan/properti program
      trimmed = trimmed.substring(0, trimmed.length - 1); // Eksekusi pernyataan/properti program
    }
    return trimmed; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  String get baseUrl => _baseUrl; // Eksekusi pernyataan/properti program

  set baseUrl(String url) { // Eksekusi pernyataan/properti program
    _baseUrl = _normalizeBaseUrl(url); // Eksekusi pernyataan/properti program
  }

  /// Resolves relative `uploads/...` paths through `media.php` so CORS headers
  /// are guaranteed across Chrome Web, Windows Desktop, and Android.
  String resolveMediaUrl(String? path) { // Eksekusi pernyataan/properti program
    if (path == null || path.trim().isEmpty) return ''; // Pengecekan kondisi percabangan
    final p = path.trim(); // Inisialisasi nilai p
    if (p.startsWith('http://') || // Pengecekan kondisi percabangan
        p.startsWith('https://') || // Eksekusi pernyataan/properti program
        p.startsWith('data:image') || // Eksekusi pernyataan/properti program
        p.startsWith('assets/')) { // Eksekusi pernyataan/properti program
      return p; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    final clean = p.startsWith('/') ? p.substring(1) : p; // Inisialisasi nilai clean
    return '$_baseUrl/media.php?f=${Uri.encodeComponent(clean)}'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  /// Downloads raw image bytes over HTTP (CORS-clean for Flutter Web `Image.memory`).
  Future<Uint8List?> fetchImageBytes(String resolvedUrl) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final resp = await _http // Inisialisasi nilai resp
          .get(Uri.parse(resolvedUrl)) // Eksekusi pernyataan/properti program
          .timeout(const Duration(seconds: 15)); // Eksekusi pernyataan/properti program
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) { // Pengecekan kondisi percabangan
        return resp.bodyBytes; // Kembalikan hasil widget/nilai dari fungsi ini
      }
    } catch (_) {} // Tangani error jika proses di dalam try gagal
    return null; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Map<String, String> _headers() { // Eksekusi pernyataan/properti program
    final h = <String, String>{ // Inisialisasi nilai h
      'Content-Type': 'application/json; charset=utf-8', // Eksekusi pernyataan/properti program
      'Accept': 'application/json', // Eksekusi pernyataan/properti program
    };
    if (authToken != null && authToken!.isNotEmpty) { // Pengecekan kondisi percabangan
      h['Authorization'] = 'Bearer $authToken'; // Eksekusi pernyataan/properti program
      h['X-Api-Token'] = authToken!; // Eksekusi pernyataan/properti program
    }
    return h; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Map<String, dynamic> _decodeResponse(http.Response resp) { // Eksekusi pernyataan/properti program
    Map<String, dynamic> data; // Eksekusi pernyataan/properti program
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes)); // Inisialisasi nilai decoded
      if (decoded is Map<String, dynamic>) { // Pengecekan kondisi percabangan
        data = decoded; // Eksekusi pernyataan/properti program
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        throw const FormatException('Respon JSON tidak berbentuk objek.'); // Eksekusi pernyataan/properti program
      }
    } catch (_) { // Tangani error jika proses di dalam try gagal
      throw ApiException( // Eksekusi pernyataan/properti program
        'Respon server tidak valid (HTTP ${resp.statusCode}). Pastikan Apache & MySQL di XAMPP sedang berjalan.', // Eksekusi pernyataan/properti program
        statusCode: resp.statusCode, // Eksekusi pernyataan/properti program
      );
    }

    if (resp.statusCode >= 400 || data['ok'] == false) { // Pengecekan kondisi percabangan
      throw ApiException( // Eksekusi pernyataan/properti program
        (data['message'] as String?) ?? // Eksekusi pernyataan/properti program
            'Permintaan gagal (HTTP ${resp.statusCode}).', // Eksekusi pernyataan/properti program
        statusCode: resp.statusCode, // Eksekusi pernyataan/properti program
      );
    }
    return data; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<Map<String, dynamic>> _get(String endpointWithQuery) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery'); // Inisialisasi nilai uri
      final resp = await _http // Inisialisasi nilai resp
          .get(uri, headers: _headers()) // Eksekusi pernyataan/properti program
          .timeout(const Duration(seconds: 15)); // Eksekusi pernyataan/properti program
      return _decodeResponse(resp); // Kembalikan hasil widget/nilai dari fungsi ini
    } on ApiException { // Eksekusi pernyataan/properti program
      rethrow; // Eksekusi pernyataan/properti program
    } catch (_) { // Tangani error jika proses di dalam try gagal
      throw ApiException( // Eksekusi pernyataan/properti program
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.', // Eksekusi pernyataan/properti program
      );
    }
  }

  Future<Map<String, dynamic>> _post( // Fungsi asynchronous yang mengembalikan Future
    String endpointWithQuery, // Eksekusi pernyataan/properti program
    Map<String, dynamic> body, // Eksekusi pernyataan/properti program
  ) async { // Eksekusi pernyataan/properti program
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery'); // Inisialisasi nilai uri
      final resp = await _http // Inisialisasi nilai resp
          .post(uri, headers: _headers(), body: jsonEncode(body)) // Eksekusi pernyataan/properti program
          .timeout(const Duration(seconds: 25)); // Eksekusi pernyataan/properti program
      return _decodeResponse(resp); // Kembalikan hasil widget/nilai dari fungsi ini
    } on ApiException { // Eksekusi pernyataan/properti program
      rethrow; // Eksekusi pernyataan/properti program
    } catch (_) { // Tangani error jika proses di dalam try gagal
      throw ApiException( // Eksekusi pernyataan/properti program
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.', // Eksekusi pernyataan/properti program
      );
    }
  }

  // Healthcheck
  Future<Map<String, dynamic>> checkHealth() => // Fungsi asynchronous yang mengembalikan Future
      _useSupabase ? _sb.checkHealth() : _get('index.php'); // Eksekusi pernyataan/properti program

  // Auth
  Future<({String token, AppUser user})> login({ // Fungsi asynchronous yang mengembalikan Future
    required String email, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    String? expectedRole, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      final res = await _sb.login( // Inisialisasi nilai res
        email: email, // Eksekusi pernyataan/properti program
        password: password, // Eksekusi pernyataan/properti program
        expectedRole: expectedRole, // Eksekusi pernyataan/properti program
      );
      authToken = res.token; // Eksekusi pernyataan/properti program
      return res; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    final res = await _post('auth.php?action=login', { // Inisialisasi nilai res
      'email': email, // Eksekusi pernyataan/properti program
      'password': password, // Eksekusi pernyataan/properti program
      'expected_role': ?expectedRole, // Eksekusi pernyataan/properti program
    });
    final token = res['token'] as String; // Inisialisasi nilai token
    authToken = token; // Eksekusi pernyataan/properti program
    return ( // Kembalikan hasil widget/nilai dari fungsi ini
      token: token, // Eksekusi pernyataan/properti program
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>), // Eksekusi pernyataan/properti program
    );
  }

  Future<({String token, AppUser user})> register({ // Fungsi asynchronous yang mengembalikan Future
    required String nama, // Parameter properti yang diterima oleh class ini
    required String email, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    required String noHp, // Parameter properti yang diterima oleh class ini
    String? alamat, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      final res = await _sb.register( // Inisialisasi nilai res
        nama: nama, // Eksekusi pernyataan/properti program
        email: email, // Eksekusi pernyataan/properti program
        password: password, // Eksekusi pernyataan/properti program
        noHp: noHp, // Eksekusi pernyataan/properti program
        alamat: alamat, // Eksekusi pernyataan/properti program
      );
      authToken = res.token; // Eksekusi pernyataan/properti program
      return res; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    final res = await _post('auth.php?action=register', { // Inisialisasi nilai res
      'nama': nama, // Eksekusi pernyataan/properti program
      'email': email, // Eksekusi pernyataan/properti program
      'password': password, // Eksekusi pernyataan/properti program
      'no_hp': noHp, // Eksekusi pernyataan/properti program
      'alamat': ?alamat, // Eksekusi pernyataan/properti program
    });
    final token = res['token'] as String; // Inisialisasi nilai token
    authToken = token; // Eksekusi pernyataan/properti program
    return ( // Kembalikan hasil widget/nilai dari fungsi ini
      token: token, // Eksekusi pernyataan/properti program
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>), // Eksekusi pernyataan/properti program
    );
  }

  Future<AppUser> fetchMe() async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.fetchMe(authToken); // Pengecekan kondisi percabangan
    final res = await _get('auth.php?action=me'); // Inisialisasi nilai res
    return AppUser.fromJson(res['user'] as Map<String, dynamic>); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<AppUser> updateProfile({ // Fungsi asynchronous yang mengembalikan Future
    required String nama, // Parameter properti yang diterima oleh class ini
    required String noHp, // Parameter properti yang diterima oleh class ini
    required String alamat, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.updateProfile( // Kembalikan hasil widget/nilai dari fungsi ini
        authToken: authToken, // Eksekusi pernyataan/properti program
        nama: nama, // Eksekusi pernyataan/properti program
        noHp: noHp, // Eksekusi pernyataan/properti program
        alamat: alamat, // Eksekusi pernyataan/properti program
      );
    }
    final res = await _post('auth.php?action=update_profile', { // Inisialisasi nilai res
      'nama': nama, // Eksekusi pernyataan/properti program
      'no_hp': noHp, // Eksekusi pernyataan/properti program
      'alamat': alamat, // Eksekusi pernyataan/properti program
    });
    return AppUser.fromJson(res['user'] as Map<String, dynamic>); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> changePassword({ // Fungsi asynchronous yang mengembalikan Future
    required String currentPassword, // Parameter properti yang diterima oleh class ini
    required String newPassword, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.changePassword( // Kembalikan hasil widget/nilai dari fungsi ini
        authToken: authToken, // Eksekusi pernyataan/properti program
        currentPassword: currentPassword, // Eksekusi pernyataan/properti program
        newPassword: newPassword, // Eksekusi pernyataan/properti program
      );
    }
    await _post('auth.php?action=change_password', { // Tunggu proses asynchronous hingga selesai
      'current_password': currentPassword, // Eksekusi pernyataan/properti program
      'new_password': newPassword, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> logout() async { // Fungsi asynchronous yang mengembalikan Future
    if (!_useSupabase) { // Pengecekan kondisi percabangan
      try { // Blok eksekusi yang dijaga agar error bisa ditangani
        await _post('auth.php?action=logout', {}); // Tunggu proses asynchronous hingga selesai
      } catch (_) {} // Tangani error jika proses di dalam try gagal
    }
    authToken = null; // Eksekusi pernyataan/properti program
  }

  // Katalog & Master Data
  Future< // Fungsi asynchronous yang mengembalikan Future
      ({
        List<KategoriAlat> kategori, // Eksekusi pernyataan/properti program
        List<CatalogItem> alat, // Eksekusi pernyataan/properti program
        List<CatalogItem> paket, // Eksekusi pernyataan/properti program
      })> fetchKatalog() async { // Eksekusi pernyataan/properti program
    if (_useSupabase) return _sb.fetchKatalog(); // Pengecekan kondisi percabangan
    final res = await _get('katalog.php'); // Inisialisasi nilai res
    final kategori = (res['kategori'] as List<dynamic>? ?? []) // Inisialisasi nilai kategori
        .map((e) => KategoriAlat.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    final alat = (res['alat'] as List<dynamic>? ?? []) // Inisialisasi nilai alat
        .map((e) => CatalogItem.fromAlatJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    final paket = (res['paket'] as List<dynamic>? ?? []) // Inisialisasi nilai paket
        .map((e) => CatalogItem.fromPaketJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    return (kategori: kategori, alat: alat, paket: paket); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> saveAlat({ // Fungsi asynchronous yang mengembalikan Future
    int? idAlat, // Eksekusi pernyataan/properti program
    required int idKategori, // Parameter properti yang diterima oleh class ini
    required String namaAlat, // Parameter properti yang diterima oleh class ini
    required int hargaSewa, // Parameter properti yang diterima oleh class ini
    required int stok, // Parameter properti yang diterima oleh class ini
    required String deskripsi, // Parameter properti yang diterima oleh class ini
    String? gambar, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.saveAlat( // Kembalikan hasil widget/nilai dari fungsi ini
        idAlat: idAlat, // Eksekusi pernyataan/properti program
        idKategori: idKategori, // Eksekusi pernyataan/properti program
        namaAlat: namaAlat, // Eksekusi pernyataan/properti program
        hargaSewa: hargaSewa, // Eksekusi pernyataan/properti program
        stok: stok, // Eksekusi pernyataan/properti program
        deskripsi: deskripsi, // Eksekusi pernyataan/properti program
        gambar: gambar, // Eksekusi pernyataan/properti program
      );
    }
    await _post('katalog.php?action=save_alat', { // Tunggu proses asynchronous hingga selesai
      'id_alat': ?idAlat, // Eksekusi pernyataan/properti program
      'id_kategori': idKategori, // Eksekusi pernyataan/properti program
      'nama_alat': namaAlat, // Eksekusi pernyataan/properti program
      'harga_sewa': hargaSewa, // Eksekusi pernyataan/properti program
      'stok': stok, // Eksekusi pernyataan/properti program
      'deskripsi': deskripsi, // Eksekusi pernyataan/properti program
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // Pengecekan kondisi percabangan
    });
  }

  Future<void> deleteAlat(int idAlat) async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.deleteAlat(idAlat); // Pengecekan kondisi percabangan
    await _post('katalog.php?action=delete_alat', {'id_alat': idAlat}); // Tunggu proses asynchronous hingga selesai
  }

  Future<void> savePaket({ // Fungsi asynchronous yang mengembalikan Future
    int? idPaket, // Eksekusi pernyataan/properti program
    int? idKategori, // Eksekusi pernyataan/properti program
    required String namaPaket, // Parameter properti yang diterima oleh class ini
    required int durasiHari, // Parameter properti yang diterima oleh class ini
    required int hargaPaket, // Parameter properti yang diterima oleh class ini
    required String deskripsi, // Parameter properti yang diterima oleh class ini
    String? gambar, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.savePaket( // Kembalikan hasil widget/nilai dari fungsi ini
        idPaket: idPaket, // Eksekusi pernyataan/properti program
        idKategori: idKategori, // Eksekusi pernyataan/properti program
        namaPaket: namaPaket, // Eksekusi pernyataan/properti program
        durasiHari: durasiHari, // Eksekusi pernyataan/properti program
        hargaPaket: hargaPaket, // Eksekusi pernyataan/properti program
        deskripsi: deskripsi, // Eksekusi pernyataan/properti program
        gambar: gambar, // Eksekusi pernyataan/properti program
      );
    }
    await _post('katalog.php?action=save_paket', { // Tunggu proses asynchronous hingga selesai
      'id_paket': ?idPaket, // Eksekusi pernyataan/properti program
      'id_kategori': ?idKategori, // Eksekusi pernyataan/properti program
      'nama_paket': namaPaket, // Eksekusi pernyataan/properti program
      'durasi_hari': durasiHari, // Eksekusi pernyataan/properti program
      'harga_paket': hargaPaket, // Eksekusi pernyataan/properti program
      'deskripsi': deskripsi, // Eksekusi pernyataan/properti program
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // Pengecekan kondisi percabangan
    });
  }

  Future<void> deletePaket(int idPaket) async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.deletePaket(idPaket); // Pengecekan kondisi percabangan
    await _post('katalog.php?action=delete_paket', {'id_paket': idPaket}); // Tunggu proses asynchronous hingga selesai
  }

  // Transaksi Sewa, Bukti Bayar & Riwayat Kondisi
  Future<List<RentalTransaction>> fetchTransaksi() async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.fetchTransaksi(authToken); // Pengecekan kondisi percabangan
    final res = await _get('transaksi.php'); // Inisialisasi nilai res
    return (res['transaksi'] as List<dynamic>? ?? []) // Kembalikan hasil widget/nilai dari fungsi ini
        .map((e) => RentalTransaction.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
  }

  Future<RentalTransaction> createTransaksi({ // Fungsi asynchronous yang mengembalikan Future
    required String tanggalSewaIso, // Parameter properti yang diterima oleh class ini
    required int durasiHari, // Parameter properti yang diterima oleh class ini
    required String noHpPenyewa, // Parameter properti yang diterima oleh class ini
    required String alamatPengiriman, // Parameter properti yang diterima oleh class ini
    required List<Map<String, dynamic>> items, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.createTransaksi( // Kembalikan hasil widget/nilai dari fungsi ini
        authToken: authToken, // Eksekusi pernyataan/properti program
        tanggalSewaIso: tanggalSewaIso, // Eksekusi pernyataan/properti program
        durasiHari: durasiHari, // Eksekusi pernyataan/properti program
        noHpPenyewa: noHpPenyewa, // Eksekusi pernyataan/properti program
        alamatPengiriman: alamatPengiriman, // Eksekusi pernyataan/properti program
        items: items, // Eksekusi pernyataan/properti program
      );
    }
    final res = await _post('transaksi.php?action=create', { // Inisialisasi nilai res
      'tanggal_sewa': tanggalSewaIso, // Eksekusi pernyataan/properti program
      'durasi_hari': durasiHari, // Eksekusi pernyataan/properti program
      'no_hp_penyewa': noHpPenyewa, // Eksekusi pernyataan/properti program
      'alamat_pengiriman': alamatPengiriman, // Eksekusi pernyataan/properti program
      'items': items, // Eksekusi pernyataan/properti program
    });
    return RentalTransaction.fromJson( // Kembalikan hasil widget/nilai dari fungsi ini
      res['transaksi'] as Map<String, dynamic>, // Eksekusi pernyataan/properti program
    );
  }

  Future<void> uploadBuktiPembayaran({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.uploadBuktiPembayaran( // Kembalikan hasil widget/nilai dari fungsi ini
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        metodeBayar: metodeBayar, // Eksekusi pernyataan/properti program
        buktiBase64: buktiBase64, // Eksekusi pernyataan/properti program
      );
    }
    await _post('transaksi.php?action=upload_bukti', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'metode_bayar': metodeBayar, // Eksekusi pernyataan/properti program
      'bukti_bayar': buktiBase64, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> verifikasiPembayaran({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String keputusan, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.verifikasiPembayaran( // Kembalikan hasil widget/nilai dari fungsi ini
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        keputusan: keputusan, // Eksekusi pernyataan/properti program
      );
    }
    await _post('transaksi.php?action=verifikasi_pembayaran', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'keputusan': keputusan, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> uploadBuktiDenda({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.uploadBuktiDenda( // Kembalikan hasil widget/nilai dari fungsi ini
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        metodeBayar: metodeBayar, // Eksekusi pernyataan/properti program
        buktiBase64: buktiBase64, // Eksekusi pernyataan/properti program
      );
    }
    await _post('transaksi.php?action=upload_bukti_denda', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'metode_bayar': metodeBayar, // Eksekusi pernyataan/properti program
      'bukti_denda': buktiBase64, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> verifikasiDenda({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String keputusan, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.verifikasiDenda( // Kembalikan hasil widget/nilai dari fungsi ini
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        keputusan: keputusan, // Eksekusi pernyataan/properti program
      );
    }
    await _post('transaksi.php?action=verifikasi_denda', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'keputusan': keputusan, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> updateKondisiAlat({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String statusKondisi, // Parameter properti yang diterima oleh class ini
    required String catatan, // Parameter properti yang diterima oleh class ini
    required String fotoBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.updateKondisiAlat( // Kembalikan hasil widget/nilai dari fungsi ini
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        statusKondisi: statusKondisi, // Eksekusi pernyataan/properti program
        catatan: catatan, // Eksekusi pernyataan/properti program
        fotoBase64: fotoBase64, // Eksekusi pernyataan/properti program
      );
    }
    await _post('transaksi.php?action=update_kondisi', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'status_kondisi': statusKondisi, // Eksekusi pernyataan/properti program
      'catatan': catatan, // Eksekusi pernyataan/properti program
      'foto_kondisi': fotoBase64, // Eksekusi pernyataan/properti program
    });
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.cancelTransaksi(idTransaksi); // Pengecekan kondisi percabangan
    await _post('transaksi.php?action=cancel', { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
    });
  }

  Future<LaporanPendapatan> fetchLaporan() async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.fetchLaporan(); // Pengecekan kondisi percabangan
    final res = await _get('transaksi.php?action=laporan'); // Inisialisasi nilai res
    return LaporanPendapatan.fromJson( // Kembalikan hasil widget/nilai dari fungsi ini
      res['laporan'] as Map<String, dynamic>, // Eksekusi pernyataan/properti program
    );
  }

  // Chat Konsultasi (`pesan_chat`) & Unreplied Count Badge
  Future<int> fetchUnrepliedChatCount() async { // Fungsi asynchronous yang mengembalikan Future
    if (_useSupabase) return _sb.fetchUnrepliedChatCount(authToken); // Pengecekan kondisi percabangan
    final res = await _get('chat.php?action=unread_count'); // Inisialisasi nilai res
    return (res['unreplied_count'] as num?)?.toInt() ?? 0; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})> // Fungsi asynchronous yang mengembalikan Future
      fetchChatThreads() async { // Eksekusi pernyataan/properti program
    if (_useSupabase) return _sb.fetchChatThreads(authToken); // Pengecekan kondisi percabangan
    final res = await _get('chat.php?action=threads'); // Inisialisasi nilai res
    final threads = (res['threads'] as List<dynamic>? ?? []) // Inisialisasi nilai threads
        .map((e) => ChatThreadSummary.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    final total = (res['unreplied_count'] as num?)?.toInt() ?? // Inisialisasi nilai total
        threads.fold<int>(0, (acc, t) => acc + t.unrepliedCount); // Eksekusi pernyataan/properti program
    return (unrepliedTotal: total, threads: threads); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future< // Fungsi asynchronous yang mengembalikan Future
      ({
        int unrepliedTotal, // Eksekusi pernyataan/properti program
        AppUser? partner, // Eksekusi pernyataan/properti program
        List<ChatMessage> messages, // Eksekusi pernyataan/properti program
      })> fetchChatMessages({int? partnerId}) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.fetchChatMessages( // Kembalikan hasil widget/nilai dari fungsi ini
        authToken: authToken, // Eksekusi pernyataan/properti program
        partnerId: partnerId, // Eksekusi pernyataan/properti program
      );
    }
    final query = partnerId != null && partnerId > 0 // Inisialisasi nilai query
        ? 'chat.php?partner_id=$partnerId' // Eksekusi pernyataan/properti program
        : 'chat.php'; // Eksekusi pernyataan/properti program
    final res = await _get(query); // Inisialisasi nilai res
    final partnerJson = res['partner'] as Map<String, dynamic>?; // Inisialisasi nilai partnerJson
    final msgs = (res['messages'] as List<dynamic>? ?? []) // Inisialisasi nilai msgs
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    return ( // Kembalikan hasil widget/nilai dari fungsi ini
      unrepliedTotal: (res['unreplied_count'] as num?)?.toInt() ?? 0, // Eksekusi pernyataan/properti program
      partner: partnerJson != null ? AppUser.fromJson(partnerJson) : null, // Eksekusi pernyataan/properti program
      messages: msgs, // Eksekusi pernyataan/properti program
    );
  }

  Future<void> sendChatMessage({ // Fungsi asynchronous yang mengembalikan Future
    required String pesan, // Parameter properti yang diterima oleh class ini
    int? idPenerima, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    if (_useSupabase) { // Pengecekan kondisi percabangan
      return _sb.sendChatMessage( // Kembalikan hasil widget/nilai dari fungsi ini
        authToken: authToken, // Eksekusi pernyataan/properti program
        pesan: pesan, // Eksekusi pernyataan/properti program
        idPenerima: idPenerima, // Eksekusi pernyataan/properti program
      );
    }
    await _post('chat.php', { // Tunggu proses asynchronous hingga selesai
      'pesan': pesan, // Eksekusi pernyataan/properti program
      'id_penerima': ?idPenerima, // Eksekusi pernyataan/properti program
    });
  }
}
