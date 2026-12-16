import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/tanisewa_models.dart';
import '../services/local_storage.dart';
import '../services/tanisewa_api.dart';

class TaniSewaAssets {
  TaniSewaAssets._();

  static const String traktor = 'assets/images/img_01_traktor_tangan_quick_g1000.jpg';
  static const String fotoAwal = 'assets/images/img_02_foto_kondisi_awal.jpg';
  static const String paketPanen = 'assets/images/img_03_paket_panen.jpg';
  static const String pompaAir = 'assets/images/img_04_pompa_air_3_dim.jpg';
  static const String sprayer = 'assets/images/img_05_sprayer_elektrik_16l.jpg';
  static const String cultivator = 'assets/images/img_06_cultivator_mini.jpg';
  static const String perontokPadi = 'assets/images/img_07_mesin_perontok_padi.jpg';
  static const String potongRumput = 'assets/images/img_08_mesin_potong_rumput.jpg';
  static const String fotoAkhir = 'assets/images/img_09_foto_akhir_selesai.jpg';

  /// Maps known master upload filenames to local bundled assets for instant zero-latency display.
  static String? matchBundledAsset(String rawSource) {
    final lower = rawSource.trim().toLowerCase();
    for (final asset in const [
      traktor,
      fotoAwal,
      paketPanen,
      pompaAir,
      sprayer,
      cultivator,
      perontokPadi,
      potongRumput,
      fotoAkhir,
    ]) {
      final fileName = asset.split('/').last.toLowerCase();
      if (lower.endsWith(fileName)) {
        return asset;
      }
    }
    return null;
  }
}

class TaniSewaState extends ChangeNotifier {
  static const String _sessionKey = 'tanisewa_session_v3';
  static const String _baseUrlKey = 'tanisewa_api_url_v3';

  final LocalStorageAdapter _storage;
  final TaniSewaApiClient api;
  final bool enableRealtimePolling;

  AppUser? _currentUser;
  bool _rememberSession = true;
  bool isBusy = false;
  String? lastError;
  String? _pendingNotification;

  Timer? _realtimeTimer;
  bool _pollingInFlight = false;
  int _pollTick = 0;

  List<KategoriAlat> _kategoriList = [];
  List<CatalogItem> _alatList = [];
  List<CatalogItem> _paketList = [];
  List<CartEntry> _cart = [];
  List<RentalTransaction> _transactions = [];
  LaporanPendapatan? _laporan;

  // Chat state (real pesan_chat table) & unreplied incoming badge
  int _unrepliedChatCount = 0;
  List<ChatThreadSummary> _chatThreads = [];
  AppUser? _activeChatPartner;
  int? selectedChatPartnerId;
  List<ChatMessage> _messages = [];

  // Navigation context state
  String? selectedCatalogItemId;
  int? selectedTransactionId;
  ItemType selectedMasterTab = ItemType.alat;
  CatalogItem? editingCatalogItem;
  ItemType initialFormItemType = ItemType.alat;
  List<OrderItemSnapshot> pendingCheckoutItems = [];
  bool pendingCheckoutFromCart = true;

  TaniSewaState({
    LocalStorageAdapter? storage,
    TaniSewaApiClient? apiClient,
    this.enableRealtimePolling = true,
  })  : _storage = storage ?? createLocalStorage(),
        api = apiClient ?? TaniSewaApiClient();

  @override
  void dispose() {
    _stopRealtimeSync();
    super.dispose();
  }

  // Getters
  AppUser? get currentUser => _currentUser;
  bool get rememberSession => _rememberSession;
  String get apiBaseUrl => api.baseUrl;
  int get unrepliedChatCount => _unrepliedChatCount;
  LaporanPendapatan? get laporan => _laporan;

  String? consumeNotification() {
    final msg = _pendingNotification;
    _pendingNotification = null;
    return msg;
  }

  List<KategoriAlat> get kategoriList => List.unmodifiable(_kategoriList);
  List<CatalogItem> get alatList => List.unmodifiable(_alatList);
  List<CatalogItem> get paketList => List.unmodifiable(_paketList);
  List<CatalogItem> get catalog => [..._paketList, ..._alatList];

