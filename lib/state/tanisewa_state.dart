import 'dart:async'; // ambil modul dart:async
import 'dart:convert'; // ambil modul dart:convert

import 'package:flutter/material.dart'; // ambil modul material.dart

import '../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../services/local_storage.dart'; // ambil modul local_storage.dart
import '../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart

class TaniSewaAssets { // cetakan data TaniSewaAssets
  TaniSewaAssets._(); // jalankan perintah ini

  static const String traktor = 'assets/images/img_01_traktor_tangan_quick_g1000.jpg'; // jalankan perintah ini
  static const String fotoAwal = 'assets/images/img_02_foto_kondisi_awal.jpg'; // jalankan perintah ini
  static const String paketPanen = 'assets/images/img_03_paket_panen.jpg'; // jalankan perintah ini
  static const String pompaAir = 'assets/images/img_04_pompa_air_3_dim.jpg'; // jalankan perintah ini
  static const String sprayer = 'assets/images/img_05_sprayer_elektrik_16l.jpg'; // jalankan perintah ini
  static const String cultivator = 'assets/images/img_06_cultivator_mini.jpg'; // jalankan perintah ini
  static const String perontokPadi = 'assets/images/img_07_mesin_perontok_padi.jpg'; // jalankan perintah ini
  static const String potongRumput = 'assets/images/img_08_mesin_potong_rumput.jpg'; // jalankan perintah ini
  static const String fotoAkhir = 'assets/images/img_09_foto_akhir_selesai.jpg'; // jalankan perintah ini

  /// Maps known master upload filenames to local bundled assets for instant zero-latency display.
  static String? matchBundledAsset(String rawSource) { // jalankan perintah ini
    final lower = rawSource.trim().toLowerCase(); // siapkan variabel lower
    for (final asset in const [ // ulang untuk semua data di daftar
      traktor, // jalankan perintah ini
      fotoAwal, // jalankan perintah ini
      paketPanen, // jalankan perintah ini
      pompaAir, // jalankan perintah ini
      sprayer, // jalankan perintah ini
      cultivator, // jalankan perintah ini
      perontokPadi, // jalankan perintah ini
      potongRumput, // jalankan perintah ini
      fotoAkhir, // jalankan perintah ini
    ]) { // jalankan perintah ini
      final fileName = asset.split('/').last.toLowerCase(); // siapkan variabel fileName
      if (lower.endsWith(fileName)) { // cek kondisi sebelum lanjut
        return asset; // kirim hasil baliknya
      }
    }
    return null; // kirim hasil baliknya
  }
}

class TaniSewaState extends ChangeNotifier { // pengatur tampilan untuk TaniSewa
  static const String _sessionKey = 'tanisewa_session_v3'; // jalankan perintah ini
  static const String _baseUrlKey = 'tanisewa_api_url_v3'; // jalankan perintah ini

  final LocalStorageAdapter _storage; // siapkan variabel data
  final TaniSewaApiClient api; // siapkan variabel data
  final bool enableRealtimePolling; // siapkan variabel data

  AppUser? _currentUser; // jalankan perintah ini
  bool _rememberSession = true; // jalankan perintah ini
  bool isBusy = false; // jalankan perintah ini
  String? lastError; // jalankan perintah ini
  String? _pendingNotification; // jalankan perintah ini

  Timer? _realtimeTimer; // jalankan perintah ini
  bool _pollingInFlight = false; // jalankan perintah ini
  int _pollTick = 0; // jalankan perintah ini

  List<KategoriAlat> _kategoriList = []; // jalankan perintah ini
  List<CatalogItem> _alatList = []; // jalankan perintah ini
  List<CatalogItem> _paketList = []; // jalankan perintah ini
  List<CartEntry> _cart = []; // jalankan perintah ini
  List<RentalTransaction> _transactions = []; // jalankan perintah ini
  LaporanPendapatan? _laporan; // jalankan perintah ini

  // Chat state (real pesan_chat table) & unreplied incoming badge
  int _unrepliedChatCount = 0; // jalankan perintah ini
  List<ChatThreadSummary> _chatThreads = []; // jalankan perintah ini
  AppUser? _activeChatPartner; // jalankan perintah ini
  int? selectedChatPartnerId; // jalankan perintah ini
  List<ChatMessage> _messages = []; // jalankan perintah ini

  // Navigation context state
  String? selectedCatalogItemId; // jalankan perintah ini
  int? selectedTransactionId; // jalankan perintah ini
  ItemType selectedMasterTab = ItemType.alat; // jalankan perintah ini
  CatalogItem? editingCatalogItem; // jalankan perintah ini
  ItemType initialFormItemType = ItemType.alat; // jalankan perintah ini
  List<OrderItemSnapshot> pendingCheckoutItems = []; // jalankan perintah ini
  bool pendingCheckoutFromCart = true; // jalankan perintah ini

