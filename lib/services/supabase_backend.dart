import 'dart:convert'; // ambil modul dart:convert
import 'dart:math'; // ambil modul dart:math

import 'package:http/http.dart' as http; // ambil modul http.dart

import '../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import 'tanisewa_api.dart'; // ambil modul tanisewa_api.dart

/// Adapter that maps TaniSewa's API operations directly to Supabase PostgREST.
class SupabaseBackend { // cetakan data SupabaseBackend
  static const String defaultUrl = 'https://fpvvotrtjhwcumfrbhmq.supabase.co'; // jalankan perintah ini
  static const String anonKey = 'sb_publishable_LKNlRw2H3Gx1kS7PWCB39A_XwcWZGtu'; // jalankan perintah ini

  final String baseUrl; // siapkan variabel data
  final http.Client httpClient; // siapkan variabel data

  SupabaseBackend({required this.baseUrl, required this.httpClient}); // data wajib yang diterima bagian ini

  static bool isSupabaseUrl(String url) => // jalankan perintah ini
      url.toLowerCase().contains('.supabase.co'); // jalankan perintah ini

  Map<String, String> _headers({bool preferRepresentation = false}) => { // jalankan perintah ini
        'apikey': anonKey, // teks yang dikirim atau ditampilkan
        'Content-Type': 'application/json; charset=utf-8', // teks yang dikirim atau ditampilkan
        'Accept': 'application/json', // teks yang dikirim atau ditampilkan
        if (preferRepresentation) 'Prefer': 'return=representation', // cek kondisi sebelum lanjut
      };

  int? _userIdFromToken(String? token) { // jalankan perintah ini
    if (token == null || !token.startsWith('sb-u-')) return null; // cek kalau datanya belum ada
    return int.tryParse(token.substring(5)); // kirim hasil baliknya
  }

  Future<dynamic> _request( // proses yang menunggu hasil dari server atau perangkat
    String method, // jalankan perintah ini
    String pathAndQuery, { // jalankan perintah ini
    Object? body, // jalankan perintah ini
    bool preferRepresentation = false, // jalankan perintah ini
  }) async { // jalankan perintah ini
    final uri = Uri.parse('$baseUrl/rest/v1/$pathAndQuery'); // siapkan variabel uri
    late http.Response resp; // jalankan perintah ini
    final headers = _headers(preferRepresentation: preferRepresentation); // siapkan variabel headers
    try { // coba jalankan proses berikut
      switch (method) { // pilih jalur sesuai nilainya
        case 'GET': // kalau nilainya cocok dengan ini
          resp = await httpClient // jalankan perintah ini
              .get(uri, headers: headers) // isi nilai untuk .get(uri, headers
              .timeout(const Duration(seconds: 15)); // jalankan perintah ini
          break; // jalankan perintah ini
        case 'POST': // kalau nilainya cocok dengan ini
          resp = await httpClient // jalankan perintah ini
              .post(uri, headers: headers, body: jsonEncode(body)) // isi nilai untuk .post(uri, headers
              .timeout(const Duration(seconds: 25)); // jalankan perintah ini
          break; // jalankan perintah ini
        case 'PATCH': // kalau nilainya cocok dengan ini
          resp = await httpClient // jalankan perintah ini
              .patch(uri, headers: headers, body: jsonEncode(body)) // isi nilai untuk .patch(uri, headers
              .timeout(const Duration(seconds: 25)); // jalankan perintah ini
          break; // jalankan perintah ini
        case 'DELETE': // kalau nilainya cocok dengan ini
          resp = await httpClient // jalankan perintah ini
              .delete(uri, headers: headers) // isi nilai untuk .delete(uri, headers
              .timeout(const Duration(seconds: 15)); // jalankan perintah ini
          break; // jalankan perintah ini
        default: // pilihan bawaan kalau gak ada yang cocok
          throw ApiException('Metode HTTP tidak didukung: $method'); // jalankan perintah ini
      }
    } catch (e) { // tangkap pesan gagalnya kalau error
      throw ApiException('Tidak dapat terhubung ke Supabase ($baseUrl): $e'); // jalankan perintah ini
    }

    final raw = utf8.decode(resp.bodyBytes).trim(); // siapkan variabel raw
    dynamic decoded; // jalankan perintah ini
    if (raw.isNotEmpty) { // cek kondisi sebelum lanjut
      try { // coba jalankan proses berikut
        decoded = jsonDecode(raw); // jalankan perintah ini
      } catch (_) { // tangkap pesan gagalnya kalau error
        decoded = raw; // jalankan perintah ini
      }
    }

    if (resp.statusCode >= 400) { // cek kondisi sebelum lanjut
      final msg = (decoded is Map && decoded['message'] != null) // siapkan variabel msg
          ? decoded['message'].toString() // jalankan perintah ini
          : 'Permintaan Supabase gagal (HTTP ${resp.statusCode}).'; // jalankan perintah ini
      throw ApiException(msg, statusCode: resp.statusCode); // jalankan perintah ini
    }
    return decoded; // kirim hasil baliknya
  }

  Future<List<Map<String, dynamic>>> _getList(String pathAndQuery) async { // proses yang menunggu hasil dari server atau perangkat
    final res = await _request('GET', pathAndQuery); // siapkan variabel res
    if (res is List) { // cek kondisi sebelum lanjut
      return res.cast<Map<String, dynamic>>(); // kirim hasil baliknya
    }
    return const []; // kirim hasil baliknya
  }

  Future<Map<String, dynamic>> checkHealth() async { // proses yang menunggu hasil dari server atau perangkat
    await _getList('kategori_alat?select=id_kategori&limit=1'); // tunggu sampai prosesnya selesai
    return { // kirim hasil baliknya
      'ok': true, // teks yang dikirim atau ditampilkan
      'service': 'TaniSewa Cloud (Supabase PostgreSQL)', // teks yang dikirim atau ditampilkan
      'database': 'supabase', // teks yang dikirim atau ditampilkan
    };
  }

  Future<Map<String, dynamic>> _requireUser(String? authToken) async { // proses yang menunggu hasil dari server atau perangkat
    final uid = _userIdFromToken(authToken); // siapkan variabel uid
    if (uid == null) { // cek kalau datanya belum ada
      throw const ApiException('Sesi login tidak valid. Silakan masuk ulang.'); // jalankan perintah ini
    }
    final rows = await _getList('users?id_user=eq.$uid&limit=1'); // siapkan variabel rows
    if (rows.isEmpty) { // cek kalau isiannya masih kosong
      throw const ApiException('Akun pengguna tidak ditemukan.'); // jalankan perintah ini
    }
    return rows.first; // kirim hasil baliknya
  }