  List<CartEntry> get cart => List.unmodifiable(_cart);
  List<RentalTransaction> get transactions => List.unmodifiable(_transactions);

  List<ChatThreadSummary> get chatThreads => List.unmodifiable(_chatThreads);
  AppUser? get activeChatPartner => _activeChatPartner;
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  String resolveImageUrl(String? source) => api.resolveMediaUrl(source);

  CatalogItem? findCatalogItem(String? id) {
    final all = catalog;
    if (all.isEmpty) return null;
    if (id == null) return all.first;
    for (final item in all) {
      if (item.id == id) return item;
    }
    return all.first;
  }

  RentalTransaction? findTransaction(int? idTransaksi) {
    if (idTransaksi != null) {
      for (final tx in _transactions) {
        if (tx.idTransaksi == idTransaksi) return tx;
      }
    }
    return _transactions.isNotEmpty ? _transactions.first : null;
  }

  // Cart computed getters
  int get cartItemCount => _cart.length;

  int get checkedCartUnits {
    int total = 0;
    for (final entry in _cart) {
      if (entry.checked) total += entry.quantity;
    }
    return total;
  }

  int get checkedCartDailyTotal {
    int total = 0;
    for (final entry in _cart) {
      if (!entry.checked) continue;
      final item = findCatalogItem(entry.itemId);
      if (item != null) {
        total += item.unitDailyRate * entry.quantity;
      }
    }
    return total;
  }

  bool get areAllCartChecked =>
      _cart.isNotEmpty && _cart.every((entry) => entry.checked);

  // Admin dashboard stats
  int get totalMasterAlatCount => _alatList.length;
  int get totalMasterPaketCount => _paketList.length;

  int get countMenungguVerifikasi => _transactions
      .where((t) =>
          t.status == TxStatus.menungguVerifikasi ||
          t.status == TxStatus.verifikasiDenda)
      .length;

  int get countDipesan =>
      _transactions.where((t) => t.status == TxStatus.dipesan).length;

  int get countDisewa =>
      _transactions.where((t) => t.status == TxStatus.disewa).length;

  int get countDikembalikan =>
      _transactions.where((t) => t.status == TxStatus.dikembalikan).length;

  int get countTerlambat => _transactions
      .where((t) =>
          t.isOverdue ||
          t.status == TxStatus.menungguDenda ||
          t.status == TxStatus.verifikasiDenda)
      .length;

  int get totalPendapatanLunas => _transactions
      .where((t) => t.status.isPaidAndVerified)
      .fold<int>(0, (acc, t) => acc + t.totalAmount + t.dendaNominal);

  List<RentalTransaction> get paymentVerificationQueue => _transactions
      .where((t) =>
          t.status == TxStatus.menungguVerifikasi ||
          t.status == TxStatus.verifikasiDenda)
      .toList();

  List<RentalTransaction> get conditionPhotoQueue => _transactions
      .where(
          (t) => t.status == TxStatus.dipesan || t.status == TxStatus.disewa)
      .toList();

  List<RentalTransaction> get adminActionQueue => [
        ...paymentVerificationQueue,
        ...conditionPhotoQueue,
      ];

  String _cartKeyForUser(int idUser) => 'tanisewa_cart_user_$idUser';

  // Automatic Real-Time Background Sync (every 2.5 seconds while logged in)
  void _startRealtimeSync() {
    _stopRealtimeSync();
    if (!enableRealtimePolling || _currentUser == null) return;
    _realtimeTimer = Timer.periodic(
      const Duration(milliseconds: 2500),
      (_) => unawaited(_pollRealtimeSilent()),
    );
  }

  void _stopRealtimeSync() {
    _realtimeTimer?.cancel();
    _realtimeTimer = null;
  }

