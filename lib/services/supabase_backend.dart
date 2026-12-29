import 'dart:convert'; // Import pustaka/modul dart:convert
import 'dart:math'; // Import pustaka/modul dart:math

import 'package:http/http.dart' as http; // Import pustaka/modul package:http/http.dart

import '../models/tanisewa_models.dart'; // Import pustaka/modul ../models/tanisewa_models.dart
import 'tanisewa_api.dart'; // Import pustaka/modul tanisewa_api.dart

/// Adapter that maps TaniSewa's API operations directly to Supabase PostgREST.
class SupabaseBackend { // Definisi class SupabaseBackend
  static const String defaultUrl = 'https://fpvvotrtjhwcumfrbhmq.supabase.co'; // Eksekusi pernyataan/properti program
  static const String anonKey = 'sb_publishable_LKNlRw2H3Gx1kS7PWCB39A_XwcWZGtu'; // Eksekusi pernyataan/properti program

  final String baseUrl; // Inisialisasi nilai variabel
  final http.Client httpClient; // Inisialisasi nilai variabel

  SupabaseBackend({required this.baseUrl, required this.httpClient}); // Parameter properti yang diterima oleh class ini

  static bool isSupabaseUrl(String url) => // Eksekusi pernyataan/properti program
      url.toLowerCase().contains('.supabase.co'); // Eksekusi pernyataan/properti program

  Map<String, String> _headers({bool preferRepresentation = false}) => { // Eksekusi pernyataan/properti program
        'apikey': anonKey, // Eksekusi pernyataan/properti program
        'Content-Type': 'application/json; charset=utf-8', // Eksekusi pernyataan/properti program
        'Accept': 'application/json', // Eksekusi pernyataan/properti program
        if (preferRepresentation) 'Prefer': 'return=representation', // Pengecekan kondisi percabangan
      };

