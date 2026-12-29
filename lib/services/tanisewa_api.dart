import 'dart:convert'; // ambil modul dart:convert

import 'package:flutter/foundation.dart'; // ambil modul foundation.dart
import 'package:http/http.dart' as http; // ambil modul http.dart

import '../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import 'supabase_backend.dart'; // ambil modul supabase_backend.dart

class ApiException implements Exception { // cetakan data ApiException
  final String message; // siapkan variabel data
  final int? statusCode; // siapkan variabel data

  const ApiException(this.message, {this.statusCode}); // siapkan variabel data

  @override // ubah fungsi bawaan
  String toString() => message; // jalankan perintah ini
}

class TaniSewaApiClient { // cetakan data TaniSewaApiClient
  String _baseUrl; // jalankan perintah ini
  String? authToken; // jalankan perintah ini
  final http.Client _http; // siapkan variabel data

  TaniSewaApiClient({ // jalankan perintah ini
    String? baseUrl, // jalankan perintah ini
    this.authToken, // data wajib yang diterima bagian ini
    http.Client? httpClient, // jalankan perintah ini
  })  : _baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl()), // isi nilai untuk })
        _http = httpClient ?? http.Client(); // jalankan perintah ini

  static String defaultBaseUrl() { // jalankan perintah ini
    if (kIsWeb && // cek kondisi sebelum lanjut
        Uri.base.host.isNotEmpty && // jalankan perintah ini
        Uri.base.host != 'localhost' && // jalankan perintah ini
        Uri.base.host != '127.0.0.1') { // jalankan perintah ini
      return SupabaseBackend.defaultUrl; // kirim hasil baliknya
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) { // cek kondisi sebelum lanjut
      return 'http://10.0.2.2/tanisewa_api'; // kirim hasil baliknya
    }
    return 'http://localhost/tanisewa_api'; // kirim hasil baliknya
  }

  bool get _useSupabase => SupabaseBackend.isSupabaseUrl(_baseUrl); // jalankan perintah ini
  SupabaseBackend get _sb => // jalankan perintah ini
      SupabaseBackend(baseUrl: _baseUrl, httpClient: _http); // jalankan perintah ini

  static String _normalizeBaseUrl(String raw) { // jalankan perintah ini
    var trimmed = raw.trim(); // siapkan variabel trimmed
    if (trimmed.isEmpty) return defaultBaseUrl(); // cek kalau isiannya masih kosong
    while (trimmed.endsWith('/')) { // jalankan perintah ini
      trimmed = trimmed.substring(0, trimmed.length - 1); // jalankan perintah ini
    }
    return trimmed; // kirim hasil baliknya
  }

  String get baseUrl => _baseUrl; // jalankan perintah ini

  set baseUrl(String url) { // jalankan perintah ini
    _baseUrl = _normalizeBaseUrl(url); // jalankan perintah ini
  }

  /// Resolves relative `uploads/...` paths through `media.php` so CORS headers
  /// are guaranteed across Chrome Web, Windows Desktop, and Android.
  String resolveMediaUrl(String? path) { // jalankan perintah ini
    if (path == null || path.trim().isEmpty) return ''; // cek kalau isiannya masih kosong
    final p = path.trim(); // siapkan variabel p
    if (p.startsWith('http://') || // cek kondisi sebelum lanjut
        p.startsWith('https://') || // isi nilai untuk p.startsWith('https
        p.startsWith('data:image') || // isi nilai untuk p.startsWith('data
        p.startsWith('assets/')) { // jalankan perintah ini
      return p; // kirim hasil baliknya
    }
    final clean = p.startsWith('/') ? p.substring(1) : p; // siapkan variabel clean
    return '$_baseUrl/media.php?f=${Uri.encodeComponent(clean)}'; // kirim hasil baliknya
  }

  /// Downloads raw image bytes over HTTP (CORS-clean for Flutter Web `Image.memory`).
  Future<Uint8List?> fetchImageBytes(String resolvedUrl) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      final resp = await _http // siapkan variabel resp
          .get(Uri.parse(resolvedUrl)) // jalankan perintah ini
          .timeout(const Duration(seconds: 15)); // jalankan perintah ini
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) { // cek kondisi sebelum lanjut
        return resp.bodyBytes; // kirim hasil baliknya
      }
    } catch (_) {} // tangkap pesan gagalnya kalau error
    return null; // kirim hasil baliknya
  }

  Map<String, String> _headers() { // jalankan perintah ini
    final h = <String, String>{ // siapkan variabel h
      'Content-Type': 'application/json; charset=utf-8', // teks yang dikirim atau ditampilkan
      'Accept': 'application/json', // teks yang dikirim atau ditampilkan
    };
    if (authToken != null && authToken!.isNotEmpty) { // cek kalau datanya sudah ada
      h['Authorization'] = 'Bearer $authToken'; // jalankan perintah ini
      h['X-Api-Token'] = authToken!; // jalankan perintah ini
    }
    return h; // kirim hasil baliknya
  }

  Map<String, dynamic> _decodeResponse(http.Response resp) { // jalankan perintah ini
    Map<String, dynamic> data; // jalankan perintah ini
    try { // coba jalankan proses berikut
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes)); // siapkan variabel decoded
      if (decoded is Map<String, dynamic>) { // cek kondisi sebelum lanjut
        data = decoded; // jalankan perintah ini
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        throw const FormatException('Respon JSON tidak berbentuk objek.'); // jalankan perintah ini
      }
    } catch (_) { // tangkap pesan gagalnya kalau error
      throw ApiException( // jalankan perintah ini
        'Respon server tidak valid (HTTP ${resp.statusCode}). Pastikan Apache & MySQL di XAMPP sedang berjalan.', // teks yang dikirim atau ditampilkan
        statusCode: resp.statusCode, // isi nilai untuk statusCode
      );
    }

    if (resp.statusCode >= 400 || data['ok'] == false) { // cek kondisi sebelum lanjut
      throw ApiException( // jalankan perintah ini
        (data['message'] as String?) ?? // jalankan perintah ini
            'Permintaan gagal (HTTP ${resp.statusCode}).', // teks yang dikirim atau ditampilkan
        statusCode: resp.statusCode, // isi nilai untuk statusCode
      );
    }
    return data; // kirim hasil baliknya
  }

  Future<Map<String, dynamic>> _get(String endpointWithQuery) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery'); // siapkan variabel uri
      final resp = await _http // siapkan variabel resp
          .get(uri, headers: _headers()) // isi nilai untuk .get(uri, headers
          .timeout(const Duration(seconds: 15)); // jalankan perintah ini
      return _decodeResponse(resp); // kirim hasil baliknya
    } on ApiException { // jalankan perintah ini
      rethrow; // jalankan perintah ini
    } catch (_) { // tangkap pesan gagalnya kalau error
      throw ApiException( // jalankan perintah ini
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.', // teks yang dikirim atau ditampilkan
      );
    }
  }

  Future<Map<String, dynamic>> _post( // proses yang menunggu hasil dari server atau perangkat
    String endpointWithQuery, // jalankan perintah ini
    Map<String, dynamic> body, // jalankan perintah ini
  ) async { // jalankan perintah ini
    try { // coba jalankan proses berikut
      final uri = Uri.parse('$_baseUrl/$endpointWithQuery'); // siapkan variabel uri
      final resp = await _http // siapkan variabel resp
          .post(uri, headers: _headers(), body: jsonEncode(body)) // isi nilai untuk .post(uri, headers
          .timeout(const Duration(seconds: 25)); // jalankan perintah ini
      return _decodeResponse(resp); // kirim hasil baliknya
    } on ApiException { // jalankan perintah ini
      rethrow; // jalankan perintah ini
    } catch (_) { // tangkap pesan gagalnya kalau error
      throw ApiException( // jalankan perintah ini
        'Tidak dapat terhubung ke server XAMPP ($_baseUrl). Pastikan Apache & MySQL aktif.', // teks yang dikirim atau ditampilkan
      );
    }
  }

  // Healthcheck
  Future<Map<String, dynamic>> checkHealth() => // proses yang menunggu hasil dari server atau perangkat
      _useSupabase ? _sb.checkHealth() : _get('index.php'); // jalankan perintah ini

  // Auth
  Future<({String token, AppUser user})> login({ // proses yang menunggu hasil dari server atau perangkat
    required String email, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    String? expectedRole, // jalankan perintah ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      final res = await _sb.login( // siapkan variabel res
        email: email, // isi nilai untuk email
        password: password, // isi nilai untuk password
        expectedRole: expectedRole, // isi nilai untuk expectedRole
      );
      authToken = res.token; // jalankan perintah ini
      return res; // kirim hasil baliknya
    }
    final res = await _post('auth.php?action=login', { // siapkan variabel res
      'email': email, // teks yang dikirim atau ditampilkan
      'password': password, // teks yang dikirim atau ditampilkan
      'expected_role': ?expectedRole, // teks yang dikirim atau ditampilkan
    });
    final token = res['token'] as String; // siapkan variabel token
    authToken = token; // jalankan perintah ini
    return ( // kirim hasil baliknya
      token: token, // isi nilai untuk token
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>), // isi nilai untuk user
    );
  }

  Future<({String token, AppUser user})> register({ // proses yang menunggu hasil dari server atau perangkat
    required String nama, // data wajib yang diterima bagian ini
    required String email, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    required String noHp, // data wajib yang diterima bagian ini
    String? alamat, // jalankan perintah ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      final res = await _sb.register( // siapkan variabel res
        nama: nama, // isi nilai untuk nama
        email: email, // isi nilai untuk email
        password: password, // isi nilai untuk password
        noHp: noHp, // isi nilai untuk noHp
        alamat: alamat, // isi nilai untuk alamat
      );
      authToken = res.token; // jalankan perintah ini
      return res; // kirim hasil baliknya
    }
    final res = await _post('auth.php?action=register', { // siapkan variabel res
      'nama': nama, // teks yang dikirim atau ditampilkan
      'email': email, // teks yang dikirim atau ditampilkan
      'password': password, // teks yang dikirim atau ditampilkan
      'no_hp': noHp, // teks yang dikirim atau ditampilkan
      'alamat': ?alamat, // teks yang dikirim atau ditampilkan
    });
    final token = res['token'] as String; // siapkan variabel token
    authToken = token; // jalankan perintah ini
    return ( // kirim hasil baliknya
      token: token, // isi nilai untuk token
      user: AppUser.fromJson(res['user'] as Map<String, dynamic>), // isi nilai untuk user
    );
  }

  Future<AppUser> fetchMe() async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.fetchMe(authToken); // cek kondisi sebelum lanjut
    final res = await _get('auth.php?action=me'); // siapkan variabel res
    return AppUser.fromJson(res['user'] as Map<String, dynamic>); // kirim hasil baliknya
  }

  Future<AppUser> updateProfile({ // proses yang menunggu hasil dari server atau perangkat
    required String nama, // data wajib yang diterima bagian ini
    required String noHp, // data wajib yang diterima bagian ini
    required String alamat, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.updateProfile( // kirim hasil baliknya
        authToken: authToken, // isi nilai untuk authToken
        nama: nama, // isi nilai untuk nama
        noHp: noHp, // isi nilai untuk noHp
        alamat: alamat, // isi nilai untuk alamat
      );
    }
    final res = await _post('auth.php?action=update_profile', { // siapkan variabel res
      'nama': nama, // teks yang dikirim atau ditampilkan
      'no_hp': noHp, // teks yang dikirim atau ditampilkan
      'alamat': alamat, // teks yang dikirim atau ditampilkan
    });
    return AppUser.fromJson(res['user'] as Map<String, dynamic>); // kirim hasil baliknya
  }

  Future<void> changePassword({ // proses yang menunggu hasil dari server atau perangkat
    required String currentPassword, // data wajib yang diterima bagian ini
    required String newPassword, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.changePassword( // kirim hasil baliknya
        authToken: authToken, // isi nilai untuk authToken
        currentPassword: currentPassword, // isi nilai untuk currentPassword
        newPassword: newPassword, // isi nilai untuk newPassword
      );
    }
    await _post('auth.php?action=change_password', { // tunggu sampai prosesnya selesai
      'current_password': currentPassword, // teks yang dikirim atau ditampilkan
      'new_password': newPassword, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> logout() async { // proses yang menunggu hasil dari server atau perangkat
    if (!_useSupabase) { // cek kondisi sebelum lanjut
      try { // coba jalankan proses berikut
        await _post('auth.php?action=logout', {}); // tunggu sampai prosesnya selesai
      } catch (_) {} // tangkap pesan gagalnya kalau error
    }
    authToken = null; // jalankan perintah ini
  }

  // Katalog & Master Data
  Future< // proses yang menunggu hasil dari server atau perangkat
      ({
        List<KategoriAlat> kategori, // jalankan perintah ini
        List<CatalogItem> alat, // jalankan perintah ini
        List<CatalogItem> paket, // jalankan perintah ini
      })> fetchKatalog() async { // jalankan perintah ini
    if (_useSupabase) return _sb.fetchKatalog(); // cek kondisi sebelum lanjut
    final res = await _get('katalog.php'); // siapkan variabel res
    final kategori = (res['kategori'] as List<dynamic>? ?? []) // siapkan variabel kategori
        .map((e) => KategoriAlat.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    final alat = (res['alat'] as List<dynamic>? ?? []) // siapkan variabel alat
        .map((e) => CatalogItem.fromAlatJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    final paket = (res['paket'] as List<dynamic>? ?? []) // siapkan variabel paket
        .map((e) => CatalogItem.fromPaketJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    return (kategori: kategori, alat: alat, paket: paket); // kirim hasil baliknya
  }

  Future<void> saveAlat({ // proses yang menunggu hasil dari server atau perangkat
    int? idAlat, // jalankan perintah ini
    required int idKategori, // data wajib yang diterima bagian ini
    required String namaAlat, // data wajib yang diterima bagian ini
    required int hargaSewa, // data wajib yang diterima bagian ini
    required int stok, // data wajib yang diterima bagian ini
    required String deskripsi, // data wajib yang diterima bagian ini
    String? gambar, // jalankan perintah ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.saveAlat( // kirim hasil baliknya
        idAlat: idAlat, // isi nilai untuk idAlat
        idKategori: idKategori, // isi nilai untuk idKategori
        namaAlat: namaAlat, // isi nilai untuk namaAlat
        hargaSewa: hargaSewa, // isi nilai untuk hargaSewa
        stok: stok, // isi nilai untuk stok
        deskripsi: deskripsi, // isi nilai untuk deskripsi
        gambar: gambar, // isi nilai untuk gambar
      );
    }
    await _post('katalog.php?action=save_alat', { // tunggu sampai prosesnya selesai
      'id_alat': ?idAlat, // teks yang dikirim atau ditampilkan
      'id_kategori': idKategori, // teks yang dikirim atau ditampilkan
      'nama_alat': namaAlat, // teks yang dikirim atau ditampilkan
      'harga_sewa': hargaSewa, // teks yang dikirim atau ditampilkan
      'stok': stok, // teks yang dikirim atau ditampilkan
      'deskripsi': deskripsi, // teks yang dikirim atau ditampilkan
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // cek kalau datanya sudah ada
    });
  }

  Future<void> deleteAlat(int idAlat) async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.deleteAlat(idAlat); // cek kondisi sebelum lanjut
    await _post('katalog.php?action=delete_alat', {'id_alat': idAlat}); // tunggu sampai prosesnya selesai
  }

  Future<void> savePaket({ // proses yang menunggu hasil dari server atau perangkat
    int? idPaket, // jalankan perintah ini
    int? idKategori, // jalankan perintah ini
    required String namaPaket, // data wajib yang diterima bagian ini
    required int durasiHari, // data wajib yang diterima bagian ini
    required int hargaPaket, // data wajib yang diterima bagian ini
    required String deskripsi, // data wajib yang diterima bagian ini
    String? gambar, // jalankan perintah ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.savePaket( // kirim hasil baliknya
        idPaket: idPaket, // isi nilai untuk idPaket
        idKategori: idKategori, // isi nilai untuk idKategori
        namaPaket: namaPaket, // isi nilai untuk namaPaket
        durasiHari: durasiHari, // isi nilai untuk durasiHari
        hargaPaket: hargaPaket, // isi nilai untuk hargaPaket
        deskripsi: deskripsi, // isi nilai untuk deskripsi
        gambar: gambar, // isi nilai untuk gambar
      );
    }
    await _post('katalog.php?action=save_paket', { // tunggu sampai prosesnya selesai
      'id_paket': ?idPaket, // teks yang dikirim atau ditampilkan
      'id_kategori': ?idKategori, // teks yang dikirim atau ditampilkan
      'nama_paket': namaPaket, // teks yang dikirim atau ditampilkan
      'durasi_hari': durasiHari, // teks yang dikirim atau ditampilkan
      'harga_paket': hargaPaket, // teks yang dikirim atau ditampilkan
      'deskripsi': deskripsi, // teks yang dikirim atau ditampilkan
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // cek kalau datanya sudah ada
    });
  }

  Future<void> deletePaket(int idPaket) async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.deletePaket(idPaket); // cek kondisi sebelum lanjut
    await _post('katalog.php?action=delete_paket', {'id_paket': idPaket}); // tunggu sampai prosesnya selesai
  }

  // Transaksi Sewa, Bukti Bayar & Riwayat Kondisi
  Future<List<RentalTransaction>> fetchTransaksi() async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.fetchTransaksi(authToken); // cek kondisi sebelum lanjut
    final res = await _get('transaksi.php'); // siapkan variabel res
    return (res['transaksi'] as List<dynamic>? ?? []) // kirim hasil baliknya
        .map((e) => RentalTransaction.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
  }

  Future<RentalTransaction> createTransaksi({ // proses yang menunggu hasil dari server atau perangkat
    required String tanggalSewaIso, // data wajib yang diterima bagian ini
    required int durasiHari, // data wajib yang diterima bagian ini
    required String noHpPenyewa, // data wajib yang diterima bagian ini
    required String alamatPengiriman, // data wajib yang diterima bagian ini
    required List<Map<String, dynamic>> items, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.createTransaksi( // kirim hasil baliknya
        authToken: authToken, // isi nilai untuk authToken
        tanggalSewaIso: tanggalSewaIso, // isi nilai untuk tanggalSewaIso
        durasiHari: durasiHari, // isi nilai untuk durasiHari
        noHpPenyewa: noHpPenyewa, // isi nilai untuk noHpPenyewa
        alamatPengiriman: alamatPengiriman, // isi nilai untuk alamatPengiriman
        items: items, // isi nilai untuk items
      );
    }
    final res = await _post('transaksi.php?action=create', { // siapkan variabel res
      'tanggal_sewa': tanggalSewaIso, // teks yang dikirim atau ditampilkan
      'durasi_hari': durasiHari, // teks yang dikirim atau ditampilkan
      'no_hp_penyewa': noHpPenyewa, // teks yang dikirim atau ditampilkan
      'alamat_pengiriman': alamatPengiriman, // teks yang dikirim atau ditampilkan
      'items': items, // teks yang dikirim atau ditampilkan
    });
    return RentalTransaction.fromJson( // kirim hasil baliknya
      res['transaksi'] as Map<String, dynamic>, // jalankan perintah ini
    );
  }

  Future<void> uploadBuktiPembayaran({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.uploadBuktiPembayaran( // kirim hasil baliknya
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        metodeBayar: metodeBayar, // isi nilai untuk metodeBayar
        buktiBase64: buktiBase64, // isi nilai untuk buktiBase64
      );
    }
    await _post('transaksi.php?action=upload_bukti', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'metode_bayar': metodeBayar, // teks yang dikirim atau ditampilkan
      'bukti_bayar': buktiBase64, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> verifikasiPembayaran({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String keputusan, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.verifikasiPembayaran( // kirim hasil baliknya
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        keputusan: keputusan, // isi nilai untuk keputusan
      );
    }
    await _post('transaksi.php?action=verifikasi_pembayaran', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'keputusan': keputusan, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> uploadBuktiDenda({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.uploadBuktiDenda( // kirim hasil baliknya
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        metodeBayar: metodeBayar, // isi nilai untuk metodeBayar
        buktiBase64: buktiBase64, // isi nilai untuk buktiBase64
      );
    }
    await _post('transaksi.php?action=upload_bukti_denda', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'metode_bayar': metodeBayar, // teks yang dikirim atau ditampilkan
      'bukti_denda': buktiBase64, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> verifikasiDenda({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String keputusan, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.verifikasiDenda( // kirim hasil baliknya
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        keputusan: keputusan, // isi nilai untuk keputusan
      );
    }
    await _post('transaksi.php?action=verifikasi_denda', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'keputusan': keputusan, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> updateKondisiAlat({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String statusKondisi, // data wajib yang diterima bagian ini
    required String catatan, // data wajib yang diterima bagian ini
    required String fotoBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.updateKondisiAlat( // kirim hasil baliknya
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        statusKondisi: statusKondisi, // isi nilai untuk statusKondisi
        catatan: catatan, // isi nilai untuk catatan
        fotoBase64: fotoBase64, // isi nilai untuk fotoBase64
      );
    }
    await _post('transaksi.php?action=update_kondisi', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'status_kondisi': statusKondisi, // teks yang dikirim atau ditampilkan
      'catatan': catatan, // teks yang dikirim atau ditampilkan
      'foto_kondisi': fotoBase64, // teks yang dikirim atau ditampilkan
    });
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.cancelTransaksi(idTransaksi); // cek kondisi sebelum lanjut
    await _post('transaksi.php?action=cancel', { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
    });
  }

  Future<LaporanPendapatan> fetchLaporan() async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.fetchLaporan(); // cek kondisi sebelum lanjut
    final res = await _get('transaksi.php?action=laporan'); // siapkan variabel res
    return LaporanPendapatan.fromJson( // kirim hasil baliknya
      res['laporan'] as Map<String, dynamic>, // jalankan perintah ini
    );
  }

  // Chat Konsultasi (`pesan_chat`) & Unreplied Count Badge
  Future<int> fetchUnrepliedChatCount() async { // proses yang menunggu hasil dari server atau perangkat
    if (_useSupabase) return _sb.fetchUnrepliedChatCount(authToken); // cek kondisi sebelum lanjut
    final res = await _get('chat.php?action=unread_count'); // siapkan variabel res
    return (res['unreplied_count'] as num?)?.toInt() ?? 0; // kirim hasil baliknya
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})> // proses yang menunggu hasil dari server atau perangkat
      fetchChatThreads() async { // jalankan perintah ini
    if (_useSupabase) return _sb.fetchChatThreads(authToken); // cek kondisi sebelum lanjut
    final res = await _get('chat.php?action=threads'); // siapkan variabel res
    final threads = (res['threads'] as List<dynamic>? ?? []) // siapkan variabel threads
        .map((e) => ChatThreadSummary.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    final total = (res['unreplied_count'] as num?)?.toInt() ?? // siapkan variabel total
        threads.fold<int>(0, (acc, t) => acc + t.unrepliedCount); // jalankan perintah ini
    return (unrepliedTotal: total, threads: threads); // kirim hasil baliknya
  }

  Future< // proses yang menunggu hasil dari server atau perangkat
      ({
        int unrepliedTotal, // jalankan perintah ini
        AppUser? partner, // jalankan perintah ini
        List<ChatMessage> messages, // jalankan perintah ini
      })> fetchChatMessages({int? partnerId}) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.fetchChatMessages( // kirim hasil baliknya
        authToken: authToken, // isi nilai untuk authToken
        partnerId: partnerId, // isi nilai untuk partnerId
      );
    }
    final query = partnerId != null && partnerId > 0 // siapkan variabel query
        ? 'chat.php?partner_id=$partnerId' // jalankan perintah ini
        : 'chat.php'; // jalankan perintah ini
    final res = await _get(query); // siapkan variabel res
    final partnerJson = res['partner'] as Map<String, dynamic>?; // siapkan variabel partnerJson
    final msgs = (res['messages'] as List<dynamic>? ?? []) // siapkan variabel msgs
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    return ( // kirim hasil baliknya
      unrepliedTotal: (res['unreplied_count'] as num?)?.toInt() ?? 0, // isi nilai untuk unrepliedTotal
      partner: partnerJson != null ? AppUser.fromJson(partnerJson) : null, // isi nilai untuk partner
      messages: msgs, // isi nilai untuk messages
    );
  }

  Future<void> sendChatMessage({ // proses yang menunggu hasil dari server atau perangkat
    required String pesan, // data wajib yang diterima bagian ini
    int? idPenerima, // jalankan perintah ini
  }) async { // jalankan perintah ini
    if (_useSupabase) { // cek kondisi sebelum lanjut
      return _sb.sendChatMessage( // kirim hasil baliknya
        authToken: authToken, // isi nilai untuk authToken
        pesan: pesan, // isi nilai untuk pesan
        idPenerima: idPenerima, // isi nilai untuk idPenerima
      );
    }
    await _post('chat.php', { // tunggu sampai prosesnya selesai
      'pesan': pesan, // teks yang dikirim atau ditampilkan
      'id_penerima': ?idPenerima, // teks yang dikirim atau ditampilkan
    });
  }
}