  TaniSewaState({ // jalankan perintah ini
    LocalStorageAdapter? storage, // jalankan perintah ini
    TaniSewaApiClient? apiClient, // jalankan perintah ini
    this.enableRealtimePolling = true, // data wajib yang diterima bagian ini
  })  : _storage = storage ?? createLocalStorage(), // isi nilai untuk })
        api = apiClient ?? TaniSewaApiClient(); // jalankan perintah ini

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _stopRealtimeSync(); // jalankan perintah ini
    super.dispose(); // jalankan pembersihan halaman
  }

  // Getters
  AppUser? get currentUser => _currentUser; // jalankan perintah ini
  bool get rememberSession => _rememberSession; // jalankan perintah ini
  String get apiBaseUrl => api.baseUrl; // jalankan perintah ini
  int get unrepliedChatCount => _unrepliedChatCount; // jalankan perintah ini
  LaporanPendapatan? get laporan => _laporan; // jalankan perintah ini

  String? consumeNotification() { // jalankan perintah ini
    final msg = _pendingNotification; // siapkan variabel msg
    _pendingNotification = null; // jalankan perintah ini
    return msg; // kirim hasil baliknya
  }

  List<KategoriAlat> get kategoriList => List.unmodifiable(_kategoriList); // jalankan perintah ini
  List<CatalogItem> get alatList => List.unmodifiable(_alatList); // jalankan perintah ini
  List<CatalogItem> get paketList => List.unmodifiable(_paketList); // jalankan perintah ini
  List<CatalogItem> get catalog => [..._paketList, ..._alatList]; // jalankan perintah ini

  List<CartEntry> get cart => List.unmodifiable(_cart); // jalankan perintah ini
  List<RentalTransaction> get transactions => List.unmodifiable(_transactions); // jalankan perintah ini

  List<ChatThreadSummary> get chatThreads => List.unmodifiable(_chatThreads); // jalankan perintah ini
  AppUser? get activeChatPartner => _activeChatPartner; // jalankan perintah ini
  List<ChatMessage> get messages => List.unmodifiable(_messages); // jalankan perintah ini

  String resolveImageUrl(String? source) => api.resolveMediaUrl(source); // jalankan perintah ini

  CatalogItem? findCatalogItem(String? id) { // jalankan perintah ini
    final all = catalog; // siapkan variabel all
    if (all.isEmpty) return null; // cek kalau isiannya masih kosong
    if (id == null) return all.first; // cek kalau datanya belum ada
    for (final item in all) { // ulang untuk semua data di daftar
      if (item.id == id) return item; // cek kondisi sebelum lanjut
    }
    return all.first; // kirim hasil baliknya
  }

  RentalTransaction? findTransaction(int? idTransaksi) { // jalankan perintah ini
    if (idTransaksi != null) { // cek kalau datanya sudah ada
      for (final tx in _transactions) { // ulang untuk semua data di daftar
        if (tx.idTransaksi == idTransaksi) return tx; // cek kondisi sebelum lanjut
      }
    }
    return _transactions.isNotEmpty ? _transactions.first : null; // kirim hasil baliknya
  }

  // Cart computed getters
  int get cartItemCount => _cart.length; // jalankan perintah ini

  int get checkedCartUnits { // jalankan perintah ini
    int total = 0; // jalankan perintah ini
    for (final entry in _cart) { // ulang untuk semua data di daftar
      if (entry.checked) total += entry.quantity; // cek kondisi sebelum lanjut
    }
    return total; // kirim hasil baliknya
  }

  int get checkedCartDailyTotal { // jalankan perintah ini
    int total = 0; // jalankan perintah ini
    for (final entry in _cart) { // ulang untuk semua data di daftar
      if (!entry.checked) continue; // cek kondisi sebelum lanjut
      final item = findCatalogItem(entry.itemId); // cari data alat atau paket yang dipilih
      if (item != null) { // cek kalau datanya sudah ada
        total += item.unitDailyRate * entry.quantity; // jalankan perintah ini
      }
    }
    return total; // kirim hasil baliknya
  }

  bool get areAllCartChecked => // jalankan perintah ini
      _cart.isNotEmpty && _cart.every((entry) => entry.checked); // jalankan perintah ini

  // Admin dashboard stats
  int get totalMasterAlatCount => _alatList.length; // jalankan perintah ini
  int get totalMasterPaketCount => _paketList.length; // jalankan perintah ini

  int get countMenungguVerifikasi => _transactions // jalankan perintah ini
      .where((t) => // jalankan perintah ini
          t.status == TxStatus.menungguVerifikasi || // jalankan perintah ini
          t.status == TxStatus.verifikasiDenda) // jalankan perintah ini
      .length; // jalankan perintah ini

  int get countDipesan => // jalankan perintah ini
      _transactions.where((t) => t.status == TxStatus.dipesan).length; // jalankan perintah ini

  int get countDisewa => // jalankan perintah ini
      _transactions.where((t) => t.status == TxStatus.disewa).length; // jalankan perintah ini

  int get countDikembalikan => // jalankan perintah ini
      _transactions.where((t) => t.status == TxStatus.dikembalikan).length; // jalankan perintah ini

  int get countTerlambat => _transactions // jalankan perintah ini
      .where((t) => // jalankan perintah ini
          t.isOverdue || // jalankan perintah ini
          t.status == TxStatus.menungguDenda || // jalankan perintah ini
          t.status == TxStatus.verifikasiDenda) // jalankan perintah ini
      .length; // jalankan perintah ini

  int get totalPendapatanLunas => _transactions // jalankan perintah ini
      .where((t) => t.status.isPaidAndVerified) // jalankan perintah ini
      .fold<int>(0, (acc, t) => acc + t.totalAmount + t.dendaNominal); // jalankan perintah ini

  List<RentalTransaction> get paymentVerificationQueue => _transactions // jalankan perintah ini
      .where((t) => // jalankan perintah ini
          t.status == TxStatus.menungguVerifikasi || // jalankan perintah ini
          t.status == TxStatus.verifikasiDenda) // jalankan perintah ini
      .toList(); // jalankan perintah ini

  List<RentalTransaction> get conditionPhotoQueue => _transactions // jalankan perintah ini
      .where( // jalankan perintah ini
          (t) => t.status == TxStatus.dipesan || t.status == TxStatus.disewa) // jalankan perintah ini
      .toList(); // jalankan perintah ini

  List<RentalTransaction> get adminActionQueue => [ // jalankan perintah ini
        ...paymentVerificationQueue, // jalankan perintah ini
        ...conditionPhotoQueue, // jalankan perintah ini
      ];

  String _cartKeyForUser(int idUser) => 'tanisewa_cart_user_$idUser'; // jalankan perintah ini

  // Automatic Real-Time Background Sync (every 2.5 seconds while logged in)
  void _startRealtimeSync() { // jalankan perintah ini
    _stopRealtimeSync(); // jalankan perintah ini
    if (!enableRealtimePolling || _currentUser == null) return; // cek kalau datanya belum ada
    _realtimeTimer = Timer.periodic( // jalankan perintah ini
      const Duration(milliseconds: 2500), // siapkan variabel data
      (_) => unawaited(_pollRealtimeSilent()), // jalankan perintah ini
    );
  }

  void _stopRealtimeSync() { // jalankan perintah ini
    _realtimeTimer?.cancel(); // jalankan perintah ini
    _realtimeTimer = null; // jalankan perintah ini
  }

  Future<void> _pollRealtimeSilent() async { // proses yang menunggu hasil dari server atau perangkat
    if (_pollingInFlight || _currentUser == null || isBusy) return; // cek kalau datanya belum ada
    _pollingInFlight = true; // jalankan perintah ini
    try { // coba jalankan proses berikut
      _pollTick++; // jalankan perintah ini
      final futures = <Future<void>>[ // siapkan variabel futures
        _silentRefreshTransaksi(), // jalankan perintah ini
        _silentRefreshChatBadge(), // jalankan perintah ini
        // Refresh catalog every 3rd tick (~7.5s) to sync live stock & Admin edits
        if (_pollTick % 3 == 0) _silentRefreshKatalog(), // cek kondisi sebelum lanjut
      ];
      await Future.wait(futures); // tunggu sampai prosesnya selesai
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    } catch (_) { // tangkap pesan gagalnya kalau error
      // Ignore transient background poll errors
    } finally { // tetap jalankan bagian ini setelah selesai
      _pollingInFlight = false; // jalankan perintah ini
    }
  }

  Future<void> _silentRefreshTransaksi() async { // proses yang menunggu hasil dari server atau perangkat
    if (_currentUser == null) return; // cek kalau datanya belum ada
    final previousStatuses = { // siapkan variabel previousStatuses
      for (final t in _transactions) t.idTransaksi: t.status, // ulang untuk semua data di daftar
    };
    final previousKondisiCounts = { // siapkan variabel previousKondisiCounts
      for (final t in _transactions) // ulang untuk semua data di daftar
        t.idTransaksi: t.riwayatKondisi.length, // isi nilai untuk t.idTransaksi
    };
    final next = await api.fetchTransaksi(); // siapkan variabel next
    if (_transactions.isNotEmpty) { // cek kondisi sebelum lanjut
      for (final t in next) { // ulang untuk semua data di daftar
        final oldStatus = previousStatuses[t.idTransaksi]; // siapkan variabel oldStatus
        final oldKondisi = previousKondisiCounts[t.idTransaksi] ?? 0; // siapkan variabel oldKondisi
        if (oldStatus != null && oldStatus != t.status) { // cek kalau datanya sudah ada
          _pendingNotification = // jalankan perintah ini
              'Status Sewa #${t.code} diperbarui menjadi "${t.status.badgeLabel}".'; // teks yang dikirim atau ditampilkan
          break; // jalankan perintah ini
        } else if (t.riwayatKondisi.length > oldKondisi) { // cek kondisi sebelum lanjut
          _pendingNotification = // jalankan perintah ini
              'Foto kondisi alat untuk Sewa #${t.code} baru saja diunggah!'; // teks yang dikirim atau ditampilkan
          break; // jalankan perintah ini
        } else if (oldStatus == null && // cek kalau datanya belum ada
            _currentUser?.role == UserRole.admin) { // jalankan perintah ini
          _pendingNotification = // jalankan perintah ini
              'Pesanan baru #${t.code} dari ${t.tenantName} masuk!'; // teks yang dikirim atau ditampilkan
          break; // jalankan perintah ini
        }
      }
    }
    _transactions = next; // jalankan perintah ini
  }

  Future<void> _silentRefreshChatBadge() async { // proses yang menunggu hasil dari server atau perangkat
    if (_currentUser == null) return; // cek kalau datanya belum ada
    final prev = _unrepliedChatCount; // siapkan variabel prev
    final next = await api.fetchUnrepliedChatCount(); // siapkan variabel next
    if (next > prev && _pendingNotification == null) { // cek kalau datanya belum ada
      _pendingNotification = 'Ada pesan chat konsultasi baru masuk!'; // jalankan perintah ini
    }
    _unrepliedChatCount = next; // jalankan perintah ini
  }

  Future<void> _silentRefreshKatalog() async { // proses yang menunggu hasil dari server atau perangkat
    final res = await api.fetchKatalog(); // siapkan variabel res
    _kategoriList = res.kategori; // jalankan perintah ini
    _alatList = res.alat; // jalankan perintah ini
    _paketList = res.paket; // jalankan perintah ini
    final validIds = catalog.map((e) => e.id).toSet(); // siapkan variabel validIds
    _cart.removeWhere((c) => !validIds.contains(c.itemId)); // jalankan perintah ini
  }

  // Initialization & Server Config
  Future<void> initialize() async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      final savedUrl = await _storage.read(_baseUrlKey); // siapkan variabel savedUrl
      if (savedUrl != null && savedUrl.trim().isNotEmpty) { // cek kalau datanya sudah ada
        api.baseUrl = savedUrl; // jalankan perintah ini
      }

      final rawSession = await _storage.read(_sessionKey); // siapkan variabel rawSession
      if (rawSession != null && rawSession.isNotEmpty) { // cek kalau datanya sudah ada
        final decoded = jsonDecode(rawSession) as Map<String, dynamic>; // siapkan variabel decoded
        final token = decoded['token'] as String?; // siapkan variabel token
        if (token != null && token.isNotEmpty) { // cek kalau datanya sudah ada
          api.authToken = token; // jalankan perintah ini
          try { // coba jalankan proses berikut
            final me = await api.fetchMe(); // siapkan variabel me
            _currentUser = me; // jalankan perintah ini
            await _loadUserCart(me.idUser); // tunggu sampai prosesnya selesai
            await refreshAllData(); // tunggu sampai prosesnya selesai
            _startRealtimeSync(); // jalankan perintah ini
          } catch (_) { // tangkap pesan gagalnya kalau error
            api.authToken = null; // jalankan perintah ini
            await _storage.delete(_sessionKey); // tunggu sampai prosesnya selesai
          }
        }
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        try { // coba jalankan proses berikut
          await refreshKatalog(); // tunggu sampai prosesnya selesai
        } catch (_) {} // tangkap pesan gagalnya kalau error
      }
    } catch (_) {} // tangkap pesan gagalnya kalau error
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<void> updateServerBaseUrl(String newUrl) async { // proses yang menunggu hasil dari server atau perangkat
    api.baseUrl = newUrl; // jalankan perintah ini
    await _storage.write(_baseUrlKey, api.baseUrl); // tunggu sampai prosesnya selesai
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<Map<String, dynamic>> testServerConnection() async { // proses yang menunggu hasil dari server atau perangkat
    return api.checkHealth(); // kirim hasil baliknya
  }

  Future<void> _saveSession(String token, AppUser user) async { // proses yang menunggu hasil dari server atau perangkat
    if (_rememberSession) { // cek kondisi sebelum lanjut
      await _storage.write( // tunggu sampai prosesnya selesai
        _sessionKey, // jalankan perintah ini
        jsonEncode({'token': token, 'user': user.toJson()}), // isi nilai untuk jsonEncode({'token'
      );
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      await _storage.delete(_sessionKey); // tunggu sampai prosesnya selesai
    }
  }

  Future<void> _loadUserCart(int idUser) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      final raw = await _storage.read(_cartKeyForUser(idUser)); // siapkan variabel raw
      if (raw == null || raw.isEmpty) { // cek kalau isiannya masih kosong
        _cart = []; // jalankan perintah ini
        return; // jalankan perintah ini
      }
      final list = jsonDecode(raw) as List<dynamic>; // siapkan variabel list
      _cart = list // jalankan perintah ini
          .map((e) => CartEntry.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
          .toList(); // jalankan perintah ini
    } catch (_) { // tangkap pesan gagalnya kalau error
      _cart = []; // jalankan perintah ini
    }
  }

  Future<void> _persistUserCart() async { // proses yang menunggu hasil dari server atau perangkat
    final uid = _currentUser?.idUser; // siapkan variabel uid
    if (uid == null) return; // cek kalau datanya belum ada
    await _storage.write( // tunggu sampai prosesnya selesai
      _cartKeyForUser(uid), // jalankan perintah ini
      jsonEncode(_cart.map((e) => e.toJson()).toList()), // jalankan perintah ini
    );
  }

  // Data Refresh Methods
  Future<void> refreshAllData() async { // proses yang menunggu hasil dari server atau perangkat
    await Future.wait([ // tunggu sampai prosesnya selesai
      refreshKatalog(), // jalankan perintah ini
      if (_currentUser != null) refreshTransaksi(), // cek kalau datanya sudah ada
      if (_currentUser != null) refreshChatBadge(), // cek kalau datanya sudah ada
      if (_currentUser?.role == UserRole.admin) refreshLaporan(), // cek apakah yang masuk itu admin
    ]);
  }

  Future<void> refreshLaporan() async { // proses yang menunggu hasil dari server atau perangkat
    if (_currentUser?.role != UserRole.admin) return; // cek apakah yang masuk itu admin
    try { // coba jalankan proses berikut
      _laporan = await api.fetchLaporan(); // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }

  Future<void> refreshKatalog() async { // proses yang menunggu hasil dari server atau perangkat
    await _silentRefreshKatalog(); // tunggu sampai prosesnya selesai
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<void> refreshTransaksi() async { // proses yang menunggu hasil dari server atau perangkat
    await _silentRefreshTransaksi(); // tunggu sampai prosesnya selesai
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<void> refreshChatBadge() async { // proses yang menunggu hasil dari server atau perangkat
    if (_currentUser == null) return; // cek kalau datanya belum ada
    try { // coba jalankan proses berikut
      _unrepliedChatCount = await api.fetchUnrepliedChatCount(); // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }

  // Auth Actions
  void setRememberSession(bool val) { // jalankan perintah ini
    _rememberSession = val; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<AppUser> login({ // proses yang menunggu hasil dari server atau perangkat
    required String email, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    String? expectedRole, // jalankan perintah ini
    bool remember = true, // jalankan perintah ini
  }) async { // jalankan perintah ini
    _rememberSession = remember; // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    lastError = null; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      final res = await api.login( // siapkan variabel res
        email: email, // isi nilai untuk email
        password: password, // isi nilai untuk password
        expectedRole: expectedRole, // isi nilai untuk expectedRole
      );
      _currentUser = res.user; // jalankan perintah ini
      await _saveSession(res.token, res.user); // tunggu sampai prosesnya selesai
      await _loadUserCart(res.user.idUser); // tunggu sampai prosesnya selesai
      await refreshAllData(); // tunggu sampai prosesnya selesai
      _startRealtimeSync(); // jalankan perintah ini
      return res.user; // kirim hasil baliknya
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<AppUser> registerPenyewa({ // proses yang menunggu hasil dari server atau perangkat
    required String name, // data wajib yang diterima bagian ini
    required String email, // data wajib yang diterima bagian ini
    required String phone, // data wajib yang diterima bagian ini
    required String password, // data wajib yang diterima bagian ini
    String? address, // jalankan perintah ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    lastError = null; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      final res = await api.register( // siapkan variabel res
        nama: name, // isi nilai untuk nama
        email: email, // isi nilai untuk email
        password: password, // isi nilai untuk password
        noHp: phone, // isi nilai untuk noHp
        alamat: address, // isi nilai untuk alamat
      );
      _currentUser = res.user; // jalankan perintah ini
      await _saveSession(res.token, res.user); // tunggu sampai prosesnya selesai
      _cart = []; // jalankan perintah ini
      await _persistUserCart(); // tunggu sampai prosesnya selesai
      await refreshAllData(); // tunggu sampai prosesnya selesai
      _startRealtimeSync(); // jalankan perintah ini
      return res.user; // kirim hasil baliknya
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> updateProfile({ // proses yang menunggu hasil dari server atau perangkat
    required String name, // data wajib yang diterima bagian ini
    required String phone, // data wajib yang diterima bagian ini
    required String address, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      final updated = await api.updateProfile( // siapkan variabel updated
        nama: name, // isi nilai untuk nama
        noHp: phone, // isi nilai untuk noHp
        alamat: address, // isi nilai untuk alamat
      );
      _currentUser = updated; // jalankan perintah ini
      if (api.authToken != null) { // cek kalau datanya sudah ada
        await _saveSession(api.authToken!, updated); // tunggu sampai prosesnya selesai
      }
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> changePassword({ // proses yang menunggu hasil dari server atau perangkat
    required String currentPassword, // data wajib yang diterima bagian ini
    required String newPassword, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.changePassword( // tunggu sampai prosesnya selesai
        currentPassword: currentPassword, // isi nilai untuk currentPassword
        newPassword: newPassword, // isi nilai untuk newPassword
      );
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // proses yang menunggu hasil dari server atau perangkat
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.cancelTransaksi(idTransaksi); // tunggu sampai prosesnya selesai
      await refreshAllData(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> logout() async { // proses yang menunggu hasil dari server atau perangkat
    _stopRealtimeSync(); // jalankan perintah ini
    await api.logout(); // tunggu sampai prosesnya selesai
    await _storage.delete(_sessionKey); // tunggu sampai prosesnya selesai
    _currentUser = null; // jalankan perintah ini
    _unrepliedChatCount = 0; // jalankan perintah ini
    _laporan = null; // jalankan perintah ini
    _transactions = []; // jalankan perintah ini
    _messages = []; // jalankan perintah ini
    _chatThreads = []; // jalankan perintah ini
    _cart = []; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  // Cart Operations
  void addToCart(String itemId, {int quantity = 1}) { // jalankan perintah ini
    final item = findCatalogItem(itemId); // cari data alat atau paket yang dipilih
    if (item != null && item.type == ItemType.alat && item.stock <= 0) { // cek kalau datanya sudah ada
      return; // jalankan perintah ini
    }
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // siapkan variabel idx
    if (idx >= 0) { // cek kondisi sebelum lanjut
      final existing = _cart[idx]; // siapkan variabel existing
      final maxQty = (item != null && item.type == ItemType.alat) // siapkan variabel maxQty
          ? item.stock // jalankan perintah ini
          : 99; // jalankan perintah ini
      _cart[idx] = existing.copyWith( // jalankan perintah ini
        quantity: (existing.quantity + quantity).clamp(1, maxQty), // isi nilai untuk quantity
        checked: true, // isi nilai untuk checked
      );
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      _cart.add(CartEntry(itemId: itemId, quantity: quantity, checked: true)); // jalankan perintah ini
    }
    unawaited(_persistUserCart()); // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  void updateCartQty(String itemId, int delta) { // jalankan perintah ini
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // siapkan variabel idx
    if (idx < 0) return; // cek kondisi sebelum lanjut
    final item = findCatalogItem(itemId); // cari data alat atau paket yang dipilih
    final maxStock = // siapkan variabel maxStock
        (item != null && item.type == ItemType.alat && item.stock > 0) // jalankan perintah ini
            ? item.stock // jalankan perintah ini
            : 99; // jalankan perintah ini
    final nextQty = (_cart[idx].quantity + delta).clamp(1, maxStock); // siapkan variabel nextQty
    _cart[idx] = _cart[idx].copyWith(quantity: nextQty, checked: true); // jalankan perintah ini
    unawaited(_persistUserCart()); // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  void toggleCartItem(String itemId, bool checked) { // jalankan perintah ini
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // siapkan variabel idx
    if (idx < 0) return; // cek kondisi sebelum lanjut
    _cart[idx] = _cart[idx].copyWith(checked: checked); // jalankan perintah ini
    unawaited(_persistUserCart()); // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  void toggleAllCart(bool checked) { // jalankan perintah ini
    _cart = _cart.map((e) => e.copyWith(checked: checked)).toList(); // jalankan perintah ini
    unawaited(_persistUserCart()); // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  void removeCartItem(String itemId) { // jalankan perintah ini
    _cart.removeWhere((e) => e.itemId == itemId); // jalankan perintah ini
    unawaited(_persistUserCart()); // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  // Checkout Preparation
  void prepareCheckoutFromCart() { // jalankan perintah ini
    final snapshots = <OrderItemSnapshot>[]; // siapkan variabel snapshots
    for (final entry in _cart) { // ulang untuk semua data di daftar
      if (!entry.checked) continue; // cek kondisi sebelum lanjut
      final item = findCatalogItem(entry.itemId); // cari data alat atau paket yang dipilih
      if (item != null) { // cek kalau datanya sudah ada
        snapshots.add( // jalankan perintah ini
          OrderItemSnapshot( // jalankan perintah ini
            idAlat: item.type == ItemType.alat ? item.dbId : null, // isi nilai untuk idAlat
            idPaket: item.type == ItemType.paket ? item.dbId : null, // isi nilai untuk idPaket
            itemId: item.id, // isi nilai untuk itemId
            name: item.name, // isi nilai untuk name
            imageSource: item.imageSource, // isi nilai untuk imageSource
            pricePerDay: item.unitDailyRate, // isi nilai untuk pricePerDay
            quantity: entry.quantity, // isi nilai untuk quantity
          ),
        );
      }
    }
    pendingCheckoutItems = snapshots; // jalankan perintah ini
    pendingCheckoutFromCart = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  void prepareDirectCheckout(CatalogItem item) { // jalankan perintah ini
    pendingCheckoutItems = [ // jalankan perintah ini
      OrderItemSnapshot( // jalankan perintah ini
        idAlat: item.type == ItemType.alat ? item.dbId : null, // isi nilai untuk idAlat
        idPaket: item.type == ItemType.paket ? item.dbId : null, // isi nilai untuk idPaket
        itemId: item.id, // isi nilai untuk itemId
        name: item.name, // isi nilai untuk name
        imageSource: item.imageSource, // isi nilai untuk imageSource
        pricePerDay: item.unitDailyRate, // isi nilai untuk pricePerDay
        quantity: 1, // isi nilai untuk quantity
      ),
    ];
    pendingCheckoutFromCart = false; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<RentalTransaction> submitRentalOrder({ // proses yang menunggu hasil dari server atau perangkat
    required DateTime startDate, // data wajib yang diterima bagian ini
    required DateTime endDate, // data wajib yang diterima bagian ini
    required String phone, // data wajib yang diterima bagian ini
    required String address, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final rawDays = endDate.difference(startDate).inDays; // siapkan variabel rawDays
    final durationDays = rawDays > 0 ? rawDays : 1; // siapkan variabel durationDays
    final isoDate = // siapkan variabel isoDate
        '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}'; // teks yang dikirim atau ditampilkan

    final payloadItems = pendingCheckoutItems // siapkan variabel payloadItems
        .map((it) => { // jalankan perintah ini
              if (it.idAlat != null) 'id_alat': it.idAlat, // cek kalau datanya sudah ada
              if (it.idPaket != null) 'id_paket': it.idPaket, // cek kalau datanya sudah ada
              'jumlah': it.quantity, // teks yang dikirim atau ditampilkan
            })
        .toList(); // jalankan perintah ini

    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      final created = await api.createTransaksi( // siapkan variabel created
        tanggalSewaIso: isoDate, // isi nilai untuk tanggalSewaIso
        durasiHari: durationDays, // isi nilai untuk durasiHari
        noHpPenyewa: phone, // isi nilai untuk noHpPenyewa
        alamatPengiriman: address, // isi nilai untuk alamatPengiriman
        items: payloadItems, // isi nilai untuk items
      );

      if (_currentUser != null) { // cek kalau datanya sudah ada
        _currentUser = _currentUser!.copyWith(phone: phone, address: address); // jalankan perintah ini
      }
      if (pendingCheckoutFromCart) { // cek kondisi sebelum lanjut
        _cart.removeWhere((e) => e.checked); // jalankan perintah ini
        await _persistUserCart(); // tunggu sampai prosesnya selesai
      }
      selectedTransactionId = created.idTransaksi; // jalankan perintah ini
      await refreshAllData(); // tunggu sampai prosesnya selesai
      return created; // kirim hasil baliknya
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> uploadBuktiPembayaran({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.uploadBuktiPembayaran( // tunggu sampai prosesnya selesai
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        metodeBayar: metodeBayar, // isi nilai untuk metodeBayar
        buktiBase64: buktiBase64, // isi nilai untuk buktiBase64
      );
      selectedTransactionId = idTransaksi; // jalankan perintah ini
      await refreshTransaksi(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> verifikasiPembayaranAdmin({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required bool setujui, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.verifikasiPembayaran( // tunggu sampai prosesnya selesai
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        keputusan: setujui ? 'setujui' : 'tolak', // isi nilai untuk keputusan
      );
      await refreshAllData(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> uploadBuktiDenda({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String metodeBayar, // data wajib yang diterima bagian ini
    required String buktiBase64, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.uploadBuktiDenda( // tunggu sampai prosesnya selesai
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        metodeBayar: metodeBayar, // isi nilai untuk metodeBayar
        buktiBase64: buktiBase64, // isi nilai untuk buktiBase64
      );
      selectedTransactionId = idTransaksi; // jalankan perintah ini
      await refreshTransaksi(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> verifikasiDendaAdmin({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required bool setujui, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.verifikasiDenda( // tunggu sampai prosesnya selesai
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        keputusan: setujui ? 'setujui' : 'tolak', // isi nilai untuk keputusan
      );
      await refreshAllData(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> advanceTransactionWithPhoto({ // proses yang menunggu hasil dari server atau perangkat
    required int idTransaksi, // data wajib yang diterima bagian ini
    required String fotoBase64, // data wajib yang diterima bagian ini
    required String conditionLabel, // data wajib yang diterima bagian ini
    required String catatan, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      await api.updateKondisiAlat( // tunggu sampai prosesnya selesai
        idTransaksi: idTransaksi, // isi nilai untuk idTransaksi
        statusKondisi: conditionLabel, // isi nilai untuk statusKondisi
        catatan: catatan, // isi nilai untuk catatan
        fotoBase64: fotoBase64, // isi nilai untuk fotoBase64
      );
      await refreshAllData(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  // Admin Master Data CRUD
  Future<void> saveMasterCatalogItem({ // proses yang menunggu hasil dari server atau perangkat
    int? existingDbId, // jalankan perintah ini
    required ItemType type, // data wajib yang diterima bagian ini
    required int idKategori, // data wajib yang diterima bagian ini
    required String name, // data wajib yang diterima bagian ini
    required int stockOrDurasi, // data wajib yang diterima bagian ini
    required int price, // data wajib yang diterima bagian ini
    required String description, // data wajib yang diterima bagian ini
    String? gambarDataOrPath, // jalankan perintah ini
  }) async { // jalankan perintah ini
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      if (type == ItemType.alat) { // cek kondisi sebelum lanjut
        await api.saveAlat( // tunggu sampai prosesnya selesai
          idAlat: existingDbId, // isi nilai untuk idAlat
          idKategori: idKategori, // isi nilai untuk idKategori
          namaAlat: name, // isi nilai untuk namaAlat
          hargaSewa: price, // isi nilai untuk hargaSewa
          stok: stockOrDurasi, // isi nilai untuk stok
          deskripsi: description, // isi nilai untuk deskripsi
          gambar: gambarDataOrPath, // isi nilai untuk gambar
        );
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        await api.savePaket( // tunggu sampai prosesnya selesai
          idPaket: existingDbId, // isi nilai untuk idPaket
          idKategori: idKategori, // isi nilai untuk idKategori
          namaPaket: name, // isi nilai untuk namaPaket
          durasiHari: stockOrDurasi.clamp(1, 365), // isi nilai untuk durasiHari
          hargaPaket: price, // isi nilai untuk hargaPaket
          deskripsi: description, // isi nilai untuk deskripsi
          gambar: gambarDataOrPath, // isi nilai untuk gambar
        );
      }
      selectedMasterTab = type; // jalankan perintah ini
      editingCatalogItem = null; // jalankan perintah ini
      await refreshKatalog(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  Future<void> deleteMasterCatalogItem(CatalogItem item) async { // proses yang menunggu hasil dari server atau perangkat
    isBusy = true; // jalankan perintah ini
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    try { // coba jalankan proses berikut
      if (item.type == ItemType.alat) { // cek kondisi sebelum lanjut
        await api.deleteAlat(item.dbId); // tunggu sampai prosesnya selesai
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        await api.deletePaket(item.dbId); // tunggu sampai prosesnya selesai
      }
      await refreshKatalog(); // tunggu sampai prosesnya selesai
    } finally { // tetap jalankan bagian ini setelah selesai
      isBusy = false; // jalankan perintah ini
      notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
    }
  }

  // Real 2-Way Chat (`pesan_chat` table) + Unreplied Count Sync
  Future<void> loadChat({int? partnerId}) async { // proses yang menunggu hasil dari server atau perangkat
    if (_currentUser == null) return; // cek kalau datanya belum ada
    if (_currentUser!.role == UserRole.admin) { // cek apakah yang masuk itu admin
      final threadRes = await api.fetchChatThreads(); // siapkan variabel threadRes
      _chatThreads = threadRes.threads; // jalankan perintah ini
      final resolvedPartner = partnerId ?? // siapkan variabel resolvedPartner
          selectedChatPartnerId ?? // jalankan perintah ini
          (_chatThreads.isNotEmpty ? _chatThreads.first.idUser : null); // jalankan perintah ini
      selectedChatPartnerId = resolvedPartner; // jalankan perintah ini
      final res = await api.fetchChatMessages(partnerId: resolvedPartner); // siapkan variabel res
      _unrepliedChatCount = res.unrepliedTotal; // jalankan perintah ini
      _activeChatPartner = res.partner; // jalankan perintah ini
      _messages = res.messages; // jalankan perintah ini
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      final res = await api.fetchChatMessages(); // siapkan variabel res
      _unrepliedChatCount = res.unrepliedTotal; // jalankan perintah ini
      _activeChatPartner = res.partner; // jalankan perintah ini
      _messages = res.messages; // jalankan perintah ini
    }
    notifyListeners(); // kabari semua halaman supaya tampilannya ikut berubah
  }

  Future<void> sendChatMessage(String text) async { // proses yang menunggu hasil dari server atau perangkat
    final trimmed = text.trim(); // siapkan variabel trimmed
    if (trimmed.isEmpty || _currentUser == null) return; // cek kalau isiannya masih kosong
    final recipient = _currentUser!.role == UserRole.admin // siapkan variabel recipient
        ? (selectedChatPartnerId ?? _activeChatPartner?.idUser) // jalankan perintah ini
        : null; // jalankan perintah ini
    await api.sendChatMessage(pesan: trimmed, idPenerima: recipient); // tunggu sampai prosesnya selesai
    // Reloading chat immediately updates `_unrepliedChatCount` -> drops to 0 when replied!
    await loadChat(partnerId: recipient); // tunggu sampai prosesnya selesai
  }
}

class TaniSewaScope extends InheritedNotifier<TaniSewaState> { // cetakan data TaniSewaScope
  const TaniSewaScope({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required TaniSewaState state, // data wajib yang diterima bagian ini
    required super.child, // data wajib yang diterima bagian ini
  }) : super(notifier: state); // jalankan perintah ini

  static TaniSewaState of(BuildContext context) { // jalankan perintah ini
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // siapkan variabel scope
    assert(scope != null, 'TaniSewaScope not found in widget tree.'); // jalankan perintah ini
    return scope!.notifier!; // kirim hasil baliknya
  }
}