  int? _userIdFromToken(String? token) { // Eksekusi pernyataan/properti program
    if (token == null || !token.startsWith('sb-u-')) return null; // Pengecekan kondisi percabangan
    return int.tryParse(token.substring(5)); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<dynamic> _request( // Fungsi asynchronous yang mengembalikan Future
    String method, // Eksekusi pernyataan/properti program
    String pathAndQuery, { // Eksekusi pernyataan/properti program
    Object? body, // Eksekusi pernyataan/properti program
    bool preferRepresentation = false, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    final uri = Uri.parse('$baseUrl/rest/v1/$pathAndQuery'); // Inisialisasi nilai uri
    late http.Response resp; // Eksekusi pernyataan/properti program
    final headers = _headers(preferRepresentation: preferRepresentation); // Inisialisasi nilai headers
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      switch (method) { // Percabangan nilai menggunakan switch
        case 'GET': // Kasus nilai yang diperiksa pada switch
          resp = await httpClient // Eksekusi pernyataan/properti program
              .get(uri, headers: headers) // Eksekusi pernyataan/properti program
              .timeout(const Duration(seconds: 15)); // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        case 'POST': // Kasus nilai yang diperiksa pada switch
          resp = await httpClient // Eksekusi pernyataan/properti program
              .post(uri, headers: headers, body: jsonEncode(body)) // Eksekusi pernyataan/properti program
              .timeout(const Duration(seconds: 25)); // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        case 'PATCH': // Kasus nilai yang diperiksa pada switch
          resp = await httpClient // Eksekusi pernyataan/properti program
              .patch(uri, headers: headers, body: jsonEncode(body)) // Eksekusi pernyataan/properti program
              .timeout(const Duration(seconds: 25)); // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        case 'DELETE': // Kasus nilai yang diperiksa pada switch
          resp = await httpClient // Eksekusi pernyataan/properti program
              .delete(uri, headers: headers) // Eksekusi pernyataan/properti program
              .timeout(const Duration(seconds: 15)); // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        default: // Kasus bawaan jika tidak ada yang cocok
          throw ApiException('Metode HTTP tidak didukung: $method'); // Eksekusi pernyataan/properti program
      }
    } catch (e) { // Tangani error jika proses di dalam try gagal
      throw ApiException('Tidak dapat terhubung ke Supabase ($baseUrl): $e'); // Eksekusi pernyataan/properti program
    }

    final raw = utf8.decode(resp.bodyBytes).trim(); // Inisialisasi nilai raw
    dynamic decoded; // Eksekusi pernyataan/properti program
    if (raw.isNotEmpty) { // Pengecekan kondisi percabangan
      try { // Blok eksekusi yang dijaga agar error bisa ditangani
        decoded = jsonDecode(raw); // Eksekusi pernyataan/properti program
      } catch (_) { // Tangani error jika proses di dalam try gagal
        decoded = raw; // Eksekusi pernyataan/properti program
      }
    }

    if (resp.statusCode >= 400) { // Pengecekan kondisi percabangan
      final msg = (decoded is Map && decoded['message'] != null) // Inisialisasi nilai msg
          ? decoded['message'].toString() // Eksekusi pernyataan/properti program
          : 'Permintaan Supabase gagal (HTTP ${resp.statusCode}).'; // Eksekusi pernyataan/properti program
      throw ApiException(msg, statusCode: resp.statusCode); // Eksekusi pernyataan/properti program
    }
    return decoded; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<List<Map<String, dynamic>>> _getList(String pathAndQuery) async { // Fungsi asynchronous yang mengembalikan Future
    final res = await _request('GET', pathAndQuery); // Inisialisasi nilai res
    if (res is List) { // Pengecekan kondisi percabangan
      return res.cast<Map<String, dynamic>>(); // Kembalikan hasil widget/nilai dari fungsi ini
    }
    return const []; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<Map<String, dynamic>> checkHealth() async { // Fungsi asynchronous yang mengembalikan Future
    await _getList('kategori_alat?select=id_kategori&limit=1'); // Tunggu proses asynchronous hingga selesai
    return { // Kembalikan hasil widget/nilai dari fungsi ini
      'ok': true, // Eksekusi pernyataan/properti program
      'service': 'TaniSewa Cloud (Supabase PostgreSQL)', // Eksekusi pernyataan/properti program
      'database': 'supabase', // Eksekusi pernyataan/properti program
    };
  }

  Future<Map<String, dynamic>> _requireUser(String? authToken) async { // Fungsi asynchronous yang mengembalikan Future
    final uid = _userIdFromToken(authToken); // Inisialisasi nilai uid
    if (uid == null) { // Pengecekan kondisi percabangan
      throw const ApiException('Sesi login tidak valid. Silakan masuk ulang.'); // Eksekusi pernyataan/properti program
    }
    final rows = await _getList('users?id_user=eq.$uid&limit=1'); // Inisialisasi nilai rows
    if (rows.isEmpty) { // Pengecekan kondisi percabangan
      throw const ApiException('Akun pengguna tidak ditemukan.'); // Eksekusi pernyataan/properti program
    }
    return rows.first; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<({String token, AppUser user})> login({ // Fungsi asynchronous yang mengembalikan Future
    required String email, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    String? expectedRole, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    final encEmail = Uri.encodeQueryComponent(email.trim().toLowerCase()); // Inisialisasi nilai encEmail
    final rows = await _getList('users?email=ilike.$encEmail&limit=1'); // Inisialisasi nilai rows
    if (rows.isEmpty) { // Pengecekan kondisi percabangan
      throw const ApiException('Email belum terdaftar.'); // Eksekusi pernyataan/properti program
    }
    final u = rows.first; // Inisialisasi nilai u
    if ((u['password'] as String?) != password) { // Pengecekan kondisi percabangan
      throw const ApiException('Password salah.'); // Eksekusi pernyataan/properti program
    }
    if (expectedRole != null && // Pengecekan kondisi percabangan
        expectedRole.isNotEmpty && // Eksekusi pernyataan/properti program
        u['role'] != expectedRole) { // Eksekusi pernyataan/properti program
      throw ApiException( // Eksekusi pernyataan/properti program
        'Akun ini terdaftar sebagai ${u['role']}, bukan $expectedRole.', // Eksekusi pernyataan/properti program
      );
    }
    final token = 'sb-u-${u['id_user']}'; // Inisialisasi nilai token
    return (token: token, user: AppUser.fromJson(u)); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<({String token, AppUser user})> register({ // Fungsi asynchronous yang mengembalikan Future
    required String nama, // Parameter properti yang diterima oleh class ini
    required String email, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    required String noHp, // Parameter properti yang diterima oleh class ini
    String? alamat, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    final cleanEmail = email.trim().toLowerCase(); // Inisialisasi nilai cleanEmail
    final existing = await _getList( // Inisialisasi nilai existing
      'users?email=ilike.${Uri.encodeQueryComponent(cleanEmail)}&select=id_user&limit=1', // Eksekusi pernyataan/properti program
    );
    if (existing.isNotEmpty) { // Pengecekan kondisi percabangan
      throw const ApiException('Email sudah terdaftar. Silakan masuk.'); // Eksekusi pernyataan/properti program
    }
    final inserted = await _request( // Inisialisasi nilai inserted
      'POST', // Eksekusi pernyataan/properti program
      'users', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'nama': nama.trim(), // Eksekusi pernyataan/properti program
        'email': cleanEmail, // Eksekusi pernyataan/properti program
        'password': password, // Eksekusi pernyataan/properti program
        'role': 'penyewa', // Eksekusi pernyataan/properti program
        'no_hp': noHp.trim(), // Eksekusi pernyataan/properti program
        'alamat': (alamat ?? '').trim(), // Eksekusi pernyataan/properti program
      },
      preferRepresentation: true, // Eksekusi pernyataan/properti program
    ) as List<dynamic>; // Eksekusi pernyataan/properti program
    final u = inserted.first as Map<String, dynamic>; // Inisialisasi nilai u
    final token = 'sb-u-${u['id_user']}'; // Inisialisasi nilai token
    return (token: token, user: AppUser.fromJson(u)); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<AppUser> fetchMe(String? authToken) async { // Fungsi asynchronous yang mengembalikan Future
    final u = await _requireUser(authToken); // Inisialisasi nilai u
    return AppUser.fromJson(u); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<AppUser> updateProfile({ // Fungsi asynchronous yang mengembalikan Future
    required String? authToken, // Parameter properti yang diterima oleh class ini
    required String nama, // Parameter properti yang diterima oleh class ini
    required String noHp, // Parameter properti yang diterima oleh class ini
    required String alamat, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final u = await _requireUser(authToken); // Inisialisasi nilai u
    final updated = await _request( // Inisialisasi nilai updated
      'PATCH', // Eksekusi pernyataan/properti program
      'users?id_user=eq.${u['id_user']}', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'nama': nama.trim(), // Eksekusi pernyataan/properti program
        'no_hp': noHp.trim(), // Eksekusi pernyataan/properti program
        'alamat': alamat.trim(), // Eksekusi pernyataan/properti program
      },
      preferRepresentation: true, // Eksekusi pernyataan/properti program
    ) as List<dynamic>; // Eksekusi pernyataan/properti program
    return AppUser.fromJson(updated.first as Map<String, dynamic>); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> changePassword({ // Fungsi asynchronous yang mengembalikan Future
    required String? authToken, // Parameter properti yang diterima oleh class ini
    required String currentPassword, // Parameter properti yang diterima oleh class ini
    required String newPassword, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final u = await _requireUser(authToken); // Inisialisasi nilai u
    if ((u['password'] as String?) != currentPassword) { // Pengecekan kondisi percabangan
      throw const ApiException('Password saat ini tidak sesuai.'); // Eksekusi pernyataan/properti program
    }
    await _request( // Tunggu proses asynchronous hingga selesai
      'PATCH', // Eksekusi pernyataan/properti program
      'users?id_user=eq.${u['id_user']}', // Eksekusi pernyataan/properti program
      body: {'password': newPassword}, // Eksekusi pernyataan/properti program
    );
  }

  Future< // Fungsi asynchronous yang mengembalikan Future
      ({
        List<KategoriAlat> kategori, // Eksekusi pernyataan/properti program
        List<CatalogItem> alat, // Eksekusi pernyataan/properti program
        List<CatalogItem> paket, // Eksekusi pernyataan/properti program
      })> fetchKatalog() async { // Eksekusi pernyataan/properti program
    final katRows = await _getList('kategori_alat?order=id_kategori.asc'); // Inisialisasi nilai katRows
    final alatRows = await _getList('alat?order=id_alat.asc'); // Inisialisasi nilai alatRows
    final paketRows = await _getList('paket_sewa?order=id_paket.asc'); // Inisialisasi nilai paketRows

    final katNames = <int, String>{}; // Inisialisasi nilai katNames
    final kategori = <KategoriAlat>[]; // Inisialisasi nilai kategori
    for (final k in katRows) { // Perulangan untuk memproses setiap item dalam daftar
      final item = KategoriAlat.fromJson(k); // Inisialisasi nilai item
      katNames[item.idKategori] = item.namaKategori; // Eksekusi pernyataan/properti program
      kategori.add(item); // Eksekusi pernyataan/properti program
    }

    final alat = alatRows.map((a) { // Inisialisasi nilai alat
      final m = Map<String, dynamic>.from(a); // Inisialisasi nilai m
      m['nama_kategori'] = katNames[(a['id_kategori'] as num?)?.toInt()] ?? ''; // Eksekusi pernyataan/properti program
      return CatalogItem.fromAlatJson(m); // Kembalikan hasil widget/nilai dari fungsi ini
    }).toList(); // Eksekusi pernyataan/properti program

    final paket = paketRows.map((p) { // Inisialisasi nilai paket
      final m = Map<String, dynamic>.from(p); // Inisialisasi nilai m
      m['nama_kategori'] = katNames[(p['id_kategori'] as num?)?.toInt()] ?? ''; // Eksekusi pernyataan/properti program
      return CatalogItem.fromPaketJson(m); // Kembalikan hasil widget/nilai dari fungsi ini
    }).toList(); // Eksekusi pernyataan/properti program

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
    final payload = <String, dynamic>{ // Inisialisasi nilai payload
      'id_kategori': idKategori, // Eksekusi pernyataan/properti program
      'nama_alat': namaAlat, // Eksekusi pernyataan/properti program
      'harga_sewa': hargaSewa, // Eksekusi pernyataan/properti program
      'stok': stok, // Eksekusi pernyataan/properti program
      'deskripsi': deskripsi, // Eksekusi pernyataan/properti program
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // Pengecekan kondisi percabangan
    };
    if (idAlat != null && idAlat > 0) { // Pengecekan kondisi percabangan
      await _request('PATCH', 'alat?id_alat=eq.$idAlat', body: payload); // Tunggu proses asynchronous hingga selesai
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      await _request('POST', 'alat', body: payload); // Tunggu proses asynchronous hingga selesai
    }
  }

  Future<void> deleteAlat(int idAlat) async { // Fungsi asynchronous yang mengembalikan Future
    await _request('DELETE', 'alat?id_alat=eq.$idAlat'); // Tunggu proses asynchronous hingga selesai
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
    final payload = <String, dynamic>{ // Inisialisasi nilai payload
      'id_kategori': idKategori, // Eksekusi pernyataan/properti program
      'nama_paket': namaPaket, // Eksekusi pernyataan/properti program
      'durasi_hari': durasiHari, // Eksekusi pernyataan/properti program
      'harga_paket': hargaPaket, // Eksekusi pernyataan/properti program
      'deskripsi': deskripsi, // Eksekusi pernyataan/properti program
      if (gambar != null && gambar.isNotEmpty) 'gambar': gambar, // Pengecekan kondisi percabangan
    };
    if (idPaket != null && idPaket > 0) { // Pengecekan kondisi percabangan
      await _request('PATCH', 'paket_sewa?id_paket=eq.$idPaket', body: payload); // Tunggu proses asynchronous hingga selesai
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      await _request('POST', 'paket_sewa', body: payload); // Tunggu proses asynchronous hingga selesai
    }
  }

  Future<void> deletePaket(int idPaket) async { // Fungsi asynchronous yang mengembalikan Future
    await _request('DELETE', 'paket_sewa?id_paket=eq.$idPaket'); // Tunggu proses asynchronous hingga selesai
  }

  Future<List<RentalTransaction>> _hydrateTransactions( // Fungsi asynchronous yang mengembalikan Future
    List<Map<String, dynamic>> txRows, // Eksekusi pernyataan/properti program
  ) async { // Eksekusi pernyataan/properti program
    if (txRows.isEmpty) return const []; // Pengecekan kondisi percabangan
    final users = await _getList('users?select=id_user,nama,email,no_hp,alamat'); // Inisialisasi nilai users
    final alatRows = // Inisialisasi nilai alatRows
        await _getList('alat?select=id_alat,nama_alat,harga_sewa,gambar'); // Tunggu proses asynchronous hingga selesai
    final paketRows = // Inisialisasi nilai paketRows
        await _getList('paket_sewa?select=id_paket,nama_paket,harga_paket,gambar'); // Tunggu proses asynchronous hingga selesai
    final detRows = await _getList('detail_transaksi?order=id_detail.asc'); // Inisialisasi nilai detRows
    final kondRows = await _getList('riwayat_kondisi?order=id_riwayat.asc'); // Inisialisasi nilai kondRows

    final userById = { // Inisialisasi nilai userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // Perulangan untuk memproses setiap item dalam daftar
    };
    final alatById = { // Inisialisasi nilai alatById
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a, // Perulangan untuk memproses setiap item dalam daftar
    };
    final paketById = { // Inisialisasi nilai paketById
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p, // Perulangan untuk memproses setiap item dalam daftar
    };

    final detailsByTx = <int, List<Map<String, dynamic>>>{}; // Inisialisasi nilai detailsByTx
    for (final d in detRows) { // Perulangan untuk memproses setiap item dalam daftar
      final txId = (d['id_transaksi'] as num).toInt(); // Inisialisasi nilai txId
      final idAlat = (d['id_alat'] as num?)?.toInt(); // Inisialisasi nilai idAlat
      final idPaket = (d['id_paket'] as num?)?.toInt(); // Inisialisasi nilai idPaket
      final a = idAlat != null ? alatById[idAlat] : null; // Inisialisasi nilai a
      final p = idPaket != null ? paketById[idPaket] : null; // Inisialisasi nilai p
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1; // Inisialisasi nilai qty
      final sub = (d['subtotal'] as num?)?.toDouble() ?? 0; // Inisialisasi nilai sub
      final unit = a != null // Inisialisasi nilai unit
          ? (a['harga_sewa'] as num?)?.toDouble() ?? 0 // Eksekusi pernyataan/properti program
          : (p != null // Eksekusi pernyataan/properti program
              ? (p['harga_paket'] as num?)?.toDouble() ?? 0 // Eksekusi pernyataan/properti program
              : (sub / max(1, qty))); // Eksekusi pernyataan/properti program
      detailsByTx.putIfAbsent(txId, () => []).add({ // Eksekusi pernyataan/properti program
        'id_detail': d['id_detail'], // Eksekusi pernyataan/properti program
        'id_alat': idAlat, // Eksekusi pernyataan/properti program
        'id_paket': idPaket, // Eksekusi pernyataan/properti program
        'nama_item': a?['nama_alat'] ?? p?['nama_paket'] ?? 'Item Sewa', // Eksekusi pernyataan/properti program
        'gambar_item': a?['gambar'] ?? p?['gambar'] ?? '', // Eksekusi pernyataan/properti program
        'harga_satuan': unit, // Eksekusi pernyataan/properti program
        'jumlah': qty, // Eksekusi pernyataan/properti program
        'subtotal': sub, // Eksekusi pernyataan/properti program
      });
    }

    final kondByTx = <int, List<Map<String, dynamic>>>{}; // Inisialisasi nilai kondByTx
    for (final k in kondRows) { // Perulangan untuk memproses setiap item dalam daftar
      final txId = (k['id_transaksi'] as num).toInt(); // Inisialisasi nilai txId
      kondByTx.putIfAbsent(txId, () => []).add(k); // Eksekusi pernyataan/properti program
    }

    return txRows.map((r) { // Kembalikan hasil widget/nilai dari fungsi ini
      final txId = (r['id_transaksi'] as num).toInt(); // Inisialisasi nilai txId
      final u = userById[(r['id_user'] as num).toInt()]; // Inisialisasi nilai u
      return RentalTransaction.fromJson({ // Kembalikan hasil widget/nilai dari fungsi ini
        'id_transaksi': txId, // Eksekusi pernyataan/properti program
        'id_user': r['id_user'], // Eksekusi pernyataan/properti program
        'nama_penyewa': u?['nama'] ?? 'Penyewa', // Eksekusi pernyataan/properti program
        'email_penyewa': u?['email'] ?? '', // Eksekusi pernyataan/properti program
        'tanggal_sewa': r['tanggal_sewa'], // Eksekusi pernyataan/properti program
        'durasi_hari': r['durasi_hari'], // Eksekusi pernyataan/properti program
        'total_harga': r['total_harga'], // Eksekusi pernyataan/properti program
        'status': r['status'], // Eksekusi pernyataan/properti program
        'metode_bayar': r['metode_bayar'] ?? '', // Eksekusi pernyataan/properti program
        'bukti_bayar': r['bukti_bayar'], // Eksekusi pernyataan/properti program
        'denda_nominal': r['denda_nominal'] ?? 0, // Eksekusi pernyataan/properti program
        'bukti_denda': r['bukti_denda'], // Eksekusi pernyataan/properti program
        'no_hp_penyewa': r['no_hp_penyewa'] ?? u?['no_hp'] ?? '-', // Eksekusi pernyataan/properti program
        'alamat_pengiriman': r['alamat_pengiriman'] ?? u?['alamat'] ?? '-', // Eksekusi pernyataan/properti program
        'waktu_bayar': r['waktu_bayar'], // Eksekusi pernyataan/properti program
        'created_at': r['created_at'], // Eksekusi pernyataan/properti program
        'details': detailsByTx[txId] ?? [], // Eksekusi pernyataan/properti program
        'riwayat_kondisi': kondByTx[txId] ?? [], // Eksekusi pernyataan/properti program
      });
    }).toList(); // Eksekusi pernyataan/properti program
  }

  Future<List<RentalTransaction>> fetchTransaksi(String? authToken) async { // Fungsi asynchronous yang mengembalikan Future
    final user = await _requireUser(authToken); // Inisialisasi nilai user
    final query = user['role'] == 'admin' // Inisialisasi nilai query
        ? 'transaksi_sewa?order=id_transaksi.desc' // Eksekusi pernyataan/properti program
        : 'transaksi_sewa?id_user=eq.${user['id_user']}&order=id_transaksi.desc'; // Eksekusi pernyataan/properti program
    final rows = await _getList(query); // Inisialisasi nilai rows
    return _hydrateTransactions(rows); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<RentalTransaction> createTransaksi({ // Fungsi asynchronous yang mengembalikan Future
    required String? authToken, // Parameter properti yang diterima oleh class ini
    required String tanggalSewaIso, // Parameter properti yang diterima oleh class ini
    required int durasiHari, // Parameter properti yang diterima oleh class ini
    required String noHpPenyewa, // Parameter properti yang diterima oleh class ini
    required String alamatPengiriman, // Parameter properti yang diterima oleh class ini
    required List<Map<String, dynamic>> items, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final user = await _requireUser(authToken); // Inisialisasi nilai user
    final alatRows = await _getList('alat'); // Inisialisasi nilai alatRows
    final paketRows = await _getList('paket_sewa'); // Inisialisasi nilai paketRows
    final alatById = { // Inisialisasi nilai alatById
      for (final a in alatRows) (a['id_alat'] as num).toInt(): a, // Perulangan untuk memproses setiap item dalam daftar
    };
    final paketById = { // Inisialisasi nilai paketById
      for (final p in paketRows) (p['id_paket'] as num).toInt(): p, // Perulangan untuk memproses setiap item dalam daftar
    };

    double dailySum = 0; // Eksekusi pernyataan/properti program
    final preparedDetails = <Map<String, dynamic>>[]; // Inisialisasi nilai preparedDetails

    for (final item in items) { // Perulangan untuk memproses setiap item dalam daftar
      final qty = max(1, (item['jumlah'] as num?)?.toInt() ?? 1); // Inisialisasi nilai qty
      final idAlat = (item['id_alat'] as num?)?.toInt(); // Inisialisasi nilai idAlat
      final idPaket = (item['id_paket'] as num?)?.toInt(); // Inisialisasi nilai idPaket
      if (idAlat != null) { // Pengecekan kondisi percabangan
        final a = alatById[idAlat]; // Inisialisasi nilai a
        if (a == null) throw const ApiException('Alat tidak ditemukan.'); // Pengecekan kondisi percabangan
        final stok = (a['stok'] as num).toInt(); // Inisialisasi nilai stok
        if (stok < qty) { // Pengecekan kondisi percabangan
          throw ApiException('Stok ${a['nama_alat']} tidak mencukupi.'); // Eksekusi pernyataan/properti program
        }
        final harga = (a['harga_sewa'] as num).toDouble(); // Inisialisasi nilai harga
        dailySum += harga * qty; // Eksekusi pernyataan/properti program
        preparedDetails.add({ // Eksekusi pernyataan/properti program
          'id_alat': idAlat, // Eksekusi pernyataan/properti program
          'id_paket': null, // Eksekusi pernyataan/properti program
          'jumlah': qty, // Eksekusi pernyataan/properti program
          'subtotal': harga * qty * durasiHari, // Eksekusi pernyataan/properti program
        });
        await _request( // Tunggu proses asynchronous hingga selesai
          'PATCH', // Eksekusi pernyataan/properti program
          'alat?id_alat=eq.$idAlat', // Eksekusi pernyataan/properti program
          body: {'stok': stok - qty}, // Eksekusi pernyataan/properti program
        );
      } else if (idPaket != null) { // Pengecekan kondisi percabangan
        final p = paketById[idPaket]; // Inisialisasi nilai p
        if (p == null) throw const ApiException('Paket sewa tidak ditemukan.'); // Pengecekan kondisi percabangan
        final harga = (p['harga_paket'] as num).toDouble(); // Inisialisasi nilai harga
        dailySum += harga * qty; // Eksekusi pernyataan/properti program
        preparedDetails.add({ // Eksekusi pernyataan/properti program
          'id_alat': null, // Eksekusi pernyataan/properti program
          'id_paket': idPaket, // Eksekusi pernyataan/properti program
          'jumlah': qty, // Eksekusi pernyataan/properti program
          'subtotal': harga * qty * durasiHari, // Eksekusi pernyataan/properti program
        });
      }
    }

    final totalHarga = dailySum * max(1, durasiHari); // Inisialisasi nilai totalHarga
    final insertedTx = await _request( // Inisialisasi nilai insertedTx
      'POST', // Eksekusi pernyataan/properti program
      'transaksi_sewa', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'id_user': user['id_user'], // Eksekusi pernyataan/properti program
        'tanggal_sewa': tanggalSewaIso, // Eksekusi pernyataan/properti program
        'durasi_hari': max(1, durasiHari), // Eksekusi pernyataan/properti program
        'total_harga': totalHarga, // Eksekusi pernyataan/properti program
        'status': 'belum_bayar', // Eksekusi pernyataan/properti program
        'no_hp_penyewa': noHpPenyewa, // Eksekusi pernyataan/properti program
        'alamat_pengiriman': alamatPengiriman, // Eksekusi pernyataan/properti program
      },
      preferRepresentation: true, // Eksekusi pernyataan/properti program
    ) as List<dynamic>; // Eksekusi pernyataan/properti program

    final txRow = insertedTx.first as Map<String, dynamic>; // Inisialisasi nilai txRow
    final idTransaksi = (txRow['id_transaksi'] as num).toInt(); // Inisialisasi nilai idTransaksi

    for (final det in preparedDetails) { // Perulangan untuk memproses setiap item dalam daftar
      await _request('POST', 'detail_transaksi', body: { // Tunggu proses asynchronous hingga selesai
        'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
        ...det, // Eksekusi pernyataan/properti program
      });
    }

    final hydrated = await _hydrateTransactions([txRow]); // Inisialisasi nilai hydrated
    return hydrated.first; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> uploadBuktiPembayaran({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    await _request( // Tunggu proses asynchronous hingga selesai
      'PATCH', // Eksekusi pernyataan/properti program
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'metode_bayar': metodeBayar, // Eksekusi pernyataan/properti program
        'bukti_bayar': buktiBase64, // Eksekusi pernyataan/properti program
        'waktu_bayar': DateTime.now().toIso8601String(), // Eksekusi pernyataan/properti program
        'status': 'menunggu_verifikasi', // Eksekusi pernyataan/properti program
      },
    );
  }

  Future<void> _restoreStock(int idTransaksi) async { // Fungsi asynchronous yang mengembalikan Future
    final dets = await _getList( // Inisialisasi nilai dets
      'detail_transaksi?id_transaksi=eq.$idTransaksi&id_alat=not.is.null', // Eksekusi pernyataan/properti program
    );
    for (final d in dets) { // Perulangan untuk memproses setiap item dalam daftar
      final idAlat = (d['id_alat'] as num?)?.toInt(); // Inisialisasi nilai idAlat
      final qty = (d['jumlah'] as num?)?.toInt() ?? 0; // Inisialisasi nilai qty
      if (idAlat != null && qty > 0) { // Pengecekan kondisi percabangan
        final rows = await _getList('alat?id_alat=eq.$idAlat&limit=1'); // Inisialisasi nilai rows
        if (rows.isNotEmpty) { // Pengecekan kondisi percabangan
          final currentStok = (rows.first['stok'] as num).toInt(); // Inisialisasi nilai currentStok
          await _request( // Tunggu proses asynchronous hingga selesai
            'PATCH', // Eksekusi pernyataan/properti program
            'alat?id_alat=eq.$idAlat', // Eksekusi pernyataan/properti program
            body: {'stok': currentStok + qty}, // Eksekusi pernyataan/properti program
          );
        }
      }
    }
  }

  Future<void> verifikasiPembayaran({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String keputusan, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (keputusan == 'tolak') { // Pengecekan kondisi percabangan
      await _request( // Tunggu proses asynchronous hingga selesai
        'PATCH', // Eksekusi pernyataan/properti program
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
        body: {'status': 'ditolak'}, // Eksekusi pernyataan/properti program
      );
      await _restoreStock(idTransaksi); // Tunggu proses asynchronous hingga selesai
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      await _request( // Tunggu proses asynchronous hingga selesai
        'PATCH', // Eksekusi pernyataan/properti program
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
        body: {'status': 'dipesan'}, // Eksekusi pernyataan/properti program
      );
    }
  }

  Future<void> updateKondisiAlat({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String statusKondisi, // Parameter properti yang diterima oleh class ini
    required String catatan, // Parameter properti yang diterima oleh class ini
    required String fotoBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final rows = // Inisialisasi nilai rows
        await _getList('transaksi_sewa?id_transaksi=eq.$idTransaksi&limit=1'); // Tunggu proses asynchronous hingga selesai
    if (rows.isEmpty) throw const ApiException('Transaksi tidak ditemukan.'); // Pengecekan kondisi percabangan
    final tx = rows.first; // Inisialisasi nilai tx
    final currentStatus = (tx['status'] as String?) ?? ''; // Inisialisasi nilai currentStatus

    String nextStatus; // Eksekusi pernyataan/properti program
    String stageLabel; // Eksekusi pernyataan/properti program
    double dendaNominal = 0; // Eksekusi pernyataan/properti program

    if (currentStatus == 'dipesan') { // Pengecekan kondisi percabangan
      nextStatus = 'disewa'; // Eksekusi pernyataan/properti program
      stageLabel = 'Serah Terima ($statusKondisi)'; // Eksekusi pernyataan/properti program
    } else if (currentStatus == 'disewa') { // Pengecekan kondisi percabangan
      final start = DateTime.tryParse((tx['tanggal_sewa'] as String?) ?? '') ?? // Inisialisasi nilai start
          DateTime.now(); // Eksekusi pernyataan/properti program
      final durasi = max(1, (tx['durasi_hari'] as num?)?.toInt() ?? 1); // Inisialisasi nilai durasi
      final due = start.add(Duration(days: durasi)); // Inisialisasi nilai due
      final now = DateTime.now(); // Inisialisasi nilai now
      final today = DateTime(now.year, now.month, now.day); // Inisialisasi nilai today
      final dueDay = DateTime(due.year, due.month, due.day); // Inisialisasi nilai dueDay
      final lateDays = today.difference(dueDay).inDays; // Inisialisasi nilai lateDays
      if (lateDays > 0) { // Pengecekan kondisi percabangan
        final totalHarga = (tx['total_harga'] as num).toDouble(); // Inisialisasi nilai totalHarga
        dendaNominal = ((totalHarga / durasi) * lateDays).roundToDouble(); // Eksekusi pernyataan/properti program
        nextStatus = 'menunggu_denda'; // Eksekusi pernyataan/properti program
        stageLabel = 'Pengembalian Terlambat $lateDays Hari ($statusKondisi)'; // Eksekusi pernyataan/properti program
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        nextStatus = 'dikembalikan'; // Eksekusi pernyataan/properti program
        stageLabel = 'Pengembalian ($statusKondisi)'; // Eksekusi pernyataan/properti program
      }
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      throw ApiException( // Eksekusi pernyataan/properti program
        'Status saat ini ($currentStatus) tidak dapat dimajukan melalui kamera kondisi.', // Eksekusi pernyataan/properti program
      );
    }

    final dets = // Inisialisasi nilai dets
        await _getList('detail_transaksi?id_transaksi=eq.$idTransaksi&limit=1'); // Tunggu proses asynchronous hingga selesai
    final firstAlatId = // Inisialisasi nilai firstAlatId
        dets.isNotEmpty ? (dets.first['id_alat'] as num?)?.toInt() : null; // Eksekusi pernyataan/properti program

    await _request('POST', 'riwayat_kondisi', body: { // Tunggu proses asynchronous hingga selesai
      'id_transaksi': idTransaksi, // Eksekusi pernyataan/properti program
      'id_alat': firstAlatId, // Eksekusi pernyataan/properti program
      'status_kondisi': stageLabel, // Eksekusi pernyataan/properti program
      'foto_kondisi': fotoBase64, // Eksekusi pernyataan/properti program
      'catatan': catatan, // Eksekusi pernyataan/properti program
    });

    await _request( // Tunggu proses asynchronous hingga selesai
      'PATCH', // Eksekusi pernyataan/properti program
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'status': nextStatus, // Eksekusi pernyataan/properti program
        if (nextStatus == 'menunggu_denda') 'denda_nominal': dendaNominal, // Pengecekan kondisi percabangan
      },
    );

    if (nextStatus == 'dikembalikan') { // Pengecekan kondisi percabangan
      await _restoreStock(idTransaksi); // Tunggu proses asynchronous hingga selesai
    }
  }

  Future<void> uploadBuktiDenda({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    await _request( // Tunggu proses asynchronous hingga selesai
      'PATCH', // Eksekusi pernyataan/properti program
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
      body: { // Eksekusi pernyataan/properti program
        'metode_bayar': metodeBayar, // Eksekusi pernyataan/properti program
        'bukti_denda': buktiBase64, // Eksekusi pernyataan/properti program
        'waktu_bayar': DateTime.now().toIso8601String(), // Eksekusi pernyataan/properti program
        'status': 'verifikasi_denda', // Eksekusi pernyataan/properti program
      },
    );
  }

  Future<void> verifikasiDenda({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String keputusan, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    if (keputusan == 'tolak') { // Pengecekan kondisi percabangan
      await _request( // Tunggu proses asynchronous hingga selesai
        'PATCH', // Eksekusi pernyataan/properti program
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
        body: {'status': 'menunggu_denda'}, // Eksekusi pernyataan/properti program
      );
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      await _request( // Tunggu proses asynchronous hingga selesai
        'PATCH', // Eksekusi pernyataan/properti program
        'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
        body: {'status': 'dikembalikan'}, // Eksekusi pernyataan/properti program
      );
      await _restoreStock(idTransaksi); // Tunggu proses asynchronous hingga selesai
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // Fungsi asynchronous yang mengembalikan Future
    await _request( // Tunggu proses asynchronous hingga selesai
      'PATCH', // Eksekusi pernyataan/properti program
      'transaksi_sewa?id_transaksi=eq.$idTransaksi', // Eksekusi pernyataan/properti program
      body: {'status': 'dibatalkan'}, // Eksekusi pernyataan/properti program
    );
    await _restoreStock(idTransaksi); // Tunggu proses asynchronous hingga selesai
  }

  Future<LaporanPendapatan> fetchLaporan() async { // Fungsi asynchronous yang mengembalikan Future
    final txs = await _getList('transaksi_sewa?order=tanggal_sewa.desc'); // Inisialisasi nilai txs
    final dets = await _getList('detail_transaksi'); // Inisialisasi nilai dets
    final alatRows = await _getList('alat?select=id_alat,nama_alat'); // Inisialisasi nilai alatRows
    final paketRows = await _getList('paket_sewa?select=id_paket,nama_paket'); // Inisialisasi nilai paketRows

    final alatNames = { // Inisialisasi nilai alatNames
      for (final a in alatRows) // Perulangan untuk memproses setiap item dalam daftar
        (a['id_alat'] as num).toInt(): a['nama_alat'] as String, // Eksekusi pernyataan/properti program
    };
    final paketNames = { // Inisialisasi nilai paketNames
      for (final p in paketRows) // Perulangan untuk memproses setiap item dalam daftar
        (p['id_paket'] as num).toInt(): p['nama_paket'] as String, // Eksekusi pernyataan/properti program
    };

    const paidStatuses = { // Inisialisasi nilai paidStatuses
      'dipesan', // Eksekusi pernyataan/properti program
      'disewa', // Eksekusi pernyataan/properti program
      'menunggu_denda', // Eksekusi pernyataan/properti program
      'verifikasi_denda', // Eksekusi pernyataan/properti program
      'dikembalikan', // Eksekusi pernyataan/properti program
    };

    final now = DateTime.now(); // Inisialisasi nilai now
    final currentYm = // Inisialisasi nilai currentYm
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}'; // Eksekusi pernyataan/properti program

    int totalPendapatan = 0; // Eksekusi pernyataan/properti program
    int pendapatanBulanIni = 0; // Eksekusi pernyataan/properti program
    int totalTransaksiLunas = 0; // Eksekusi pernyataan/properti program
    int totalTerlambat = 0; // Eksekusi pernyataan/properti program
    final paidTxIds = <int>{}; // Inisialisasi nilai paidTxIds

    for (final t in txs) { // Perulangan untuk memproses setiap item dalam daftar
      final st = (t['status'] as String?) ?? ''; // Inisialisasi nilai st
      final txId = (t['id_transaksi'] as num).toInt(); // Inisialisasi nilai txId
      final total = (t['total_harga'] as num).round(); // Inisialisasi nilai total
      final denda = (t['denda_nominal'] as num?)?.round() ?? 0; // Inisialisasi nilai denda
      final tgl = (t['tanggal_sewa'] as String?) ?? ''; // Inisialisasi nilai tgl

      if (paidStatuses.contains(st)) { // Pengecekan kondisi percabangan
        paidTxIds.add(txId); // Eksekusi pernyataan/properti program
        totalTransaksiLunas++; // Eksekusi pernyataan/properti program
        totalPendapatan += total + denda; // Eksekusi pernyataan/properti program
        if (tgl.startsWith(currentYm)) { // Pengecekan kondisi percabangan
          pendapatanBulanIni += total + denda; // Eksekusi pernyataan/properti program
        }
      }
      if (st == 'menunggu_denda' || st == 'verifikasi_denda' || denda > 0) { // Pengecekan kondisi percabangan
        totalTerlambat++; // Eksekusi pernyataan/properti program
      } else if (st == 'disewa') { // Pengecekan kondisi percabangan
        final start = DateTime.tryParse(tgl); // Inisialisasi nilai start
        final durasi = max(1, (t['durasi_hari'] as num?)?.toInt() ?? 1); // Inisialisasi nilai durasi
        if (start != null && // Pengecekan kondisi percabangan
            now.difference(start.add(Duration(days: durasi))).inDays > 0) { // Eksekusi pernyataan/properti program
          totalTerlambat++; // Eksekusi pernyataan/properti program
        }
      }
    }

    final itemStats = <String, ({int unit, Set<int> orders, int omzet})>{}; // Inisialisasi nilai itemStats
    for (final d in dets) { // Perulangan untuk memproses setiap item dalam daftar
      final txId = (d['id_transaksi'] as num).toInt(); // Inisialisasi nilai txId
      if (!paidTxIds.contains(txId)) continue; // Pengecekan kondisi percabangan
      final idAlat = (d['id_alat'] as num?)?.toInt(); // Inisialisasi nilai idAlat
      final idPaket = (d['id_paket'] as num?)?.toInt(); // Inisialisasi nilai idPaket
      final name = idAlat != null // Inisialisasi nilai name
          ? (alatNames[idAlat] ?? 'Alat') // Eksekusi pernyataan/properti program
          : (paketNames[idPaket] ?? 'Paket'); // Eksekusi pernyataan/properti program
      final qty = (d['jumlah'] as num?)?.toInt() ?? 1; // Inisialisasi nilai qty
      final sub = (d['subtotal'] as num?)?.round() ?? 0; // Inisialisasi nilai sub
      final prev = itemStats[name] ?? (unit: 0, orders: <int>{}, omzet: 0); // Inisialisasi nilai prev
      prev.orders.add(txId); // Eksekusi pernyataan/properti program
      itemStats[name] = ( // Eksekusi pernyataan/properti program
        unit: prev.unit + qty, // Eksekusi pernyataan/properti program
        orders: prev.orders, // Eksekusi pernyataan/properti program
        omzet: prev.omzet + sub, // Eksekusi pernyataan/properti program
      );
    }

    final topItems = itemStats.entries // Inisialisasi nilai topItems
        .map((e) => TopRentedItem( // Eksekusi pernyataan/properti program
              namaItem: e.key, // Eksekusi pernyataan/properti program
              totalUnit: e.value.unit, // Eksekusi pernyataan/properti program
              totalOrder: e.value.orders.length, // Eksekusi pernyataan/properti program
              totalOmzet: e.value.omzet, // Eksekusi pernyataan/properti program
            ))
        .toList() // Eksekusi pernyataan/properti program
      ..sort((a, b) => b.totalOmzet.compareTo(a.totalOmzet)); // Eksekusi pernyataan/properti program

    return LaporanPendapatan( // Kembalikan hasil widget/nilai dari fungsi ini
      totalPendapatan: totalPendapatan, // Eksekusi pernyataan/properti program
      pendapatanBulanIni: pendapatanBulanIni, // Eksekusi pernyataan/properti program
      totalTransaksiLunas: totalTransaksiLunas, // Eksekusi pernyataan/properti program
      totalTerlambat: totalTerlambat, // Eksekusi pernyataan/properti program
      topItems: topItems, // Eksekusi pernyataan/properti program
    );
  }

  Future<int> fetchUnrepliedChatCount(String? authToken) async { // Fungsi asynchronous yang mengembalikan Future
    final res = await fetchChatThreads(authToken); // Inisialisasi nilai res
    return res.unrepliedTotal; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<({int unrepliedTotal, List<ChatThreadSummary> threads})> // Fungsi asynchronous yang mengembalikan Future
      fetchChatThreads(String? authToken) async { // Eksekusi pernyataan/properti program
    final user = await _requireUser(authToken); // Inisialisasi nilai user
    final myId = (user['id_user'] as num).toInt(); // Inisialisasi nilai myId
    final isAdmin = user['role'] == 'admin'; // Inisialisasi nilai isAdmin
    final users = await _getList('users?select=id_user,nama,email,role,no_hp'); // Inisialisasi nilai users
    final msgs = await _getList('pesan_chat?order=id_chat.asc'); // Inisialisasi nilai msgs

    final userById = { // Inisialisasi nilai userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // Perulangan untuk memproses setiap item dalam daftar
    };

    if (!isAdmin) { // Pengecekan kondisi percabangan
      final admin = users.firstWhere( // Inisialisasi nilai admin
        (u) => u['role'] == 'admin', // Eksekusi pernyataan/properti program
        orElse: () => {'id_user': 1, 'nama': 'Admin', 'email': '', 'no_hp': ''}, // Eksekusi pernyataan/properti program
      );
      final adminId = (admin['id_user'] as num).toInt(); // Inisialisasi nilai adminId
      final myMsgs = msgs.where((m) { // Inisialisasi nilai myMsgs
        final s = (m['id_pengirim'] as num).toInt(); // Inisialisasi nilai s
        final r = (m['id_penerima'] as num).toInt(); // Inisialisasi nilai r
        return (s == myId && r == adminId) || (s == adminId && r == myId); // Kembalikan hasil widget/nilai dari fungsi ini
      }).toList(); // Eksekusi pernyataan/properti program
      final unreplied = // Inisialisasi nilai unreplied
          myMsgs.isNotEmpty && (myMsgs.last['id_pengirim'] as num).toInt() != myId // Eksekusi pernyataan/properti program
              ? 1 // Eksekusi pernyataan/properti program
              : 0; // Eksekusi pernyataan/properti program
      return ( // Kembalikan hasil widget/nilai dari fungsi ini
        unrepliedTotal: unreplied, // Eksekusi pernyataan/properti program
        threads: myMsgs.isEmpty // Eksekusi pernyataan/properti program
            ? <ChatThreadSummary>[] // Eksekusi pernyataan/properti program
            : [ // Eksekusi pernyataan/properti program
                ChatThreadSummary( // Eksekusi pernyataan/properti program
                  idUser: adminId, // Eksekusi pernyataan/properti program
                  nama: (admin['nama'] as String?) ?? 'Admin', // Eksekusi pernyataan/properti program
                  email: (admin['email'] as String?) ?? '', // Eksekusi pernyataan/properti program
                  noHp: (admin['no_hp'] as String?) ?? '', // Eksekusi pernyataan/properti program
                  pesanTerakhir: (myMsgs.last['pesan'] as String?) ?? '', // Eksekusi pernyataan/properti program
                  waktuTerakhir: myMsgs.last['waktu'] as String?, // Eksekusi pernyataan/properti program
                  unrepliedCount: unreplied, // Eksekusi pernyataan/properti program
                ),
              ],
      );
    }

    final threads = <ChatThreadSummary>[]; // Inisialisasi nilai threads
    int totalUnreplied = 0; // Eksekusi pernyataan/properti program
    for (final u in users) { // Perulangan untuk memproses setiap item dalam daftar
      if (u['role'] == 'admin') continue; // Pengecekan kondisi percabangan
      final uid = (u['id_user'] as num).toInt(); // Inisialisasi nilai uid
      final conv = msgs.where((m) { // Inisialisasi nilai conv
        final s = (m['id_pengirim'] as num).toInt(); // Inisialisasi nilai s
        final r = (m['id_penerima'] as num).toInt(); // Inisialisasi nilai r
        return s == uid || r == uid; // Kembalikan hasil widget/nilai dari fungsi ini
      }).toList(); // Eksekusi pernyataan/properti program
      if (conv.isEmpty) continue; // Pengecekan kondisi percabangan
      final last = conv.last; // Inisialisasi nilai last
      final senderRole = // Inisialisasi nilai senderRole
          userById[(last['id_pengirim'] as num).toInt()]?['role'] ?? ''; // Eksekusi pernyataan/properti program
      final unreplied = senderRole == 'penyewa' ? 1 : 0; // Inisialisasi nilai unreplied
      totalUnreplied += unreplied; // Eksekusi pernyataan/properti program
      threads.add( // Eksekusi pernyataan/properti program
        ChatThreadSummary( // Eksekusi pernyataan/properti program
          idUser: uid, // Eksekusi pernyataan/properti program
          nama: (u['nama'] as String?) ?? 'Penyewa', // Eksekusi pernyataan/properti program
          email: (u['email'] as String?) ?? '', // Eksekusi pernyataan/properti program
          noHp: (u['no_hp'] as String?) ?? '', // Eksekusi pernyataan/properti program
          pesanTerakhir: (last['pesan'] as String?) ?? '', // Eksekusi pernyataan/properti program
          waktuTerakhir: last['waktu'] as String?, // Eksekusi pernyataan/properti program
          unrepliedCount: unreplied, // Eksekusi pernyataan/properti program
        ),
      );
    }
    return (unrepliedTotal: totalUnreplied, threads: threads); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future< // Fungsi asynchronous yang mengembalikan Future
      ({
        int unrepliedTotal, // Eksekusi pernyataan/properti program
        AppUser? partner, // Eksekusi pernyataan/properti program
        List<ChatMessage> messages, // Eksekusi pernyataan/properti program
      })> fetchChatMessages({ // Eksekusi pernyataan/properti program
    required String? authToken, // Parameter properti yang diterima oleh class ini
    int? partnerId, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    final user = await _requireUser(authToken); // Inisialisasi nilai user
    final myId = (user['id_user'] as num).toInt(); // Inisialisasi nilai myId
    final isAdmin = user['role'] == 'admin'; // Inisialisasi nilai isAdmin
    final users = await _getList('users?select=id_user,nama,email,role,no_hp,alamat'); // Inisialisasi nilai users
    final userById = { // Inisialisasi nilai userById
      for (final u in users) (u['id_user'] as num).toInt(): u, // Perulangan untuk memproses setiap item dalam daftar
    };

    Map<String, dynamic>? partnerRow; // Eksekusi pernyataan/properti program
    if (!isAdmin) { // Pengecekan kondisi percabangan
      partnerRow = users.firstWhere( // Eksekusi pernyataan/properti program
        (u) => u['role'] == 'admin', // Eksekusi pernyataan/properti program
        orElse: () => <String, dynamic>{}, // Eksekusi pernyataan/properti program
      );
      if (partnerRow.isEmpty) partnerRow = null; // Pengecekan kondisi percabangan
    } else if (partnerId != null && partnerId > 0) { // Pengecekan kondisi percabangan
      partnerRow = userById[partnerId]; // Eksekusi pernyataan/properti program
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      partnerRow = users.firstWhere( // Eksekusi pernyataan/properti program
        (u) => u['role'] == 'penyewa', // Eksekusi pernyataan/properti program
        orElse: () => <String, dynamic>{}, // Eksekusi pernyataan/properti program
      );
      if (partnerRow.isEmpty) partnerRow = null; // Pengecekan kondisi percabangan
    }

    final pid = (partnerRow?['id_user'] as num?)?.toInt(); // Inisialisasi nilai pid
    final allMsgs = await _getList('pesan_chat?order=id_chat.asc'); // Inisialisasi nilai allMsgs
    final conv = pid == null // Inisialisasi nilai conv
        ? <Map<String, dynamic>>[] // Eksekusi pernyataan/properti program
        : allMsgs.where((m) { // Eksekusi pernyataan/properti program
            final s = (m['id_pengirim'] as num).toInt(); // Inisialisasi nilai s
            final r = (m['id_penerima'] as num).toInt(); // Inisialisasi nilai r
            return (s == myId && r == pid) || (s == pid && r == myId); // Kembalikan hasil widget/nilai dari fungsi ini
          }).toList(); // Eksekusi pernyataan/properti program

    final chatMsgs = conv.map((m) { // Inisialisasi nilai chatMsgs
      final s = (m['id_pengirim'] as num).toInt(); // Inisialisasi nilai s
      final sender = userById[s]; // Inisialisasi nilai sender
      return ChatMessage.fromJson({ // Kembalikan hasil widget/nilai dari fungsi ini
        'id_chat': m['id_chat'], // Eksekusi pernyataan/properti program
        'id_pengirim': s, // Eksekusi pernyataan/properti program
        'id_penerima': m['id_penerima'], // Eksekusi pernyataan/properti program
        'nama_pengirim': sender?['nama'] ?? 'User', // Eksekusi pernyataan/properti program
        'role_pengirim': sender?['role'] ?? 'penyewa', // Eksekusi pernyataan/properti program
        'pesan': m['pesan'], // Eksekusi pernyataan/properti program
        'waktu': m['waktu'], // Eksekusi pernyataan/properti program
      });
    }).toList(); // Eksekusi pernyataan/properti program

    final threadSummary = await fetchChatThreads(authToken); // Inisialisasi nilai threadSummary
    return ( // Kembalikan hasil widget/nilai dari fungsi ini
      unrepliedTotal: threadSummary.unrepliedTotal, // Eksekusi pernyataan/properti program
      partner: partnerRow != null ? AppUser.fromJson(partnerRow) : null, // Eksekusi pernyataan/properti program
      messages: chatMsgs, // Eksekusi pernyataan/properti program
    );
  }

  Future<void> sendChatMessage({ // Fungsi asynchronous yang mengembalikan Future
    required String? authToken, // Parameter properti yang diterima oleh class ini
    required String pesan, // Parameter properti yang diterima oleh class ini
    int? idPenerima, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    final user = await _requireUser(authToken); // Inisialisasi nilai user
    final myId = (user['id_user'] as num).toInt(); // Inisialisasi nilai myId
    int? targetId = idPenerima; // Eksekusi pernyataan/properti program
    if (targetId == null || targetId <= 0) { // Pengecekan kondisi percabangan
      final users = await _getList('users?select=id_user,role'); // Inisialisasi nilai users
      final targetRole = user['role'] == 'admin' ? 'penyewa' : 'admin'; // Inisialisasi nilai targetRole
      final match = users.firstWhere( // Inisialisasi nilai match
        (u) => u['role'] == targetRole, // Eksekusi pernyataan/properti program
        orElse: () => <String, dynamic>{}, // Eksekusi pernyataan/properti program
      );
      targetId = (match['id_user'] as num?)?.toInt(); // Eksekusi pernyataan/properti program
    }
    if (targetId == null) { // Pengecekan kondisi percabangan
      throw const ApiException('Penerima chat tidak ditemukan.'); // Eksekusi pernyataan/properti program
    }
    await _request('POST', 'pesan_chat', body: { // Tunggu proses asynchronous hingga selesai
      'id_pengirim': myId, // Eksekusi pernyataan/properti program
      'id_penerima': targetId, // Eksekusi pernyataan/properti program
      'pesan': pesan.trim(), // Eksekusi pernyataan/properti program
    });
  }
}