  Future<({String token, AppUser user})> login({ // proses yang menunggu hasil dari server atau perangkat
    required String email, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    String? expectedRole, // jalankan perintah ini
  }) async { // jalankan perintah ini
    final encEmail = Uri.encodeQueryComponent(email.trim().toLowerCase()); // siapkan variabel encEmail
    final rows = await _getList('users?email=ilike.$encEmail&limit=1'); // siapkan variabel rows
    if (rows.isEmpty) { // cek kalau isiannya masih kosong
      throw const ApiException('Email belum terdaftar.'); // jalankan perintah ini
    }
    final u = rows.first; // siapkan variabel u
    if ((u['password'] as String?) != password) { // cek kondisi sebelum lanjut
      throw const ApiException('Password salah.'); // jalankan perintah ini
    }
    if (expectedRole != null && // cek kalau datanya sudah ada
        expectedRole.isNotEmpty && // jalankan perintah ini
        u['role'] != expectedRole) { // jalankan perintah ini
      throw ApiException( // jalankan perintah ini
        'Akun ini terdaftar sebagai ${u['role']}, bukan $expectedRole.', // teks yang dikirim atau ditampilkan
      );
    }
    final token = 'sb-u-${u['id_user']}'; // siapkan variabel token
    return (token: token, user: AppUser.fromJson(u)); // kirim hasil baliknya
  }