  Future<void> _pollRealtimeSilent() async {
    if (_pollingInFlight || _currentUser == null || isBusy) return;
    _pollingInFlight = true;
    try {
      _pollTick++;
      final futures = <Future<void>>[
        _silentRefreshTransaksi(),
        _silentRefreshChatBadge(),
        // Refresh catalog every 3rd tick (~7.5s) to sync live stock & Admin edits
        if (_pollTick % 3 == 0) _silentRefreshKatalog(),
      ];
      await Future.wait(futures);
      notifyListeners();
    } catch (_) {
      // Ignore transient background poll errors
    } finally {
      _pollingInFlight = false;
    }
  }

  Future<void> _silentRefreshTransaksi() async {
    if (_currentUser == null) return;
    final previousStatuses = {
      for (final t in _transactions) t.idTransaksi: t.status,
    };
    final previousKondisiCounts = {
      for (final t in _transactions)
        t.idTransaksi: t.riwayatKondisi.length,
    };
    final next = await api.fetchTransaksi();
    if (_transactions.isNotEmpty) {
      for (final t in next) {
        final oldStatus = previousStatuses[t.idTransaksi];
        final oldKondisi = previousKondisiCounts[t.idTransaksi] ?? 0;
        if (oldStatus != null && oldStatus != t.status) {
          _pendingNotification =
              'Status Sewa #${t.code} diperbarui menjadi "${t.status.badgeLabel}".';
          break;
        } else if (t.riwayatKondisi.length > oldKondisi) {
          _pendingNotification =
              'Foto kondisi alat untuk Sewa #${t.code} baru saja diunggah!';
          break;
        } else if (oldStatus == null &&
            _currentUser?.role == UserRole.admin) {
          _pendingNotification =
              'Pesanan baru #${t.code} dari ${t.tenantName} masuk!';
          break;
        }
      }
    }
    _transactions = next;
  }

  Future<void> _silentRefreshChatBadge() async {
    if (_currentUser == null) return;
    final prev = _unrepliedChatCount;
    final next = await api.fetchUnrepliedChatCount();
    if (next > prev && _pendingNotification == null) {
      _pendingNotification = 'Ada pesan chat konsultasi baru masuk!';
    }
    _unrepliedChatCount = next;
  }

  Future<void> _silentRefreshKatalog() async {
    final res = await api.fetchKatalog();
    _kategoriList = res.kategori;
    _alatList = res.alat;
    _paketList = res.paket;
    final validIds = catalog.map((e) => e.id).toSet();
    _cart.removeWhere((c) => !validIds.contains(c.itemId));
  }

