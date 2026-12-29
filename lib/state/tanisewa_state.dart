import 'dart:async'; // Import pustaka/modul dart:async
import 'dart:convert'; // Import pustaka/modul dart:convert

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../models/tanisewa_models.dart'; // Import pustaka/modul ../models/tanisewa_models.dart
import '../services/local_storage.dart'; // Import pustaka/modul ../services/local_storage.dart
import '../services/tanisewa_api.dart'; // Import pustaka/modul ../services/tanisewa_api.dart

class TaniSewaAssets { // Definisi class TaniSewaAssets
  TaniSewaAssets._(); // Eksekusi pernyataan/properti program

  static const String traktor = 'assets/images/img_01_traktor_tangan_quick_g1000.jpg'; // Eksekusi pernyataan/properti program
  static const String fotoAwal = 'assets/images/img_02_foto_kondisi_awal.jpg'; // Eksekusi pernyataan/properti program
  static const String paketPanen = 'assets/images/img_03_paket_panen.jpg'; // Eksekusi pernyataan/properti program
  static const String pompaAir = 'assets/images/img_04_pompa_air_3_dim.jpg'; // Eksekusi pernyataan/properti program
  static const String sprayer = 'assets/images/img_05_sprayer_elektrik_16l.jpg'; // Eksekusi pernyataan/properti program
  static const String cultivator = 'assets/images/img_06_cultivator_mini.jpg'; // Eksekusi pernyataan/properti program
  static const String perontokPadi = 'assets/images/img_07_mesin_perontok_padi.jpg'; // Eksekusi pernyataan/properti program
  static const String potongRumput = 'assets/images/img_08_mesin_potong_rumput.jpg'; // Eksekusi pernyataan/properti program
  static const String fotoAkhir = 'assets/images/img_09_foto_akhir_selesai.jpg'; // Eksekusi pernyataan/properti program