  Future<({String token, AppUser user})> register({ // proses yang menunggu hasil dari server atau perangkat
    required String nama, // data wajib yang diterima bagian ini
    required String email, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    required String noHp, // data wajib yang diterima bagian ini
    String? alamat, // jalankan perintah ini
  }) async { // jalankan perintah ini
    final cleanEmail = email.trim().toLowerCase(); // siapkan variabel cleanEmail
    final existing = await _getList( // siapkan variabel existing
      'users?email=ilike.${Uri.encodeQueryComponent(cleanEmail)}&select=id_user&limit=1', // teks yang dikirim atau ditampilkan
    );
    if (existing.isNotEmpty) { // cek kondisi sebelum lanjut
      throw const ApiException('Email sudah terdaftar. Silakan masuk.'); // jalankan perintah ini
    }
    final inserted = await _request( // siapkan variabel inserted
      'POST', // teks yang dikirim atau ditampilkan
      'users', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'nama': nama.trim(), // teks yang dikirim atau ditampilkan
        'email': cleanEmail, // teks yang dikirim atau ditampilkan
        'password': password, // teks yang dikirim atau ditampilkan
        'role': 'penyewa', // teks yang dikirim atau ditampilkan
        'no_hp': noHp.trim(), // teks yang dikirim atau ditampilkan
        'alamat': (alamat ?? '').trim(), // teks yang dikirim atau ditampilkan
      },
      preferRepresentation: true, // isi nilai untuk preferRepresentation
    ) as List<dynamic>; // jalankan perintah ini
    final u = inserted.first as Map<String, dynamic>; // siapkan variabel u
    final token = 'sb-u-${u['id_user']}'; // siapkan variabel token
    return (token: token, user: AppUser.fromJson(u)); // kirim hasil baliknya
  }

  Future<AppUser> fetchMe(String? authToken) async { // proses yang menunggu hasil dari server atau perangkat
    final u = await _requireUser(authToken); // siapkan variabel u
    return AppUser.fromJson(u); // kirim hasil baliknya
  }

  Future<AppUser> updateProfile({ // proses yang menunggu hasil dari server atau perangkat
    required String? authToken, // data wajib yang diterima bagian ini
    required String nama, // data wajib yang diterima bagian ini
    required String noHp, // data wajib yang diterima bagian ini
    required String alamat, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final u = await _requireUser(authToken); // siapkan variabel u
    final updated = await _request( // siapkan variabel updated
      'PATCH', // teks yang dikirim atau ditampilkan
      'users?id_user=eq.${u['id_user']}', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'nama': nama.trim(), // teks yang dikirim atau ditampilkan
        'no_hp': noHp.trim(), // teks yang dikirim atau ditampilkan
        'alamat': alamat.trim(), // teks yang dikirim atau ditampilkan
      },
      preferRepresentation: true, // isi nilai untuk preferRepresentation
    ) as List<dynamic>; // jalankan perintah ini
    return AppUser.fromJson(updated.first as Map<String, dynamic>); // kirim hasil baliknya
  }

  Future<void> changePassword({ // proses yang menunggu hasil dari server atau perangkat
    required String? authToken, // data wajib yang diterima bagian ini
    required String currentPassword, // data wajib yang diterima bagian ini
    required String newPassword, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final u = await _requireUser(authToken); // siapkan variabel u
    if ((u['password'] as String?) != currentPassword) { // cek kondisi sebelum lanjut
      throw const ApiException('Password saat ini tidak sesuai.'); // jalankan perintah ini
    }
    await _request( // tunggu sampai prosesnya selesai
      'PATCH', // teks yang dikirim atau ditampilkan
      'users?id_user=eq.${u['id_user']}', // teks yang dikirim atau ditampilkan
      body: {'password': newPassword}, // isi nilai untuk body
    );
  }

  Future< // proses yang menunggu hasil dari server atau perangkat
      ({
        List<KategoriAlat> kategori, // jalankan perintah ini
        List<CatalogItem> alat, // jalankan perintah ini
        List<CatalogItem> paket, // jalankan perintah ini
      })> fetchKatalog() async { // jalankan perintah ini
    final katRows = await _getList('kategori_alat?order=id_kategori.asc'); // siapkan variabel katRows
    final alatRows = await _getList('alat?order=id_alat.asc'); // siapkan variabel alatRows
    final paketRows = await _getList('paket_sewa?order=id_paket.asc'); // siapkan variabel paketRows

    final katNames = <int, String>{}; // siapkan variabel katNames
    final kategori = <KategoriAlat>[]; // siapkan variabel kategori
    for (final k in katRows) { // ulang untuk semua data di daftar
      final item = KategoriAlat.fromJson(k); // siapkan variabel item
      katNames[item.idKategori] = item.namaKategori; // jalankan perintah ini
      kategori.add(item); // jalankan perintah ini
    }

    final alat = alatRows.map((a) { // siapkan variabel alat
      final m = Map<String, dynamic>.from(a); // siapkan variabel m
      m['nama_kategori'] = katNames[(a['id_kategori'] as num?)?.toInt()] ?? ''; // jalankan perintah ini
      return CatalogItem.fromAlatJson(m); // kirim hasil baliknya
    }).toList(); // jalankan perintah ini

    final paket = paketRows.map((p) { // siapkan variabel paket
      final m = Map<String, dynamic>.from(p); // siapkan variabel m
      m['nama_kategori'] = katNames[(p['id_kategori'] as num?)?.toInt()] ?? ''; // jalankan perintah ini
      return CatalogItem.fromPaketJson(m); // kirim hasil baliknya
    }).toList(); // jalankan perintah ini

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
    final payload = <String, dynamic>{ // siapkan variabel payload
      'id_kategori': idKategori, // teks yang dikirim atau ditampilkan
      'nama_alat': namaAlat, // teks yang dikirim atau ditampilkan
      'harga_sewa': hargaSewa, // teks yang dikirim atau ditampilkan
      'stok': stok, // teks yang dikirim atau ditampilkan
      'deskripsi': deskripsi, // teks yang dikirim atau ditampilkan
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // cek kalau datanya sudah ada
    };
    if (idAlat != null && idAlat > 0) { // cek kalau datanya sudah ada
      await _request('PATCH', 'alat?id_alat=eq.$idAlat', body: payload); // tunggu sampai prosesnya selesai
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      await _request('POST', 'alat', body: payload); // tunggu sampai prosesnya selesai
    }
  }

  Future<void> deleteAlat(int idAlat) async { // proses yang menunggu hasil dari server atau perangkat
    await _request('DELETE', 'alat?id_alat=eq.$idAlat'); // tunggu sampai prosesnya selesai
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
    final payload = <String, dynamic>{ // siapkan variabel payload
      'id_kategori': idKategori, // teks yang dikirim atau ditampilkan
      'nama_paket': namaPaket, // teks yang dikirim atau ditampilkan
      'durasi_hari': durasiHari, // teks yang dikirim atau ditampilkan
      'harga_paket': hargaPaket, // teks yang dikirim atau ditampilkan
      'deskripsi': deskripsi, // teks yang dikirim atau ditampilkan
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // cek kalau datanya sudah ada
    };
    if (idPaket != null && idPaket > 0) { // cek kalau datanya sudah ada
      await _request('PATCH', 'paket_sewa?id_paket=eq.$idPaket', body: payload); // tunggu sampai prosesnya selesai
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      await _request('POST', 'paket_sewa', body: payload); // tunggu sampai prosesnya selesai
    }
  }

  Future<void> deletePaket(int idPaket) async { // proses yang menunggu hasil dari server atau perangkat
    await _request('DELETE', 'paket_sewa?id_paket=eq.$idPaket'); // tunggu sampai prosesnya selesai
  }

  Future<List<RentalTransaction>> _hydrateTransactions( // proses yang menunggu hasil dari server atau perangkat
    List<Map<String, dynamic>> txRows, // jalankan perintah ini
  ) async { // jalankan perintah ini
    if (txRows.isEmpty) return const []; // cek kalau isiannya masih kosong
    final users = await _getList('users?select=id_user,nama,email,no_hp,alamat'); // siapkan variabel users
    final alatRows = // siapkan variabel alatRows
        await _getList('alat?select=id_alat,nama_alat,harga_sewa,gambar'); // tunggu sampai prosesnya selesai
    final paketRows = // siapkan variabel paketRows
        await _getList('paket_sewa?select=id_paket,nama_paket,harga_paket,gambar'); // tunggu sampai prosesnya selesai
    final detRows = await _getList('detail_transaksi?order=id_detail.asc'); // siapkan variabel detRows
    final kondRows = await _getList('riwayat_kondisi?order=id_riwayat.asc'); // siapkan variabel kondRows

    final userById = { // siapkan variabel userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // ulang untuk semua data di daftar
    };
    final alatById = { // siapkan variabel alatById
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a, // ulang untuk semua data di daftar
    };
    final paketById = { // siapkan variabel paketById
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p, // ulang untuk semua data di daftar
    };

    final detailsByTx = <int, List<Map<String, dynamic>>>{}; // siapkan variabel detailsByTx
    for (final d in detRows) { // ulang untuk semua data di daftar
      final txId = (d['id_transaksi'] as num).toInt(); // siapkan variabel txId
      final idAlat = (d['id_alat'] as num?)?.toInt(); // siapkan variabel idAlat
      final idPaket = (d['id_paket'] as num?)?.toInt(); // siapkan variabel idPaket
      final a = idAlat != null ? alatById[idAlat] : null; // siapkan variabel a
      final p = idPaket != null ? paketById[idPaket] : null; // siapkan variabel p
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1; // siapkan variabel qty
      final sub = (d['subtotal'] as num?)?.toDouble() ?? 0; // siapkan variabel sub
      final unit = a != null // siapkan variabel unit
          ? (a['harga_sewa'] as num?)?.toDouble() ?? 0 // jalankan perintah ini
          : (p != null // isi nilai untuk 
              ? (p['harga_paket'] as num?)?.toDouble() ?? 0 // jalankan perintah ini
              : (sub / max(1, qty))); // jalankan perintah ini
      detailsByTx.putIfAbsent(txId, () => []).add({ // jalankan perintah ini
        'id_detail': d['id_detail'], // teks yang dikirim atau ditampilkan
        'id_alat': idAlat, // teks yang dikirim atau ditampilkan
        'id_paket': idPaket, // teks yang dikirim atau ditampilkan
        'nama_item': a?['nama_alat'] ?? p?['nama_paket'] ?? 'Item Sewa', // teks yang dikirim atau ditampilkan
        'gambar_item': a?['gambar'] ?? p?['gambar'] ?? '', // teks yang dikirim atau ditampilkan
        'harga_satuan': unit, // teks yang dikirim atau ditampilkan
        'jumlah': qty, // teks yang dikirim atau ditampilkan
        'subtotal': sub, // teks yang dikirim atau ditampilkan
      });
    }

    final kondByTx = <int, List<Map<String, dynamic>>>{}; // siapkan variabel kondByTx
    for (final k in kondRows) { // ulang untuk semua data di daftar
      final txId = (k['id_transaksi'] as num).toInt(); // siapkan variabel txId
      kondByTx.putIfAbsent(txId, () => []).add(k); // jalankan perintah ini
    }

    return txRows.map((r) { // kirim hasil baliknya
      final txId = (r['id_transaksi'] as num).toInt(); // siapkan variabel txId
      final u = userById[(r['id_user'] as num).toInt()]; // siapkan variabel u
      return RentalTransaction.fromJson({ // kirim hasil baliknya
        'id_transaksi': txId, // teks yang dikirim atau ditampilkan
        'id_user': r['id_user'], // teks yang dikirim atau ditampilkan
        'nama_penyewa': u?['nama'] ?? 'Penyewa', // teks yang dikirim atau ditampilkan
        'email_penyewa': u?['email'] ?? '', // teks yang dikirim atau ditampilkan
        'tanggal_sewa': r['tanggal_sewa'], // teks yang dikirim atau ditampilkan
        'durasi_hari': r['durasi_hari'], // teks yang dikirim atau ditampilkan
        'total_harga': r['total_harga'], // teks yang dikirim atau ditampilkan
        'status': r['status'], // teks yang dikirim atau ditampilkan
        'metode_bayar': r['metode_bayar'] ?? '', // teks yang dikirim atau ditampilkan
        'bukti_bayar': r['bukti_bayar'], // teks yang dikirim atau ditampilkan
        'denda_nominal': r['denda_nominal'] ?? 0, // teks yang dikirim atau ditampilkan
        'bukti_denda': r['bukti_denda'], // teks yang dikirim atau ditampilkan
        'no_hp_penyewa': r['no_hp_penyewa'] ?? u?['no_hp'] ?? '-', // teks yang dikirim atau ditampilkan
        'alamat_pengiriman': r['alamat_pengiriman'] ?? u?['alamat'] ?? '-', // teks yang dikirim atau ditampilkan
        'waktu_bayar': r['waktu_bayar'], // teks yang dikirim atau ditampilkan
        'created_at': r['created_at'], // teks yang dikirim atau ditampilkan
        'details': detailsByTx[txId] ?? [], // teks yang dikirim atau ditampilkan
        'riwayat_kondisi': kondByTx[txId] ?? [], // teks yang dikirim atau ditampilkan
      });
    }).toList(); // jalankan perintah ini
  }

  Future<List<RentalTransaction>> fetchTransaksi(String? authToken) async { // proses yang menunggu hasil dari server atau perangkat
    final user = await _requireUser(authToken); // siapkan variabel user
    final query = user['role'] == 'admin' // siapkan variabel query
        ? 'transaksi_sewa?order=id_transaksi.desc' // jalankan perintah ini
        : 'transaksi_sewa?id_user=eq.${user['id_user']}&order=id_transaksi.desc'; // jalankan perintah ini
    final rows = await _getList(query); // siapkan variabel rows
    return _hydrateTransactions(rows); // kirim hasil baliknya
  }

  Future<RentalTransaction> createTransaksi({ // proses yang menunggu hasil dari server atau perangkat
    required String? authToken, // data wajib yang diterima bagian ini
    required String tanggalSewaIso, // data wajib yang diterima bagian ini
    required int durasiHari, // data wajib yang diterima bagian ini
    required String noHpPenyewa, // data wajib yang diterima bagian ini
    required String alamatPengiriman, // data wajib yang diterima bagian ini
    required List<Map<String, dynamic>> items, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final user = await _requireUser(authToken); // siapkan variabel user
    final alatRows = await _getList('alat'); // siapkan variabel alatRows
    final paketRows = await _getList('paket_sewa'); // siapkan variabel paketRows
    final alatById = { // siapkan variabel alatById
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a, // ulang untuk semua data di daftar
    };
    final paketById = { // siapkan variabel paketById
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p, // ulang untuk semua data di daftar
    };

    double dailySum = 0; // jalankan perintah ini
    final preparedDetails = <Map<String, dynamic>>[]; // siapkan variabel preparedDetails

    for (final item in items) { // ulang untuk semua data di daftar
      final qty = max(1, (item['jumlah'] as num?)?.toInt() ?? 1); // siapkan variabel qty
      final idAlat = (item['id_alat'] as num?)?.toInt(); // siapkan variabel idAlat
      final idPaket = (item['id_paket'] as num?)?.toInt(); // siapkan variabel idPaket
      if (idAlat != null) { // cek kalau datanya sudah ada
        final a = alatById[idAlat]; // siapkan variabel a
        if (a == null) throw const ApiException('Alat tidak ditemukan.'); // cek kalau datanya belum ada
        final stok = (a['stok'] as num).toInt(); // siapkan variabel stok
        if (stok < qty) { // cek kondisi sebelum lanjut
          throw ApiException('Stok ${a['nama_alat']} tidak mencukupi.'); // jalankan perintah ini
        }
        final harga = (a['harga_sewa'] as num).toDouble(); // siapkan variabel harga
        dailySum += harga * qty; // jalankan perintah ini
        preparedDetails.add({ // jalankan perintah ini
          'id_alat': idAlat, // teks yang dikirim atau ditampilkan
          'id_paket': null, // teks yang dikirim atau ditampilkan
          'jumlah': qty, // teks yang dikirim atau ditampilkan
          'subtotal': harga * qty * durasiHari, // teks yang dikirim atau ditampilkan
        });
        await _request( // tunggu sampai prosesnya selesai
          'PATCH', // teks yang dikirim atau ditampilkan
          'alat?id_alat=eq.$idAlat', // teks yang dikirim atau ditampilkan
          body: {'stok': stok - qty}, // isi nilai untuk body
        );
      } else if (idPaket != null) { // cek kalau datanya sudah ada
        final p = paketById[idPaket]; // siapkan variabel p
        if (p == null) throw const ApiException('Paket sewa tidak ditemukan.'); // cek kalau datanya belum ada
        final harga = (p['harga_paket'] as num).toDouble(); // siapkan variabel harga
        dailySum += harga * qty; // jalankan perintah ini
        preparedDetails.add({ // jalankan perintah ini
          'id_alat': null, // teks yang dikirim atau ditampilkan
          'id_paket': idPaket, // teks yang dikirim atau ditampilkan
          'jumlah': qty, // teks yang dikirim atau ditampilkan
          'subtotal': harga * qty * durasiHari, // teks yang dikirim atau ditampilkan
        });
      }
    }

    final totalHarga = dailySum * max(1, durasiHari); // siapkan variabel totalHarga
    final insertedTx = await _request( // siapkan variabel insertedTx
      'POST', // teks yang dikirim atau ditampilkan
      'transaksi_sewa', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'id_user': user['id_user'], // teks yang dikirim atau ditampilkan
        'tanggal_sewa': tanggalSewaIso, // teks yang dikirim atau ditampilkan
        'durasi_hari': max(1, durasiHari), // teks yang dikirim atau ditampilkan
        'total_harga': totalHarga, // teks yang dikirim atau ditampilkan
        'status': 'belum_bayar', // teks yang dikirim atau ditampilkan
        'no_hp_penyewa': noHpPenyewa, // teks yang dikirim atau ditampilkan
        'alamat_pengiriman': alamatPengiriman, // teks yang dikirim atau ditampilkan
      },
      preferRepresentation: true, // isi nilai untuk preferRepresentation
    ) as List<dynamic>; // jalankan perintah ini

    final txRow = insertedTx.first as Map<String, dynamic>; // siapkan variabel txRow
    final idTransaksi = (txRow['id_transaksi'] as num).toInt(); // siapkan variabel idTransaksi

    for (final det in preparedDetails) { // ulang untuk semua data di daftar
      await _request('POST', 'detail_transaksi', body: { // tunggu sampai prosesnya selesai
        'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
        ...det, // jalankan perintah ini
      });
    }

    final hydrated = await _hydrateTransactions([txRow]); // siapkan variabel hydrated
    return hydrated.first; // kirim hasil baliknya
  }

  Future<void> uploadBuktiPembayaran({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    await _request( // tunggu sampai prosesnya selesai
      'PATCH', // teks yang dikirim atau ditampilkan
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'metode_bayar': metodeBayar, // teks yang dikirim atau ditampilkan
        'bukti_bayar': buktiBase64, // teks yang dikirim atau ditampilkan
        'waktu_bayar': DateTime.now().toIso8601String(), // teks yang dikirim atau ditampilkan
        'status': 'menunggu_verifikasi', // teks yang dikirim atau ditampilkan
      },
    );
  }

  Future<void> _restoreStock(int idTransaksi) async { // proses yang menunggu hasil dari server atau perangkat
    final dets = await _getList( // siapkan variabel dets
      'detail_transaksi?id_transaksi=eq.$idTransaksi&id_alat=not.is.null', // teks yang dikirim atau ditampilkan
    );
    for (final d in dets) { // ulang untuk semua data di daftar
      final idAlat = (d['id_alat'] as num?)?.toInt(); // siapkan variabel idAlat
      final qty = (d['jumlah'] as num?)?.toInt() ?? 0; // siapkan variabel qty
      if (idAlat != null && qty > 0) { // cek kalau datanya sudah ada
        final rows = await _getList('alat?id_alat=eq.$idAlat&limit=1'); // siapkan variabel rows
        if (rows.isNotEmpty) { // cek kondisi sebelum lanjut
          final currentStok = (rows.first['stok'] as num).toInt(); // siapkan variabel currentStok
          await _request( // tunggu sampai prosesnya selesai
            'PATCH', // teks yang dikirim atau ditampilkan
            'alat?id_alat=eq.$idAlat', // teks yang dikirim atau ditampilkan
            body: {'stok': currentStok + qty}, // isi nilai untuk body
          );
        }
      }
    }
  }

  Future<void> verifikasiPembayaran({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String keputusan, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (keputusan == 'tolak') { // cek kondisi sebelum lanjut
      await _request( // tunggu sampai prosesnya selesai
        'PATCH', // teks yang dikirim atau ditampilkan
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
        body: {'status': 'ditolak'}, // isi nilai untuk body
      );
      await _restoreStock(idTransaksi); // tunggu sampai prosesnya selesai
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      await _request( // tunggu sampai prosesnya selesai
        'PATCH', // teks yang dikirim atau ditampilkan
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
        body: {'status': 'dipesan'}, // isi nilai untuk body
      );
    }
  }

  Future<void> updateKondisiAlat({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String statusKondisi, // data wajib yang diterima bagian ini
    required String catatan, // data wajib yang diterima bagian ini
    required String fotoBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final rows = // siapkan variabel rows
        await _getList('transaksi_sewa?id_transaksi=eq.$idTransaksi&limit=1'); // tunggu sampai prosesnya selesai
    if (rows.isEmpty) throw const ApiException('Transaksi tidak ditemukan.'); // cek kalau isiannya masih kosong
    final tx = rows.first; // siapkan variabel tx
    final currentStatus = (tx['status'] as String?) ?? ''; // siapkan variabel currentStatus

    String nextStatus; // jalankan perintah ini
    String stageLabel; // jalankan perintah ini
    double dendaNominal = 0; // jalankan perintah ini

    if (currentStatus == 'dipesan') { // cek kondisi sebelum lanjut
      nextStatus = 'disewa'; // jalankan perintah ini
      stageLabel = 'Serah Terima ($statusKondisi)'; // jalankan perintah ini
    } else if (currentStatus == 'disewa') { // cek kondisi sebelum lanjut
      final start = DateTime.tryParse((tx['tanggal_sewa'] as String?) ?? '') ?? // siapkan variabel start
          DateTime.now(); // jalankan perintah ini
      final durasi = max(1, (tx['durasi_hari'] as num?)?.toInt() ?? 1); // siapkan variabel durasi
      final due = start.add(Duration(days: durasi)); // siapkan variabel due
      final now = DateTime.now(); // siapkan variabel now
      final today = DateTime(now.year, now.month, now.day); // siapkan variabel today
      final dueDay = DateTime(due.year, due.month, due.day); // siapkan variabel dueDay
      final lateDays = today.difference(dueDay).inDays; // siapkan variabel lateDays
      if (lateDays > 0) { // cek kondisi sebelum lanjut
        final totalHarga = (tx['total_harga'] as num).toDouble(); // siapkan variabel totalHarga
        dendaNominal = ((totalHarga / durasi) * lateDays).roundToDouble(); // jalankan perintah ini
        nextStatus = 'menunggu_denda'; // jalankan perintah ini
        stageLabel = 'Pengembalian Terlambat $lateDays Hari ($statusKondisi)'; // jalankan perintah ini
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        nextStatus = 'dikembalikan'; // jalankan perintah ini
        stageLabel = 'Pengembalian ($statusKondisi)'; // jalankan perintah ini
      }
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      throw ApiException( // jalankan perintah ini
        'Status saat ini ($currentStatus) tidak dapat dimajukan melalui kamera kondisi.', // teks yang dikirim atau ditampilkan
      );
    }

    final dets = // siapkan variabel dets
        await _getList('detail_transaksi?id_transaksi=eq.$idTransaksi&limit=1'); // tunggu sampai prosesnya selesai
    final firstAlatId = // siapkan variabel firstAlatId
        dets.isNotEmpty ? (dets.first['id_alat'] as num?)?.toInt() : null; // jalankan perintah ini

    await _request('POST', 'riwayat_kondisi', body: { // tunggu sampai prosesnya selesai
      'id_transaksi': idTransaksi, // teks yang dikirim atau ditampilkan
      'id_alat': firstAlatId, // teks yang dikirim atau ditampilkan
      'status_kondisi': stageLabel, // teks yang dikirim atau ditampilkan
      'foto_kondisi': fotoBase64, // teks yang dikirim atau ditampilkan
      'catatan': catatan, // teks yang dikirim atau ditampilkan
    });

    await _request( // tunggu sampai prosesnya selesai
      'PATCH', // teks yang dikirim atau ditampilkan
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'status': nextStatus, // teks yang dikirim atau ditampilkan
        if (nextStatus == 'menunggu_denda') 'denda_nominal': dendaNominal, // cek apakah transaksi ini kena denda
      },
    );

    if (nextStatus == 'dikembalikan') { // cek kondisi sebelum lanjut
      await _restoreStock(idTransaksi); // tunggu sampai prosesnya selesai
    }
  }

  Future<void> uploadBuktiDenda({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    await _request( // tunggu sampai prosesnya selesai
      'PATCH', // teks yang dikirim atau ditampilkan
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
      body: { // isi nilai untuk body
        'metode_bayar': metodeBayar, // teks yang dikirim atau ditampilkan
        'bukti_denda': buktiBase64, // teks yang dikirim atau ditampilkan
        'waktu_bayar': DateTime.now().toIso8601String(), // teks yang dikirim atau ditampilkan
        'status': 'verifikasi_denda', // teks yang dikirim atau ditampilkan
      },
    );
  }

  Future<void> verifikasiDenda({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String keputusan, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    if (keputusan == 'tolak') { // cek kondisi sebelum lanjut
      await _request( // tunggu sampai prosesnya selesai
        'PATCH', // teks yang dikirim atau ditampilkan
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
        body: {'status': 'menunggu_denda'}, // isi nilai untuk body
      );
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      await _request( // tunggu sampai prosesnya selesai
        'PATCH', // teks yang dikirim atau ditampilkan
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
        body: {'status': 'dikembalikan'}, // isi nilai untuk body
      );
      await _restoreStock(idTransaksi); // tunggu sampai prosesnya selesai
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // proses yang menunggu hasil dari server atau perangkat
    await _request( // tunggu sampai prosesnya selesai
      'PATCH', // teks yang dikirim atau ditampilkan
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // teks yang dikirim atau ditampilkan
      body: {'status': 'dibatalkan'}, // isi nilai untuk body
    );
    await _restoreStock(idTransaksi); // tunggu sampai prosesnya selesai
  }

  Future<LaporanPendapatan> fetchLaporan() async { // proses yang menunggu hasil dari server atau perangkat
    final txs = await _getList('transaksi_sewa?order=tanggal_sewa.desc'); // siapkan variabel txs
    final dets = await _getList('detail_transaksi'); // siapkan variabel dets
    final alatRows = await _getList('alat?select=id_alat,nama_alat'); // siapkan variabel alatRows
    final paketRows = await _getList('paket_sewa?select=id_paket,nama_paket'); // siapkan variabel paketRows

    final alatNames = { // siapkan variabel alatNames
      for (final a in alatRows) // ulang untuk semua data di daftar
        (a['id_alat'] as num).toInt(): a['nama_alat'] as String, // isi nilai untuk (a['id_alat'] as num).toInt()
    };
    final paketNames = { // siapkan variabel paketNames
      for (final p in paketRows) // ulang untuk semua data di daftar
        (p['id_paket'] as num).toInt(): p['nama_paket'] as String, // isi nilai untuk (p['id_paket'] as num).toInt()
    };

    const paidStatuses = { // siapkan variabel paidStatuses
      'dipesan', // teks yang dikirim atau ditampilkan
      'disewa', // teks yang dikirim atau ditampilkan
      'menunggu_denda', // teks yang dikirim atau ditampilkan
      'verifikasi_denda', // teks yang dikirim atau ditampilkan
      'dikembalikan', // teks yang dikirim atau ditampilkan
    };

    final now = DateTime.now(); // siapkan variabel now
    final currentYm = // siapkan variabel currentYm
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}'; // teks yang dikirim atau ditampilkan

    int totalPendapatan = 0; // jalankan perintah ini
    int pendapatanBulanIni = 0; // jalankan perintah ini
    int totalTransaksiLunas = 0; // jalankan perintah ini
    int totalTerlambat = 0; // jalankan perintah ini
    final paidTxIds = <int>{}; // siapkan variabel paidTxIds

    for (final t in txs) { // ulang untuk semua data di daftar
      final st = (t['status'] as String?) ?? ''; // siapkan variabel st
      final txId = (t['id_transaksi'] as num).toInt(); // siapkan variabel txId
      final total = (t['total_harga'] as num).round(); // siapkan variabel total
      final denda = (t['denda_nominal'] as num?)?.round() ?? 0; // siapkan variabel denda
      final tgl = (t['tanggal_sewa'] as String?) ?? ''; // siapkan variabel tgl

      if (paidStatuses.contains(st)) { // cek kondisi sebelum lanjut
        paidTxIds.add(txId); // jalankan perintah ini
        totalTransaksiLunas++; // jalankan perintah ini
        totalPendapatan += total + denda; // jalankan perintah ini
        if (tgl.startsWith(currentYm)) { // cek kondisi sebelum lanjut
          pendapatanBulanIni += total + denda; // jalankan perintah ini
        }
      }
      if (st == 'menunggu_denda' || st == 'verifikasi_denda' || denda > 0) { // cek apakah transaksi ini kena denda
        totalTerlambat++; // jalankan perintah ini
      } else if (st == 'disewa') { // cek kondisi sebelum lanjut
        final start = DateTime.tryParse(tgl); // siapkan variabel start
        final durasi = max(1, (t['durasi_hari'] as num?)?.toInt() ?? 1); // siapkan variabel durasi
        if (start != null && // cek kalau datanya sudah ada
            now.difference(start.add(Duration(days: durasi))).inDays > 0) { // isi nilai untuk now.difference(start.add(Duration(days
          totalTerlambat++; // jalankan perintah ini
        }
      }
    }

    final itemStats = <String, ({int unit, Set<int> orders, int omzet})>{}; // siapkan variabel itemStats
    for (final d in dets) { // ulang untuk semua data di daftar
      final txId = (d['id_transaksi'] as num).toInt(); // siapkan variabel txId
      if (!paidTxIds.contains(txId)) continue; // cek kondisi sebelum lanjut
      final idAlat = (d['id_alat'] as num?)?.toInt(); // siapkan variabel idAlat
      final idPaket = (d['id_paket'] as num?)?.toInt(); // siapkan variabel idPaket
      final name = idAlat != null // siapkan variabel name
          ? (alatNames[idAlat] ?? 'Alat') // jalankan perintah ini
          : (paketNames[idPaket] ?? 'Paket'); // jalankan perintah ini
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1; // siapkan variabel qty
      final sub = (d['subtotal'] as num?)?.round() ?? 0; // siapkan variabel sub
      final prev = itemStats[name] ?? (unit: 0, orders: <int>{}, omzet: 0); // siapkan variabel prev
      prev.orders.add(txId); // jalankan perintah ini
      itemStats[name] = ( // jalankan perintah ini
        unit: prev.unit + qty, // isi nilai untuk unit
        orders: prev.orders, // isi nilai untuk orders
        omzet: prev.omzet + sub, // isi nilai untuk omzet
      );
    }

    final topItems = itemStats.entries // siapkan variabel topItems
        .map((e) => TopRentedItem( // jalankan perintah ini
              namaItem: e.key, // isi nilai untuk namaItem
              totalUnit: e.value.unit, // isi nilai untuk totalUnit
              totalOrder: e.value.orders.length, // isi nilai untuk totalOrder
              totalOmzet: e.value.omzet, // isi nilai untuk totalOmzet
            ))
        .toList() // jalankan perintah ini
      ..sort((a, b) => b.totalOmzet.compareTo(a.totalOmzet)); // jalankan perintah ini

    return LaporanPendapatan( // kirim hasil baliknya
      totalPendapatan: totalPendapatan, // isi nilai untuk totalPendapatan
      pendapatanBulanIni: pendapatanBulanIni, // isi nilai untuk pendapatanBulanIni
      totalTransaksiLunas: totalTransaksiLunas, // isi nilai untuk totalTransaksiLunas
      totalTerlambat: totalTerlambat, // isi nilai untuk totalTerlambat
      topItems: topItems, // isi nilai untuk topItems
    );
  }

  Future<int> fetchUnrepliedChatCount(String? authToken) async { // proses yang menunggu hasil dari server atau perangkat
    final res = await fetchChatThreads(authToken); // siapkan variabel res
    return res.unrepliedTotal; // kirim hasil baliknya
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})> // proses yang menunggu hasil dari server atau perangkat
      fetchChatThreads(String? authToken) async { // jalankan perintah ini
    final user = await _requireUser(authToken); // siapkan variabel user
    final myId = (user['id_user'] as num).toInt(); // siapkan variabel myId
    final isAdmin = user['role'] == 'admin'; // siapkan variabel isAdmin
    final users = await _getList('users?select=id_user,nama,email,role,no_hp'); // siapkan variabel users
    final msgs = await _getList('pesan_chat?order=id_chat.asc'); // siapkan variabel msgs

    final userById = { // siapkan variabel userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // ulang untuk semua data di daftar
    };

    if (!isAdmin) { // cek apakah yang masuk itu admin
      final admin = users.firstWhere( // siapkan variabel admin
        (u) => u['role'] == 'admin', // jalankan perintah ini
        orElse: () => {'id_user': 1, 'nama': 'Admin', 'email': '', 'no_hp': ''}, // isi nilai untuk orElse
      );
      final adminId = (admin['id_user'] as num).toInt(); // siapkan variabel adminId
      final myMsgs = msgs.where((m) { // siapkan variabel myMsgs
        final s = (m['id_pengirim'] as num).toInt(); // siapkan variabel s
        final r = (m['id_penerima'] as num).toInt(); // siapkan variabel r
        return (s == myId && r == adminId) || (s == adminId && r == myId); // kirim hasil baliknya
      }).toList(); // jalankan perintah ini
      final unreplied = // siapkan variabel unreplied
          myMsgs.isNotEmpty && (myMsgs.last['id_pengirim'] as num).toInt() != myId // jalankan perintah ini
              ? 1 // jalankan perintah ini
              : 0; // jalankan perintah ini
      return ( // kirim hasil baliknya
        unrepliedTotal: unreplied, // isi nilai untuk unrepliedTotal
        threads: myMsgs.isEmpty // isi nilai untuk threads
            ? <ChatThreadSummary>[] // jalankan perintah ini
            : [ // isi nilai untuk 
                ChatThreadSummary( // jalankan perintah ini
                  idUser: adminId, // isi nilai untuk idUser
                  nama: (admin['nama'] as String?) ?? 'Admin', // isi nilai untuk nama
                  email: (admin['email'] as String?) ?? '', // isi nilai untuk email
                  noHp: (admin['no_hp'] as String?) ?? '', // isi nilai untuk noHp
                  pesanTerakhir: (myMsgs.last['pesan'] as String?) ?? '', // isi nilai untuk pesanTerakhir
                  waktuTerakhir: myMsgs.last['waktu'] as String?, // isi nilai untuk waktuTerakhir
                  unrepliedCount: unreplied, // isi nilai untuk unrepliedCount
                ),
              ],
      );
    }

    final threads = <ChatThreadSummary>[]; // siapkan variabel threads
    int totalUnreplied = 0; // jalankan perintah ini
    for (final u in users) { // ulang untuk semua data di daftar
      if (u['role'] == 'admin') continue; // cek apakah yang masuk itu admin
      final uid = (u['id_user'] as num).toInt(); // siapkan variabel uid
      final conv = msgs.where((m) { // siapkan variabel conv
        final s = (m['id_pengirim'] as num).toInt(); // siapkan variabel s
        final r = (m['id_penerima'] as num).toInt(); // siapkan variabel r
        return s == uid || r == uid; // kirim hasil baliknya
      }).toList(); // jalankan perintah ini
      if (conv.isEmpty) continue; // cek kalau isiannya masih kosong
      final last = conv.last; // siapkan variabel last
      final senderRole = // siapkan variabel senderRole
          userById[(last['id_pengirim'] as num).toInt()]?['role'] ?? ''; // jalankan perintah ini
      final unreplied = senderRole == 'penyewa' ? 1 : 0; // siapkan variabel unreplied
      totalUnreplied += unreplied; // jalankan perintah ini
      threads.add( // jalankan perintah ini
        ChatThreadSummary( // jalankan perintah ini
          idUser: uid, // isi nilai untuk idUser
          nama: (u['nama'] as String?) ?? 'Penyewa', // isi nilai untuk nama
          email: (u['email'] as String?) ?? '', // isi nilai untuk email
          noHp: (u['no_hp'] as String?) ?? '', // isi nilai untuk noHp
          pesanTerakhir: (last['pesan'] as String?) ?? '', // isi nilai untuk pesanTerakhir
          waktuTerakhir: last['waktu'] as String?, // isi nilai untuk waktuTerakhir
          unrepliedCount: unreplied, // isi nilai untuk unrepliedCount
        ),
      );
    }
    return (unrepliedTotal: totalUnreplied, threads: threads); // kirim hasil baliknya
  }

  Future< // proses yang menunggu hasil dari server atau perangkat
      ({
        int unrepliedTotal, // jalankan perintah ini
        AppUser? partner, // jalankan perintah ini
        List<ChatMessage> messages, // jalankan perintah ini
      })> fetchChatMessages({ // jalankan perintah ini
    required String? authToken, // data wajib yang diterima bagian ini
    int? partnerId, // jalankan perintah ini
  }) async { // jalankan perintah ini
    final user = await _requireUser(authToken); // siapkan variabel user
    final myId = (user['id_user'] as num).toInt(); // siapkan variabel myId
    final isAdmin = user['role'] == 'admin'; // siapkan variabel isAdmin
    final users = await _getList('users?select=id_user,nama,email,role,no_hp,alamat'); // siapkan variabel users
    final userById = { // siapkan variabel userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // ulang untuk semua data di daftar
    };

    Map<String, dynamic>? partnerRow; // jalankan perintah ini
    if (!isAdmin) { // cek apakah yang masuk itu admin
      partnerRow = users.firstWhere( // jalankan perintah ini
        (u) => u['role'] == 'admin', // jalankan perintah ini
        orElse: () => <String, dynamic>{}, // isi nilai untuk orElse
      );
      if (partnerRow.isEmpty) partnerRow = null; // cek kalau isiannya masih kosong
    } else if (partnerId != null && partnerId > 0) { // cek kalau datanya sudah ada
      partnerRow = userById[partnerId]; // jalankan perintah ini
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      partnerRow = users.firstWhere( // jalankan perintah ini
        (u) => u['role'] == 'penyewa', // jalankan perintah ini
        orElse: () => <String, dynamic>{}, // isi nilai untuk orElse
      );
      if (partnerRow.isEmpty) partnerRow = null; // cek kalau isiannya masih kosong
    }

    final pid = (partnerRow?['id_user'] as num?)?.toInt(); // siapkan variabel pid
    final allMsgs = await _getList('pesan_chat?order=id_chat.asc'); // siapkan variabel allMsgs
    final conv = pid == null // siapkan variabel conv
        ? <Map<String, dynamic>>[] // jalankan perintah ini
        : allMsgs.where((m) { // isi nilai untuk 
            final s = (m['id_pengirim'] as num).toInt(); // siapkan variabel s
            final r = (m['id_penerima'] as num).toInt(); // siapkan variabel r
            return (s == myId && r == pid) || (s == pid && r == myId); // kirim hasil baliknya
          }).toList(); // jalankan perintah ini

    final chatMsgs = conv.map((m) { // siapkan variabel chatMsgs
      final s = (m['id_pengirim'] as num).toInt(); // siapkan variabel s
      final sender = userById[s]; // siapkan variabel sender
      return ChatMessage.fromJson({ // kirim hasil baliknya
        'id_chat': m['id_chat'], // teks yang dikirim atau ditampilkan
        'id_pengirim': s, // teks yang dikirim atau ditampilkan
        'id_penerima': m['id_penerima'], // teks yang dikirim atau ditampilkan
        'nama_pengirim': sender?['nama'] ?? 'User', // teks yang dikirim atau ditampilkan
        'role_pengirim': sender?['role'] ?? 'penyewa', // teks yang dikirim atau ditampilkan
        'pesan': m['pesan'], // teks yang dikirim atau ditampilkan
        'waktu': m['waktu'], // teks yang dikirim atau ditampilkan
      });
    }).toList(); // jalankan perintah ini

    final threadSummary = await fetchChatThreads(authToken); // siapkan variabel threadSummary
    return ( // kirim hasil baliknya
      unrepliedTotal: threadSummary.unrepliedTotal, // isi nilai untuk unrepliedTotal
      partner: partnerRow != null ? AppUser.fromJson(partnerRow) : null, // isi nilai untuk partner
      messages: chatMsgs, // isi nilai untuk messages
    );
  }

  Future<void> sendChatMessage({ // proses yang menunggu hasil dari server atau perangkat
    required String? authToken, // data wajib yang diterima bagian ini
    required String pesan, // data wajib yang diterima bagian ini
    int? idPenerima, // jalankan perintah ini
  }) async { // jalankan perintah ini
    final user = await _requireUser(authToken); // siapkan variabel user
    final myId = (user['id_user'] as num).toInt(); // siapkan variabel myId
    int? targetId = idPenerima; // jalankan perintah ini
    if (targetId == null || targetId <= 0) { // cek kalau datanya belum ada
      final users = await _getList('users?select=id_user,role'); // siapkan variabel users
      final targetRole = user['role'] == 'admin' ? 'penyewa' : 'admin'; // siapkan variabel targetRole
      final match = users.firstWhere( // siapkan variabel match
        (u) => u['role'] == targetRole, // jalankan perintah ini
        orElse: () => <String, dynamic>{}, // isi nilai untuk orElse
      );
      targetId = (match['id_user'] as num?)?.toInt(); // jalankan perintah ini
    }
    if (targetId == null) { // cek kalau datanya belum ada
      throw const ApiException('Penerima chat tidak ditemukan.'); // jalankan perintah ini
    }
    await _request('POST', 'pesan_chat', body: { // tunggu sampai prosesnya selesai
      'id_pengirim': myId, // teks yang dikirim atau ditampilkan
      'id_penerima': targetId, // teks yang dikirim atau ditampilkan
      'pesan': pesan.trim(), // teks yang dikirim atau ditampilkan
    });
  }
}