  // Initialization & Server Config
  Future<void> initialize() async {
    try {
      final savedUrl = await _storage.read(_baseUrlKey);
      if (savedUrl != null && savedUrl.trim().isNotEmpty) {
        api.baseUrl = savedUrl;
      }

      final rawSession = await _storage.read(_sessionKey);
      if (rawSession != null && rawSession.isNotEmpty) {
        final decoded = jsonDecode(rawSession) as Map<String, dynamic>;
        final token = decoded['token'] as String?;
        if (token != null && token.isNotEmpty) {
          api.authToken = token;
          try {
            final me = await api.fetchMe();
            _currentUser = me;
            await _loadUserCart(me.idUser);
            await refreshAllData();
            _startRealtimeSync();
          } catch (_) {
            api.authToken = null;
            await _storage.delete(_sessionKey);
          }
        }
      } else {
        try {
          await refreshKatalog();
        } catch (_) {}
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateServerBaseUrl(String newUrl) async {
    api.baseUrl = newUrl;
    await _storage.write(_baseUrlKey, api.baseUrl);
    notifyListeners();
  }

  Future<Map<String, dynamic>> testServerConnection() async {
    return api.checkHealth();
  }

  Future<void> _saveSession(String token, AppUser user) async {
    if (_rememberSession) {
      await _storage.write(
        _sessionKey,
        jsonEncode({'token': token, 'user': user.toJson()}),
      );
    } else {
      await _storage.delete(_sessionKey);
    }
  }

  Future<void> _loadUserCart(int idUser) async {
    try {
      final raw = await _storage.read(_cartKeyForUser(idUser));
      if (raw == null || raw.isEmpty) {
        _cart = [];
        return;
      }
      final list = jsonDecode(raw) as List<dynamic>;
      _cart = list
          .map((e) => CartEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _cart = [];
    }
  }

  Future<void> _persistUserCart() async {
    final uid = _currentUser?.idUser;
    if (uid == null) return;
    await _storage.write(
      _cartKeyForUser(uid),
      jsonEncode(_cart.map((e) => e.toJson()).toList()),
    );
  }

  // Data Refresh Methods
  Future<void> refreshAllData() async {
    await Future.wait([
      refreshKatalog(),
      if (_currentUser != null) refreshTransaksi(),
      if (_currentUser != null) refreshChatBadge(),
      if (_currentUser?.role == UserRole.admin) refreshLaporan(),
    ]);
  }

  Future<void> refreshLaporan() async {
    if (_currentUser?.role != UserRole.admin) return;
    try {
      _laporan = await api.fetchLaporan();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refreshKatalog() async {
    await _silentRefreshKatalog();
    notifyListeners();
  }

  Future<void> refreshTransaksi() async {
    await _silentRefreshTransaksi();
    notifyListeners();
  }

  Future<void> refreshChatBadge() async {
    if (_currentUser == null) return;
    try {
      _unrepliedChatCount = await api.fetchUnrepliedChatCount();
      notifyListeners();
    } catch (_) {}
  }

  // Auth Actions
  void setRememberSession(bool val) {
    _rememberSession = val;
    notifyListeners();
  }

  Future<AppUser> login({
    required String email,
    required String password,
    String? expectedRole,
    bool remember = true,
  }) async {
    _rememberSession = remember;
    isBusy = true;
    lastError = null;
    notifyListeners();
    try {
      final res = await api.login(
        email: email,
        password: password,
        expectedRole: expectedRole,
      );
      _currentUser = res.user;
      await _saveSession(res.token, res.user);
      await _loadUserCart(res.user.idUser);
      await refreshAllData();
      _startRealtimeSync();
      return res.user;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<AppUser> registerPenyewa({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? address,
  }) async {
    isBusy = true;
    lastError = null;
    notifyListeners();
    try {
      final res = await api.register(
        nama: name,
        email: email,
        password: password,
        noHp: phone,
        alamat: address,
      );
      _currentUser = res.user;
      await _saveSession(res.token, res.user);
      _cart = [];
      await _persistUserCart();
      await refreshAllData();
      _startRealtimeSync();
      return res.user;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      final updated = await api.updateProfile(
        nama: name,
        noHp: phone,
        alamat: address,
      );
      _currentUser = updated;
      if (api.authToken != null) {
        await _saveSession(api.authToken!, updated);
      }
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> cancelTransaksi(int idTransaksi) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.cancelTransaksi(idTransaksi);
      await refreshAllData();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _stopRealtimeSync();
    await api.logout();
    await _storage.delete(_sessionKey);
    _currentUser = null;
    _unrepliedChatCount = 0;
    _laporan = null;
    _transactions = [];
    _messages = [];
    _chatThreads = [];
    _cart = [];
    notifyListeners();
  }

  // Cart Operations
  void addToCart(String itemId, {int quantity = 1}) {
    final item = findCatalogItem(itemId);
    if (item != null && item.type == ItemType.alat && item.stock <= 0) {
      return;
    }
    final idx = _cart.indexWhere((e) => e.itemId == itemId);
    if (idx >= 0) {
      final existing = _cart[idx];
      final maxQty = (item != null && item.type == ItemType.alat)
          ? item.stock
          : 99;
      _cart[idx] = existing.copyWith(
        quantity: (existing.quantity + quantity).clamp(1, maxQty),
        checked: true,
      );
    } else {
      _cart.add(CartEntry(itemId: itemId, quantity: quantity, checked: true));
    }
    unawaited(_persistUserCart());
    notifyListeners();
  }

  void updateCartQty(String itemId, int delta) {
    final idx = _cart.indexWhere((e) => e.itemId == itemId);
    if (idx < 0) return;
    final item = findCatalogItem(itemId);
    final maxStock =
        (item != null && item.type == ItemType.alat && item.stock > 0)
            ? item.stock
            : 99;
    final nextQty = (_cart[idx].quantity + delta).clamp(1, maxStock);
    _cart[idx] = _cart[idx].copyWith(quantity: nextQty, checked: true);
    unawaited(_persistUserCart());
    notifyListeners();
  }

  void toggleCartItem(String itemId, bool checked) {
    final idx = _cart.indexWhere((e) => e.itemId == itemId);
    if (idx < 0) return;
    _cart[idx] = _cart[idx].copyWith(checked: checked);
    unawaited(_persistUserCart());
    notifyListeners();
  }

  void toggleAllCart(bool checked) {
    _cart = _cart.map((e) => e.copyWith(checked: checked)).toList();
    unawaited(_persistUserCart());
    notifyListeners();
  }

  void removeCartItem(String itemId) {
    _cart.removeWhere((e) => e.itemId == itemId);
    unawaited(_persistUserCart());
    notifyListeners();
  }

  // Checkout Preparation
  void prepareCheckoutFromCart() {
    final snapshots = <OrderItemSnapshot>[];
    for (final entry in _cart) {
      if (!entry.checked) continue;
      final item = findCatalogItem(entry.itemId);
      if (item != null) {
        snapshots.add(
          OrderItemSnapshot(
            idAlat: item.type == ItemType.alat ? item.dbId : null,
            idPaket: item.type == ItemType.paket ? item.dbId : null,
            itemId: item.id,
            name: item.name,
            imageSource: item.imageSource,
            pricePerDay: item.unitDailyRate,
            quantity: entry.quantity,
          ),
        );
      }
    }
    pendingCheckoutItems = snapshots;
    pendingCheckoutFromCart = true;
    notifyListeners();
  }

  void prepareDirectCheckout(CatalogItem item) {
    pendingCheckoutItems = [
      OrderItemSnapshot(
        idAlat: item.type == ItemType.alat ? item.dbId : null,
        idPaket: item.type == ItemType.paket ? item.dbId : null,
        itemId: item.id,
        name: item.name,
        imageSource: item.imageSource,
        pricePerDay: item.unitDailyRate,
        quantity: 1,
      ),
    ];
    pendingCheckoutFromCart = false;
    notifyListeners();
  }

  Future<RentalTransaction> submitRentalOrder({
    required DateTime startDate,
    required DateTime endDate,
    required String phone,
    required String address,
  }) async {
    final rawDays = endDate.difference(startDate).inDays;
    final durationDays = rawDays > 0 ? rawDays : 1;
    final isoDate =
        '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';

    final payloadItems = pendingCheckoutItems
        .map((it) => {
              if (it.idAlat != null) 'id_alat': it.idAlat,
              if (it.idPaket != null) 'id_paket': it.idPaket,
              'jumlah': it.quantity,
            })
        .toList();

    isBusy = true;
    notifyListeners();
    try {
      final created = await api.createTransaksi(
        tanggalSewaIso: isoDate,
        durasiHari: durationDays,
        noHpPenyewa: phone,
        alamatPengiriman: address,
        items: payloadItems,
      );

      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(phone: phone, address: address);
      }
      if (pendingCheckoutFromCart) {
        _cart.removeWhere((e) => e.checked);
        await _persistUserCart();
      }
      selectedTransactionId = created.idTransaksi;
      await refreshAllData();
      return created;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> uploadBuktiPembayaran({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.uploadBuktiPembayaran(
        idTransaksi: idTransaksi,
        metodeBayar: metodeBayar,
        buktiBase64: buktiBase64,
      );
      selectedTransactionId = idTransaksi;
      await refreshTransaksi();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> verifikasiPembayaranAdmin({
    required int idTransaksi,
    required bool setujui,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.verifikasiPembayaran(
        idTransaksi: idTransaksi,
        keputusan: setujui ? 'setujui' : 'tolak',
      );
      await refreshAllData();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> uploadBuktiDenda({
    required int idTransaksi,
    required String metodeBayar,
    required String buktiBase64,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.uploadBuktiDenda(
        idTransaksi: idTransaksi,
        metodeBayar: metodeBayar,
        buktiBase64: buktiBase64,
      );
      selectedTransactionId = idTransaksi;
      await refreshTransaksi();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> verifikasiDendaAdmin({
    required int idTransaksi,
    required bool setujui,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.verifikasiDenda(
        idTransaksi: idTransaksi,
        keputusan: setujui ? 'setujui' : 'tolak',
      );
      await refreshAllData();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> advanceTransactionWithPhoto({
    required int idTransaksi,
    required String fotoBase64,
    required String conditionLabel,
    required String catatan,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      await api.updateKondisiAlat(
        idTransaksi: idTransaksi,
        statusKondisi: conditionLabel,
        catatan: catatan,
        fotoBase64: fotoBase64,
      );
      await refreshAllData();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  // Admin Master Data CRUD
  Future<void> saveMasterCatalogItem({
    int? existingDbId,
    required ItemType type,
    required int idKategori,
    required String name,
    required int stockOrDurasi,
    required int price,
    required String description,
    String? gambarDataOrPath,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      if (type == ItemType.alat) {
        await api.saveAlat(
          idAlat: existingDbId,
          idKategori: idKategori,
          namaAlat: name,
          hargaSewa: price,
          stok: stockOrDurasi,
          deskripsi: description,
          gambar: gambarDataOrPath,
        );
      } else {
        await api.savePaket(
          idPaket: existingDbId,
          idKategori: idKategori,
          namaPaket: name,
          durasiHari: stockOrDurasi.clamp(1, 365),
          hargaPaket: price,
          deskripsi: description,
          gambar: gambarDataOrPath,
        );
      }
      selectedMasterTab = type;
      editingCatalogItem = null;
      await refreshKatalog();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> deleteMasterCatalogItem(CatalogItem item) async {
    isBusy = true;
    notifyListeners();
    try {
      if (item.type == ItemType.alat) {
        await api.deleteAlat(item.dbId);
      } else {
        await api.deletePaket(item.dbId);
      }
      await refreshKatalog();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  // Real 2-Way Chat (`pesan_chat` table) + Unreplied Count Sync
  Future<void> loadChat({int? partnerId}) async {
    if (_currentUser == null) return;
    if (_currentUser!.role == UserRole.admin) {
      final threadRes = await api.fetchChatThreads();
      _chatThreads = threadRes.threads;
      final resolvedPartner = partnerId ??
          selectedChatPartnerId ??
          (_chatThreads.isNotEmpty ? _chatThreads.first.idUser : null);
      selectedChatPartnerId = resolvedPartner;
      final res = await api.fetchChatMessages(partnerId: resolvedPartner);
      _unrepliedChatCount = res.unrepliedTotal;
      _activeChatPartner = res.partner;
      _messages = res.messages;
    } else {
      final res = await api.fetchChatMessages();
      _unrepliedChatCount = res.unrepliedTotal;
      _activeChatPartner = res.partner;
      _messages = res.messages;
    }
    notifyListeners();
  }

  Future<void> sendChatMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _currentUser == null) return;
    final recipient = _currentUser!.role == UserRole.admin
        ? (selectedChatPartnerId ?? _activeChatPartner?.idUser)
        : null;
    await api.sendChatMessage(pesan: trimmed, idPenerima: recipient);
    // Reloading chat immediately updates `_unrepliedChatCount` -> drops to 0 when replied!
    await loadChat(partnerId: recipient);
  }
}

class TaniSewaScope extends InheritedNotifier<TaniSewaState> {
  const TaniSewaScope({
    super.key,
    required TaniSewaState state,
    required super.child,
  }) : super(notifier: state);

  static TaniSewaState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>();
    assert(scope != null, 'TaniSewaScope not found in widget tree.');
    return scope!.notifier!;
  }
}