  /// Maps known master upload filenames to local bundled assets for instant zero-latency display.
  static String? matchBundledAsset(String rawSource) { // Eksekusi pernyataan/properti program
    final lower = rawSource.trim().toLowerCase(); // Inisialisasi nilai lower
    for (final asset in const [ // Perulangan untuk memproses setiap item dalam daftar
      traktor, // Eksekusi pernyataan/properti program
      fotoAwal, // Eksekusi pernyataan/properti program
      paketPanen, // Eksekusi pernyataan/properti program
      pompaAir, // Eksekusi pernyataan/properti program
      sprayer, // Eksekusi pernyataan/properti program
      cultivator, // Eksekusi pernyataan/properti program
      perontokPadi, // Eksekusi pernyataan/properti program
      potongRumput, // Eksekusi pernyataan/properti program
      fotoAkhir, // Eksekusi pernyataan/properti program
    ]) { // Eksekusi pernyataan/properti program
      final fileName = asset.split('/').last.toLowerCase(); // Inisialisasi nilai fileName
      if (lower.endsWith(fileName)) { // Pengecekan kondisi percabangan
        return asset; // Kembalikan hasil widget/nilai dari fungsi ini
      }
    }
    return null; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

class TaniSewaState extends ChangeNotifier { // Definisi class TaniSewaState
  static const String _sessionKey = 'tanisewa_session_v3'; // Eksekusi pernyataan/properti program
  static const String _baseUrlKey = 'tanisewa_api_url_v3'; // Eksekusi pernyataan/properti program

  final LocalStorageAdapter _storage; // Inisialisasi nilai variabel
  final TaniSewaApiClient api; // Inisialisasi nilai variabel
  final bool enableRealtimePolling; // Inisialisasi nilai variabel

  AppUser? _currentUser; // Eksekusi pernyataan/properti program
  bool _rememberSession = true; // Eksekusi pernyataan/properti program
  bool isBusy = false; // Eksekusi pernyataan/properti program
  String? lastError; // Eksekusi pernyataan/properti program
  String? _pendingNotification; // Eksekusi pernyataan/properti program

  Timer? _realtimeTimer; // Eksekusi pernyataan/properti program
  bool _pollingInFlight = false; // Eksekusi pernyataan/properti program
  int _pollTick = 0; // Eksekusi pernyataan/properti program

  List<KategoriAlat> _kategoriList = []; // Eksekusi pernyataan/properti program
  List<CatalogItem> _alatList = []; // Eksekusi pernyataan/properti program
  List<CatalogItem> _paketList = []; // Eksekusi pernyataan/properti program
  List<CartEntry> _cart = []; // Eksekusi pernyataan/properti program
  List<RentalTransaction> _transactions = []; // Eksekusi pernyataan/properti program
  LaporanPendapatan? _laporan; // Eksekusi pernyataan/properti program

  // Chat state (real pesan_chat table) & unreplied incoming badge
  int _unrepliedChatCount = 0; // Eksekusi pernyataan/properti program
  List<ChatThreadSummary> _chatThreads = []; // Eksekusi pernyataan/properti program
  AppUser? _activeChatPartner; // Eksekusi pernyataan/properti program
  int? selectedChatPartnerId; // Eksekusi pernyataan/properti program
  List<ChatMessage> _messages = []; // Eksekusi pernyataan/properti program

  // Navigation context state
  String? selectedCatalogItemId; // Eksekusi pernyataan/properti program
  int? selectedTransactionId; // Eksekusi pernyataan/properti program
  ItemType selectedMasterTab = ItemType.alat; // Eksekusi pernyataan/properti program
  CatalogItem? editingCatalogItem; // Eksekusi pernyataan/properti program
  ItemType initialFormItemType = ItemType.alat; // Eksekusi pernyataan/properti program
  List<OrderItemSnapshot> pendingCheckoutItems = []; // Eksekusi pernyataan/properti program
  bool pendingCheckoutFromCart = true; // Eksekusi pernyataan/properti program

  TaniSewaState({ // Eksekusi pernyataan/properti program
    LocalStorageAdapter? storage, // Eksekusi pernyataan/properti program
    TaniSewaApiClient? apiClient, // Eksekusi pernyataan/properti program
    this.enableRealtimePolling = true, // Parameter properti yang diterima oleh class ini
  })  : _storage = storage ?? createLocalStorage(), // Eksekusi pernyataan/properti program
        api = apiClient ?? TaniSewaApiClient(); // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _stopRealtimeSync(); // Eksekusi pernyataan/properti program
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  // Getters
  AppUser? get currentUser => _currentUser; // Eksekusi pernyataan/properti program
  bool get rememberSession => _rememberSession; // Eksekusi pernyataan/properti program
  String get apiBaseUrl => api.baseUrl; // Eksekusi pernyataan/properti program
  int get unrepliedChatCount => _unrepliedChatCount; // Eksekusi pernyataan/properti program
  LaporanPendapatan? get laporan => _laporan; // Eksekusi pernyataan/properti program

  String? consumeNotification() { // Eksekusi pernyataan/properti program
    final msg = _pendingNotification; // Inisialisasi nilai msg
    _pendingNotification = null; // Eksekusi pernyataan/properti program
    return msg; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  List<KategoriAlat> get kategoriList => List.unmodifiable(_kategoriList); // Eksekusi pernyataan/properti program
  List<CatalogItem> get alatList => List.unmodifiable(_alatList); // Eksekusi pernyataan/properti program
  List<CatalogItem> get paketList => List.unmodifiable(_paketList); // Eksekusi pernyataan/properti program
  List<CatalogItem> get catalog => [..._paketList, ..._alatList]; // Eksekusi pernyataan/properti program

  List<CartEntry> get cart => List.unmodifiable(_cart); // Eksekusi pernyataan/properti program
  List<RentalTransaction> get transactions => List.unmodifiable(_transactions); // Eksekusi pernyataan/properti program

  List<ChatThreadSummary> get chatThreads => List.unmodifiable(_chatThreads); // Eksekusi pernyataan/properti program
  AppUser? get activeChatPartner => _activeChatPartner; // Eksekusi pernyataan/properti program
  List<ChatMessage> get messages => List.unmodifiable(_messages); // Eksekusi pernyataan/properti program

  String resolveImageUrl(String? source) => api.resolveMediaUrl(source); // Eksekusi pernyataan/properti program

  CatalogItem? findCatalogItem(String? id) { // Eksekusi pernyataan/properti program
    final all = catalog; // Inisialisasi nilai all
    if (all.isEmpty) return null; // Pengecekan kondisi percabangan
    if (id == null) return all.first; // Pengecekan kondisi percabangan
    for (final item in all) { // Perulangan untuk memproses setiap item dalam daftar
      if (item.id == id) return item; // Pengecekan kondisi percabangan
    }
    return all.first; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  RentalTransaction? findTransaction(int? idTransaksi) { // Eksekusi pernyataan/properti program
    if (idTransaksi != null) { // Pengecekan kondisi percabangan
      for (final tx in _transactions) { // Perulangan untuk memproses setiap item dalam daftar
        if (tx.idTransaksi == idTransaksi) return tx; // Pengecekan kondisi percabangan
      }
    }
    return _transactions.isNotEmpty ? _transactions.first : null; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  // Cart computed getters
  int get cartItemCount => _cart.length; // Eksekusi pernyataan/properti program

  int get checkedCartUnits { // Eksekusi pernyataan/properti program
    int total = 0; // Eksekusi pernyataan/properti program
    for (final entry in _cart) { // Perulangan untuk memproses setiap item dalam daftar
      if (entry.checked) total += entry.quantity; // Pengecekan kondisi percabangan
    }
    return total; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  int get checkedCartDailyTotal { // Eksekusi pernyataan/properti program
    int total = 0; // Eksekusi pernyataan/properti program
    for (final entry in _cart) { // Perulangan untuk memproses setiap item dalam daftar
      if (!entry.checked) continue; // Pengecekan kondisi percabangan
      final item = findCatalogItem(entry.itemId); // Cari data alat/paket yang sedang dipilih
      if (item != null) { // Pengecekan kondisi percabangan
        total += item.unitDailyRate * entry.quantity; // Eksekusi pernyataan/properti program
      }
    }
    return total; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  bool get areAllCartChecked => // Eksekusi pernyataan/properti program
      _cart.isNotEmpty && _cart.every((entry) => entry.checked); // Eksekusi pernyataan/properti program

  // Admin dashboard stats
  int get totalMasterAlatCount => _alatList.length; // Eksekusi pernyataan/properti program
  int get totalMasterPaketCount => _paketList.length; // Eksekusi pernyataan/properti program

  int get countMenungguVerifikasi => _transactions // Eksekusi pernyataan/properti program
      .where((t) => // Eksekusi pernyataan/properti program
          t.status == TxStatus.menungguVerifikasi || // Eksekusi pernyataan/properti program
          t.status == TxStatus.verifikasiDenda) // Eksekusi pernyataan/properti program
      .length; // Eksekusi pernyataan/properti program

  int get countDipesan => // Eksekusi pernyataan/properti program
      _transactions.where((t) => t.status == TxStatus.dipesan).length; // Eksekusi pernyataan/properti program

  int get countDisewa => // Eksekusi pernyataan/properti program
      _transactions.where((t) => t.status == TxStatus.disewa).length; // Eksekusi pernyataan/properti program

  int get countDikembalikan => // Eksekusi pernyataan/properti program
      _transactions.where((t) => t.status == TxStatus.dikembalikan).length; // Eksekusi pernyataan/properti program

  int get countTerlambat => _transactions // Eksekusi pernyataan/properti program
      .where((t) => // Eksekusi pernyataan/properti program
          t.isOverdue || // Eksekusi pernyataan/properti program
          t.status == TxStatus.menungguDenda || // Eksekusi pernyataan/properti program
          t.status == TxStatus.verifikasiDenda) // Eksekusi pernyataan/properti program
      .length; // Eksekusi pernyataan/properti program

  int get totalPendapatanLunas => _transactions // Eksekusi pernyataan/properti program
      .where((t) => t.status.isPaidAndVerified) // Eksekusi pernyataan/properti program
      .fold<int>(0, (acc, t) => acc + t.totalAmount + t.dendaNominal); // Eksekusi pernyataan/properti program

  List<RentalTransaction> get paymentVerificationQueue => _transactions // Eksekusi pernyataan/properti program
      .where((t) => // Eksekusi pernyataan/properti program
          t.status == TxStatus.menungguVerifikasi || // Eksekusi pernyataan/properti program
          t.status == TxStatus.verifikasiDenda) // Eksekusi pernyataan/properti program
      .toList(); // Eksekusi pernyataan/properti program

  List<RentalTransaction> get conditionPhotoQueue => _transactions // Eksekusi pernyataan/properti program
      .where( // Eksekusi pernyataan/properti program
          (t) => t.status == TxStatus.dipesan || t.status == TxStatus.disewa) // Eksekusi pernyataan/properti program
      .toList(); // Eksekusi pernyataan/properti program

  List<RentalTransaction> get adminActionQueue => [ // Eksekusi pernyataan/properti program
        ...paymentVerificationQueue, // Eksekusi pernyataan/properti program
        ...conditionPhotoQueue, // Eksekusi pernyataan/properti program
      ];

  String _cartKeyForUser(int idUser) => 'tanisewa_cart_user_$idUser'; // Eksekusi pernyataan/properti program

  // Automatic Real-Time Background Sync (every 2.5 seconds while logged in)
  void _startRealtimeSync() { // Eksekusi pernyataan/properti program
    _stopRealtimeSync(); // Eksekusi pernyataan/properti program
    if (!enableRealtimePolling || _currentUser == null) return; // Pengecekan kondisi percabangan
    _realtimeTimer = Timer.periodic( // Eksekusi pernyataan/properti program
      const Duration(milliseconds: 2500), // Inisialisasi nilai variabel
      (_) => unawaited(_pollRealtimeSilent()), // Eksekusi pernyataan/properti program
    );
  }

  void _stopRealtimeSync() { // Eksekusi pernyataan/properti program
    _realtimeTimer?.cancel(); // Eksekusi pernyataan/properti program
    _realtimeTimer = null; // Eksekusi pernyataan/properti program
  }

  Future<void> _pollRealtimeSilent() async { // Fungsi asynchronous yang mengembalikan Future
    if (_pollingInFlight || _currentUser == null || isBusy) return; // Pengecekan kondisi percabangan
    _pollingInFlight = true; // Eksekusi pernyataan/properti program
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      _pollTick++; // Eksekusi pernyataan/properti program
      final futures = <Future<void>>[ // Inisialisasi nilai futures
        _silentRefreshTransaksi(), // Eksekusi pernyataan/properti program
        _silentRefreshChatBadge(), // Eksekusi pernyataan/properti program
        // Refresh catalog every 3rd tick (~7.5s) to sync live stock & Admin edits
        if (_pollTick % 3 == 0) _silentRefreshKatalog(), // Pengecekan kondisi percabangan
      ];
      await Future.wait(futures); // Tunggu proses asynchronous hingga selesai
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    } catch (_) { // Tangani error jika proses di dalam try gagal
      // Ignore transient background poll errors
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      _pollingInFlight = false; // Eksekusi pernyataan/properti program
    }
  }

  Future<void> _silentRefreshTransaksi() async { // Fungsi asynchronous yang mengembalikan Future
    if (_currentUser == null) return; // Pengecekan kondisi percabangan
    final previousStatuses = { // Inisialisasi nilai previousStatuses
      for (final t in _transactions) t.idTransaksi: t.status, // Perulangan untuk memproses setiap item dalam daftar
    };
    final previousKondisiCounts = { // Inisialisasi nilai previousKondisiCounts
      for (final t in _transactions) // Perulangan untuk memproses setiap item dalam daftar
        t.idTransaksi: t.riwayatKondisi.length, // Eksekusi pernyataan/properti program
    };
    final next = await api.fetchTransaksi(); // Inisialisasi nilai next
    if (_transactions.isNotEmpty) { // Pengecekan kondisi percabangan
      for (final t in next) { // Perulangan untuk memproses setiap item dalam daftar
        final oldStatus = previousStatuses[t.idTransaksi]; // Inisialisasi nilai oldStatus
        final oldKondisi = previousKondisiCounts[t.idTransaksi] ?? 0; // Inisialisasi nilai oldKondisi
        if (oldStatus != null && oldStatus != t.status) { // Pengecekan kondisi percabangan
          _pendingNotification = // Eksekusi pernyataan/properti program
              'Status Sewa #${t.code} diperbarui menjadi "${t.status.badgeLabel}".'; // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        } else if (t.riwayatKondisi.length > oldKondisi) { // Pengecekan kondisi percabangan
          _pendingNotification = // Eksekusi pernyataan/properti program
              'Foto kondisi alat untuk Sewa #${t.code} baru saja diunggah!'; // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        } else if (oldStatus == null && // Pengecekan kondisi percabangan
            _currentUser?.role == UserRole.admin) { // Eksekusi pernyataan/properti program
          _pendingNotification = // Eksekusi pernyataan/properti program
              'Pesanan baru #${t.code} dari ${t.tenantName} masuk!'; // Eksekusi pernyataan/properti program
          break; // Eksekusi pernyataan/properti program
        }
      }
    }
    _transactions = next; // Eksekusi pernyataan/properti program
  }

  Future<void> _silentRefreshChatBadge() async { // Fungsi asynchronous yang mengembalikan Future
    if (_currentUser == null) return; // Pengecekan kondisi percabangan
    final prev = _unrepliedChatCount; // Inisialisasi nilai prev
    final next = await api.fetchUnrepliedChatCount(); // Inisialisasi nilai next
    if (next > prev && _pendingNotification == null) { // Pengecekan kondisi percabangan
      _pendingNotification = 'Ada pesan chat konsultasi baru masuk!'; // Eksekusi pernyataan/properti program
    }
    _unrepliedChatCount = next; // Eksekusi pernyataan/properti program
  }

  Future<void> _silentRefreshKatalog() async { // Fungsi asynchronous yang mengembalikan Future
    final res = await api.fetchKatalog(); // Inisialisasi nilai res
    _kategoriList = res.kategori; // Eksekusi pernyataan/properti program
    _alatList = res.alat; // Eksekusi pernyataan/properti program
    _paketList = res.paket; // Eksekusi pernyataan/properti program
    final validIds = catalog.map((e) => e.id).toSet(); // Inisialisasi nilai validIds
    _cart.removeWhere((c) => !validIds.contains(c.itemId)); // Eksekusi pernyataan/properti program
  }

  // Initialization & Server Config
  Future<void> initialize() async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final savedUrl = await _storage.read(_baseUrlKey); // Inisialisasi nilai savedUrl
      if (savedUrl != null && savedUrl.trim().isNotEmpty) { // Pengecekan kondisi percabangan
        api.baseUrl = savedUrl; // Eksekusi pernyataan/properti program
      }

      final rawSession = await _storage.read(_sessionKey); // Inisialisasi nilai rawSession
      if (rawSession != null && rawSession.isNotEmpty) { // Pengecekan kondisi percabangan
        final decoded = jsonDecode(rawSession) as Map<String, dynamic>; // Inisialisasi nilai decoded
        final token = decoded['token'] as String?; // Inisialisasi nilai token
        if (token != null && token.isNotEmpty) { // Pengecekan kondisi percabangan
          api.authToken = token; // Eksekusi pernyataan/properti program
          try { // Blok eksekusi yang dijaga agar error bisa ditangani
            final me = await api.fetchMe(); // Inisialisasi nilai me
            _currentUser = me; // Eksekusi pernyataan/properti program
            await _loadUserCart(me.idUser); // Tunggu proses asynchronous hingga selesai
            await refreshAllData(); // Tunggu proses asynchronous hingga selesai
            _startRealtimeSync(); // Eksekusi pernyataan/properti program
          } catch (_) { // Tangani error jika proses di dalam try gagal
            api.authToken = null; // Eksekusi pernyataan/properti program
            await _storage.delete(_sessionKey); // Tunggu proses asynchronous hingga selesai
          }
        }
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        try { // Blok eksekusi yang dijaga agar error bisa ditangani
          await refreshKatalog(); // Tunggu proses asynchronous hingga selesai
        } catch (_) {} // Tangani error jika proses di dalam try gagal
      }
    } catch (_) {} // Tangani error jika proses di dalam try gagal
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<void> updateServerBaseUrl(String newUrl) async { // Fungsi asynchronous yang mengembalikan Future
    api.baseUrl = newUrl; // Eksekusi pernyataan/properti program
    await _storage.write(_baseUrlKey, api.baseUrl); // Tunggu proses asynchronous hingga selesai
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<Map<String, dynamic>> testServerConnection() async { // Fungsi asynchronous yang mengembalikan Future
    return api.checkHealth(); // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> _saveSession(String token, AppUser user) async { // Fungsi asynchronous yang mengembalikan Future
    if (_rememberSession) { // Pengecekan kondisi percabangan
      await _storage.write( // Tunggu proses asynchronous hingga selesai
        _sessionKey, // Eksekusi pernyataan/properti program
        jsonEncode({'token': token, 'user': user.toJson()}), // Eksekusi pernyataan/properti program
      );
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      await _storage.delete(_sessionKey); // Tunggu proses asynchronous hingga selesai
    }
  }

  Future<void> _loadUserCart(int idUser) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final raw = await _storage.read(_cartKeyForUser(idUser)); // Inisialisasi nilai raw
      if (raw == null || raw.isEmpty) { // Pengecekan kondisi percabangan
        _cart = []; // Eksekusi pernyataan/properti program
        return; // Eksekusi pernyataan/properti program
      }
      final list = jsonDecode(raw) as List<dynamic>; // Inisialisasi nilai list
      _cart = list // Eksekusi pernyataan/properti program
          .map((e) => CartEntry.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
          .toList(); // Eksekusi pernyataan/properti program
    } catch (_) { // Tangani error jika proses di dalam try gagal
      _cart = []; // Eksekusi pernyataan/properti program
    }
  }

  Future<void> _persistUserCart() async { // Fungsi asynchronous yang mengembalikan Future
    final uid = _currentUser?.idUser; // Inisialisasi nilai uid
    if (uid == null) return; // Pengecekan kondisi percabangan
    await _storage.write( // Tunggu proses asynchronous hingga selesai
      _cartKeyForUser(uid), // Eksekusi pernyataan/properti program
      jsonEncode(_cart.map((e) => e.toJson()).toList()), // Eksekusi pernyataan/properti program
    );
  }

  // Data Refresh Methods
  Future<void> refreshAllData() async { // Fungsi asynchronous yang mengembalikan Future
    await Future.wait([ // Tunggu proses asynchronous hingga selesai
      refreshKatalog(), // Eksekusi pernyataan/properti program
      if (_currentUser != null) refreshTransaksi(), // Pengecekan kondisi percabangan
      if (_currentUser != null) refreshChatBadge(), // Pengecekan kondisi percabangan
      if (_currentUser?.role == UserRole.admin) refreshLaporan(), // Pengecekan kondisi percabangan
    ]);
  }

  Future<void> refreshLaporan() async { // Fungsi asynchronous yang mengembalikan Future
    if (_currentUser?.role != UserRole.admin) return; // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      _laporan = await api.fetchLaporan(); // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }

  Future<void> refreshKatalog() async { // Fungsi asynchronous yang mengembalikan Future
    await _silentRefreshKatalog(); // Tunggu proses asynchronous hingga selesai
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<void> refreshTransaksi() async { // Fungsi asynchronous yang mengembalikan Future
    await _silentRefreshTransaksi(); // Tunggu proses asynchronous hingga selesai
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<void> refreshChatBadge() async { // Fungsi asynchronous yang mengembalikan Future
    if (_currentUser == null) return; // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      _unrepliedChatCount = await api.fetchUnrepliedChatCount(); // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }

  // Auth Actions
  void setRememberSession(bool val) { // Eksekusi pernyataan/properti program
    _rememberSession = val; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<AppUser> login({ // Fungsi asynchronous yang mengembalikan Future
    required String email, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    String? expectedRole, // Eksekusi pernyataan/properti program
    bool remember = true, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    _rememberSession = remember; // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    lastError = null; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final res = await api.login( // Inisialisasi nilai res
        email: email, // Eksekusi pernyataan/properti program
        password: password, // Eksekusi pernyataan/properti program
        expectedRole: expectedRole, // Eksekusi pernyataan/properti program
      );
      _currentUser = res.user; // Eksekusi pernyataan/properti program
      await _saveSession(res.token, res.user); // Tunggu proses asynchronous hingga selesai
      await _loadUserCart(res.user.idUser); // Tunggu proses asynchronous hingga selesai
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
      _startRealtimeSync(); // Eksekusi pernyataan/properti program
      return res.user; // Kembalikan hasil widget/nilai dari fungsi ini
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<AppUser> registerPenyewa({ // Fungsi asynchronous yang mengembalikan Future
    required String name, // Parameter properti yang diterima oleh class ini
    required String email, // Parameter properti yang diterima oleh class ini
    required String phone, // Parameter properti yang diterima oleh class ini
    required String password, // Parameter properti yang diterima oleh class ini
    String? address, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    lastError = null; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final res = await api.register( // Inisialisasi nilai res
        nama: name, // Eksekusi pernyataan/properti program
        email: email, // Eksekusi pernyataan/properti program
        password: password, // Eksekusi pernyataan/properti program
        noHp: phone, // Eksekusi pernyataan/properti program
        alamat: address, // Eksekusi pernyataan/properti program
      );
      _currentUser = res.user; // Eksekusi pernyataan/properti program
      await _saveSession(res.token, res.user); // Tunggu proses asynchronous hingga selesai
      _cart = []; // Eksekusi pernyataan/properti program
      await _persistUserCart(); // Tunggu proses asynchronous hingga selesai
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
      _startRealtimeSync(); // Eksekusi pernyataan/properti program
      return res.user; // Kembalikan hasil widget/nilai dari fungsi ini
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> updateProfile({ // Fungsi asynchronous yang mengembalikan Future
    required String name, // Parameter properti yang diterima oleh class ini
    required String phone, // Parameter properti yang diterima oleh class ini
    required String address, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final updated = await api.updateProfile( // Inisialisasi nilai updated
        nama: name, // Eksekusi pernyataan/properti program
        noHp: phone, // Eksekusi pernyataan/properti program
        alamat: address, // Eksekusi pernyataan/properti program
      );
      _currentUser = updated; // Eksekusi pernyataan/properti program
      if (api.authToken != null) { // Pengecekan kondisi percabangan
        await _saveSession(api.authToken!, updated); // Tunggu proses asynchronous hingga selesai
      }
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> changePassword({ // Fungsi asynchronous yang mengembalikan Future
    required String currentPassword, // Parameter properti yang diterima oleh class ini
    required String newPassword, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.changePassword( // Tunggu proses asynchronous hingga selesai
        currentPassword: currentPassword, // Eksekusi pernyataan/properti program
        newPassword: newPassword, // Eksekusi pernyataan/properti program
      );
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async { // Fungsi asynchronous yang mengembalikan Future
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.cancelTransaksi(idTransaksi); // Tunggu proses asynchronous hingga selesai
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> logout() async { // Fungsi asynchronous yang mengembalikan Future
    _stopRealtimeSync(); // Eksekusi pernyataan/properti program
    await api.logout(); // Tunggu proses asynchronous hingga selesai
    await _storage.delete(_sessionKey); // Tunggu proses asynchronous hingga selesai
    _currentUser = null; // Eksekusi pernyataan/properti program
    _unrepliedChatCount = 0; // Eksekusi pernyataan/properti program
    _laporan = null; // Eksekusi pernyataan/properti program
    _transactions = []; // Eksekusi pernyataan/properti program
    _messages = []; // Eksekusi pernyataan/properti program
    _chatThreads = []; // Eksekusi pernyataan/properti program
    _cart = []; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  // Cart Operations
  void addToCart(String itemId, {int quantity = 1}) { // Eksekusi pernyataan/properti program
    final item = findCatalogItem(itemId); // Cari data alat/paket yang sedang dipilih
    if (item != null && item.type == ItemType.alat && item.stock <= 0) { // Pengecekan kondisi percabangan
      return; // Eksekusi pernyataan/properti program
    }
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // Inisialisasi nilai idx
    if (idx >= 0) { // Pengecekan kondisi percabangan
      final existing = _cart[idx]; // Inisialisasi nilai existing
      final maxQty = (item != null && item.type == ItemType.alat) // Inisialisasi nilai maxQty
          ? item.stock // Eksekusi pernyataan/properti program
          : 99; // Eksekusi pernyataan/properti program
      _cart[idx] = existing.copyWith( // Eksekusi pernyataan/properti program
        quantity: (existing.quantity + quantity).clamp(1, maxQty), // Eksekusi pernyataan/properti program
        checked: true, // Eksekusi pernyataan/properti program
      );
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      _cart.add(CartEntry(itemId: itemId, quantity: quantity, checked: true)); // Eksekusi pernyataan/properti program
    }
    unawaited(_persistUserCart()); // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  void updateCartQty(String itemId, int delta) { // Eksekusi pernyataan/properti program
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // Inisialisasi nilai idx
    if (idx < 0) return; // Pengecekan kondisi percabangan
    final item = findCatalogItem(itemId); // Cari data alat/paket yang sedang dipilih
    final maxStock = // Inisialisasi nilai maxStock
        (item != null && item.type == ItemType.alat && item.stock > 0) // Eksekusi pernyataan/properti program
            ? item.stock // Eksekusi pernyataan/properti program
            : 99; // Eksekusi pernyataan/properti program
    final nextQty = (_cart[idx].quantity + delta).clamp(1, maxStock); // Inisialisasi nilai nextQty
    _cart[idx] = _cart[idx].copyWith(quantity: nextQty, checked: true); // Eksekusi pernyataan/properti program
    unawaited(_persistUserCart()); // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  void toggleCartItem(String itemId, bool checked) { // Eksekusi pernyataan/properti program
    final idx = _cart.indexWhere((e) => e.itemId == itemId); // Inisialisasi nilai idx
    if (idx < 0) return; // Pengecekan kondisi percabangan
    _cart[idx] = _cart[idx].copyWith(checked: checked); // Eksekusi pernyataan/properti program
    unawaited(_persistUserCart()); // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  void toggleAllCart(bool checked) { // Eksekusi pernyataan/properti program
    _cart = _cart.map((e) => e.copyWith(checked: checked)).toList(); // Eksekusi pernyataan/properti program
    unawaited(_persistUserCart()); // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  void removeCartItem(String itemId) { // Eksekusi pernyataan/properti program
    _cart.removeWhere((e) => e.itemId == itemId); // Eksekusi pernyataan/properti program
    unawaited(_persistUserCart()); // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  // Checkout Preparation
  void prepareCheckoutFromCart() { // Eksekusi pernyataan/properti program
    final snapshots = <OrderItemSnapshot>[]; // Inisialisasi nilai snapshots
    for (final entry in _cart) { // Perulangan untuk memproses setiap item dalam daftar
      if (!entry.checked) continue; // Pengecekan kondisi percabangan
      final item = findCatalogItem(entry.itemId); // Cari data alat/paket yang sedang dipilih
      if (item != null) { // Pengecekan kondisi percabangan
        snapshots.add( // Eksekusi pernyataan/properti program
          OrderItemSnapshot( // Eksekusi pernyataan/properti program
            idAlat: item.type == ItemType.alat ? item.dbId : null, // Eksekusi pernyataan/properti program
            idPaket: item.type == ItemType.paket ? item.dbId : null, // Eksekusi pernyataan/properti program
            itemId: item.id, // Eksekusi pernyataan/properti program
            name: item.name, // Eksekusi pernyataan/properti program
            imageSource: item.imageSource, // Eksekusi pernyataan/properti program
            pricePerDay: item.unitDailyRate, // Eksekusi pernyataan/properti program
            quantity: entry.quantity, // Eksekusi pernyataan/properti program
          ),
        );
      }
    }
    pendingCheckoutItems = snapshots; // Eksekusi pernyataan/properti program
    pendingCheckoutFromCart = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  void prepareDirectCheckout(CatalogItem item) { // Eksekusi pernyataan/properti program
    pendingCheckoutItems = [ // Eksekusi pernyataan/properti program
      OrderItemSnapshot( // Eksekusi pernyataan/properti program
        idAlat: item.type == ItemType.alat ? item.dbId : null, // Eksekusi pernyataan/properti program
        idPaket: item.type == ItemType.paket ? item.dbId : null, // Eksekusi pernyataan/properti program
        itemId: item.id, // Eksekusi pernyataan/properti program
        name: item.name, // Eksekusi pernyataan/properti program
        imageSource: item.imageSource, // Eksekusi pernyataan/properti program
        pricePerDay: item.unitDailyRate, // Eksekusi pernyataan/properti program
        quantity: 1, // Eksekusi pernyataan/properti program
      ),
    ];
    pendingCheckoutFromCart = false; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<RentalTransaction> submitRentalOrder({ // Fungsi asynchronous yang mengembalikan Future
    required DateTime startDate, // Parameter properti yang diterima oleh class ini
    required DateTime endDate, // Parameter properti yang diterima oleh class ini
    required String phone, // Parameter properti yang diterima oleh class ini
    required String address, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final rawDays = endDate.difference(startDate).inDays; // Inisialisasi nilai rawDays
    final durationDays = rawDays > 0 ? rawDays : 1; // Inisialisasi nilai durationDays
    final isoDate = // Inisialisasi nilai isoDate
        '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}'; // Eksekusi pernyataan/properti program

    final payloadItems = pendingCheckoutItems // Inisialisasi nilai payloadItems
        .map((it) => { // Eksekusi pernyataan/properti program
              if (it.idAlat != null) 'id_alat': it.idAlat, // Pengecekan kondisi percabangan
              if (it.idPaket != null) 'id_paket': it.idPaket, // Pengecekan kondisi percabangan
              'jumlah': it.quantity, // Eksekusi pernyataan/properti program
            })
        .toList(); // Eksekusi pernyataan/properti program

    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final created = await api.createTransaksi( // Inisialisasi nilai created
        tanggalSewaIso: isoDate, // Eksekusi pernyataan/properti program
        durasiHari: durationDays, // Eksekusi pernyataan/properti program
        noHpPenyewa: phone, // Eksekusi pernyataan/properti program
        alamatPengiriman: address, // Eksekusi pernyataan/properti program
        items: payloadItems, // Eksekusi pernyataan/properti program
      );

      if (_currentUser != null) { // Pengecekan kondisi percabangan
        _currentUser = _currentUser!.copyWith(phone: phone, address: address); // Eksekusi pernyataan/properti program
      }
      if (pendingCheckoutFromCart) { // Pengecekan kondisi percabangan
        _cart.removeWhere((e) => e.checked); // Eksekusi pernyataan/properti program
        await _persistUserCart(); // Tunggu proses asynchronous hingga selesai
      }
      selectedTransactionId = created.idTransaksi; // Eksekusi pernyataan/properti program
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
      return created; // Kembalikan hasil widget/nilai dari fungsi ini
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> uploadBuktiPembayaran({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.uploadBuktiPembayaran( // Tunggu proses asynchronous hingga selesai
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        metodeBayar: metodeBayar, // Eksekusi pernyataan/properti program
        buktiBase64: buktiBase64, // Eksekusi pernyataan/properti program
      );
      selectedTransactionId = idTransaksi; // Eksekusi pernyataan/properti program
      await refreshTransaksi(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> verifikasiPembayaranAdmin({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required bool setujui, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.verifikasiPembayaran( // Tunggu proses asynchronous hingga selesai
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        keputusan: setujui ? 'setujui' : 'tolak', // Eksekusi pernyataan/properti program
      );
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> uploadBuktiDenda({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String metodeBayar, // Parameter properti yang diterima oleh class ini
    required String buktiBase64, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.uploadBuktiDenda( // Tunggu proses asynchronous hingga selesai
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        metodeBayar: metodeBayar, // Eksekusi pernyataan/properti program
        buktiBase64: buktiBase64, // Eksekusi pernyataan/properti program
      );
      selectedTransactionId = idTransaksi; // Eksekusi pernyataan/properti program
      await refreshTransaksi(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> verifikasiDendaAdmin({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required bool setujui, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.verifikasiDenda( // Tunggu proses asynchronous hingga selesai
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        keputusan: setujui ? 'setujui' : 'tolak', // Eksekusi pernyataan/properti program
      );
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> advanceTransactionWithPhoto({ // Fungsi asynchronous yang mengembalikan Future
    required int idTransaksi, // Parameter properti yang diterima oleh class ini
    required String fotoBase64, // Parameter properti yang diterima oleh class ini
    required String conditionLabel, // Parameter properti yang diterima oleh class ini
    required String catatan, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await api.updateKondisiAlat( // Tunggu proses asynchronous hingga selesai
        idTransaksi: idTransaksi, // Eksekusi pernyataan/properti program
        statusKondisi: conditionLabel, // Eksekusi pernyataan/properti program
        catatan: catatan, // Eksekusi pernyataan/properti program
        fotoBase64: fotoBase64, // Eksekusi pernyataan/properti program
      );
      await refreshAllData(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  // Admin Master Data CRUD
  Future<void> saveMasterCatalogItem({ // Fungsi asynchronous yang mengembalikan Future
    int? existingDbId, // Eksekusi pernyataan/properti program
    required ItemType type, // Parameter properti yang diterima oleh class ini
    required int idKategori, // Parameter properti yang diterima oleh class ini
    required String name, // Parameter properti yang diterima oleh class ini
    required int stockOrDurasi, // Parameter properti yang diterima oleh class ini
    required int price, // Parameter properti yang diterima oleh class ini
    required String description, // Parameter properti yang diterima oleh class ini
    String? gambarDataOrPath, // Eksekusi pernyataan/properti program
  }) async { // Eksekusi pernyataan/properti program
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      if (type == ItemType.alat) { // Pengecekan kondisi percabangan
        await api.saveAlat( // Tunggu proses asynchronous hingga selesai
          idAlat: existingDbId, // Eksekusi pernyataan/properti program
          idKategori: idKategori, // Eksekusi pernyataan/properti program
          namaAlat: name, // Eksekusi pernyataan/properti program
          hargaSewa: price, // Eksekusi pernyataan/properti program
          stok: stockOrDurasi, // Eksekusi pernyataan/properti program
          deskripsi: description, // Eksekusi pernyataan/properti program
          gambar: gambarDataOrPath, // Eksekusi pernyataan/properti program
        );
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        await api.savePaket( // Tunggu proses asynchronous hingga selesai
          idPaket: existingDbId, // Eksekusi pernyataan/properti program
          idKategori: idKategori, // Eksekusi pernyataan/properti program
          namaPaket: name, // Eksekusi pernyataan/properti program
          durasiHari: stockOrDurasi.clamp(1, 365), // Eksekusi pernyataan/properti program
          hargaPaket: price, // Eksekusi pernyataan/properti program
          deskripsi: description, // Eksekusi pernyataan/properti program
          gambar: gambarDataOrPath, // Eksekusi pernyataan/properti program
        );
      }
      selectedMasterTab = type; // Eksekusi pernyataan/properti program
      editingCatalogItem = null; // Eksekusi pernyataan/properti program
      await refreshKatalog(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  Future<void> deleteMasterCatalogItem(CatalogItem item) async { // Fungsi asynchronous yang mengembalikan Future
    isBusy = true; // Eksekusi pernyataan/properti program
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      if (item.type == ItemType.alat) { // Pengecekan kondisi percabangan
        await api.deleteAlat(item.dbId); // Tunggu proses asynchronous hingga selesai
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        await api.deletePaket(item.dbId); // Tunggu proses asynchronous hingga selesai
      }
      await refreshKatalog(); // Tunggu proses asynchronous hingga selesai
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      isBusy = false; // Eksekusi pernyataan/properti program
      notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
    }
  }

  // Real 2-Way Chat (`pesan_chat` table) + Unreplied Count Sync
  Future<void> loadChat({int? partnerId}) async { // Fungsi asynchronous yang mengembalikan Future
    if (_currentUser == null) return; // Pengecekan kondisi percabangan
    if (_currentUser!.role == UserRole.admin) { // Pengecekan kondisi percabangan
      final threadRes = await api.fetchChatThreads(); // Inisialisasi nilai threadRes
      _chatThreads = threadRes.threads; // Eksekusi pernyataan/properti program
      final resolvedPartner = partnerId ?? // Inisialisasi nilai resolvedPartner
          selectedChatPartnerId ?? // Eksekusi pernyataan/properti program
          (_chatThreads.isNotEmpty ? _chatThreads.first.idUser : null); // Eksekusi pernyataan/properti program
      selectedChatPartnerId = resolvedPartner; // Eksekusi pernyataan/properti program
      final res = await api.fetchChatMessages(partnerId: resolvedPartner); // Inisialisasi nilai res
      _unrepliedChatCount = res.unrepliedTotal; // Eksekusi pernyataan/properti program
      _activeChatPartner = res.partner; // Eksekusi pernyataan/properti program
      _messages = res.messages; // Eksekusi pernyataan/properti program
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      final res = await api.fetchChatMessages(); // Inisialisasi nilai res
      _unrepliedChatCount = res.unrepliedTotal; // Eksekusi pernyataan/properti program
      _activeChatPartner = res.partner; // Eksekusi pernyataan/properti program
      _messages = res.messages; // Eksekusi pernyataan/properti program
    }
    notifyListeners(); // Beritahu seluruh widget pendengar agar tampilan otomatis ter-update
  }

  Future<void> sendChatMessage(String text) async { // Fungsi asynchronous yang mengembalikan Future
    final trimmed = text.trim(); // Inisialisasi nilai trimmed
    if (trimmed.isEmpty || _currentUser == null) return; // Pengecekan kondisi percabangan
    final recipient = _currentUser!.role == UserRole.admin // Inisialisasi nilai recipient
        ? (selectedChatPartnerId ?? _activeChatPartner?.idUser) // Eksekusi pernyataan/properti program
        : null; // Eksekusi pernyataan/properti program
    await api.sendChatMessage(pesan: trimmed, idPenerima: recipient); // Tunggu proses asynchronous hingga selesai
    // Reloading chat immediately updates `_unrepliedChatCount` -> drops to 0 when replied!
    await loadChat(partnerId: recipient); // Tunggu proses asynchronous hingga selesai
  }
}

class TaniSewaScope extends InheritedNotifier<TaniSewaState> { // Definisi class TaniSewaScope
  const TaniSewaScope({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required TaniSewaState state, // Parameter properti yang diterima oleh class ini
    required super.child, // Parameter properti yang diterima oleh class ini
  }) : super(notifier: state); // Eksekusi pernyataan/properti program

  static TaniSewaState of(BuildContext context) { // Eksekusi pernyataan/properti program
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // Inisialisasi nilai scope
    assert(scope != null, 'TaniSewaScope not found in widget tree.'); // Eksekusi pernyataan/properti program
    return scope!.notifier!; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}
