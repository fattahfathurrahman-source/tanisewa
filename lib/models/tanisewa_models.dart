enum UserRole { penyewa, admin }

enum ItemType { alat, paket }

/// Exact `transaksi_sewa.status` ENUM values in MySQL.
enum TxStatus {
  belumBayar,
  menungguVerifikasi,
  dipesan,
  disewa,
  menungguDenda,
  verifikasiDenda,
  dikembalikan,
  ditolak,
  dibatalkan,
}

extension TxStatusX on TxStatus {
  String get dbValue {
    switch (this) {
      case TxStatus.belumBayar:
        return 'belum_bayar';
      case TxStatus.menungguVerifikasi:
        return 'menunggu_verifikasi';
      case TxStatus.dipesan:
        return 'dipesan';
      case TxStatus.disewa:
        return 'disewa';
      case TxStatus.menungguDenda:
        return 'menunggu_denda';
      case TxStatus.verifikasiDenda:
        return 'verifikasi_denda';
      case TxStatus.dikembalikan:
        return 'dikembalikan';
      case TxStatus.ditolak:
        return 'ditolak';
      case TxStatus.dibatalkan:
        return 'dibatalkan';
    }
  }

  String get badgeLabel {
    switch (this) {
      case TxStatus.belumBayar:
        return 'Belum Bayar';
      case TxStatus.menungguVerifikasi:
        return 'Menunggu Verifikasi';
      case TxStatus.dipesan:
        return 'dipesan';
      case TxStatus.disewa:
        return 'disewa';
      case TxStatus.menungguDenda:
        return 'Menunggu Bayar Denda';
      case TxStatus.verifikasiDenda:
        return 'Verifikasi Denda';
      case TxStatus.dikembalikan:
        return 'dikembalikan';
      case TxStatus.ditolak:
        return 'Ditolak';
      case TxStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }

  TxStatus? get nextRentalStage {
    switch (this) {
      case TxStatus.dipesan:
        return TxStatus.disewa;
      case TxStatus.disewa:
        return TxStatus.dikembalikan;
      default:
        return null;
    }
  }

  bool get isPaidAndVerified =>
      this == TxStatus.dipesan ||
      this == TxStatus.disewa ||
      this == TxStatus.menungguDenda ||
      this == TxStatus.verifikasiDenda ||
      this == TxStatus.dikembalikan;

  static TxStatus fromDb(String? raw) {
    switch (raw) {
      case 'menunggu_verifikasi':
        return TxStatus.menungguVerifikasi;
      case 'dipesan':
        return TxStatus.dipesan;
      case 'disewa':
        return TxStatus.disewa;
      case 'menunggu_denda':
        return TxStatus.menungguDenda;
      case 'verifikasi_denda':
        return TxStatus.verifikasiDenda;
      case 'dikembalikan':
        return TxStatus.dikembalikan;
      case 'ditolak':
        return TxStatus.ditolak;
      case 'dibatalkan':
        return TxStatus.dibatalkan;
      case 'belum_bayar':
      default:
        return TxStatus.belumBayar;
    }
  }
}

/// ERD Table: `kategori_alat`
class KategoriAlat {
  final int idKategori;
  final String namaKategori;

  const KategoriAlat({
    required this.idKategori,
    required this.namaKategori,
  });

  factory KategoriAlat.fromJson(Map<String, dynamic> json) => KategoriAlat(
        idKategori: (json['id_kategori'] as num).toInt(),
        namaKategori: json['nama_kategori'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id_kategori': idKategori,
        'nama_kategori': namaKategori,
      };
}

/// ERD Table: `users`
class AppUser {
  final int idUser;
  final String name;
  final String email;
  final String phone;
  final String address;
  final UserRole role;

  const AppUser({
    required this.idUser,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
  });

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    UserRole? role,
  }) {
    return AppUser(
      idUser: idUser,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() => {
        'id_user': idUser,
        'nama': name,
        'email': email,
        'no_hp': phone,
        'alamat': address,
        'role': role.name,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        idUser: (json['id_user'] as num?)?.toInt() ?? 0,
        name: (json['nama'] ?? json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: (json['no_hp'] ?? json['phone'] ?? '') as String,
        address: (json['alamat'] ?? json['address'] ?? '') as String,
        role: json['role'] == 'admin' ? UserRole.admin : UserRole.penyewa,
      );
}

/// ERD Tables: `alat` & `paket_sewa`
class CatalogItem {
  final String id;
  final int dbId;
  final int? idKategori;
  final String name;
  final String shortName;
  final String category;
  final ItemType type;
  final int durasiHari;
  final int pricePerDay;
  final int stock;
  final String imageSource;
  final String description;
  final List<String> specs;

  const CatalogItem({
    required this.id,
    required this.dbId,
    required this.idKategori,
    required this.name,
    required this.shortName,
    required this.category,
    required this.type,
    this.durasiHari = 1,
    required this.pricePerDay,
    required this.stock,
    required this.imageSource,
    required this.description,
    required this.specs,
  });

  int get unitDailyRate =>
      type == ItemType.paket && durasiHari > 0
          ? (pricePerDay / durasiHari).round()
          : pricePerDay;

  factory CatalogItem.fromAlatJson(Map<String, dynamic> json) {
    final idAlat = (json['id_alat'] as num).toInt();
    final nama = json['nama_alat'] as String;
    final desc = (json['deskripsi'] as String?) ?? '';
    final specs = desc
        .split(RegExp(r'[\n;]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return CatalogItem(
      id: 'alat-$idAlat',
      dbId: idAlat,
      idKategori: (json['id_kategori'] as num?)?.toInt(),
      name: nama,
      shortName: nama,
      category: (json['nama_kategori'] as String?) ?? 'Umum',
      type: ItemType.alat,
      durasiHari: 1,
      pricePerDay: (json['harga_sewa'] as num).round(),
      stock: (json['stok'] as num?)?.toInt() ?? 0,
      imageSource: (json['gambar'] as String?) ?? '',
      description: desc,
      specs: specs,
    );
  }

  factory CatalogItem.fromPaketJson(Map<String, dynamic> json) {
    final idPaket = (json['id_paket'] as num).toInt();
    final nama = json['nama_paket'] as String;
    final desc = (json['deskripsi'] as String?) ?? '';
    final durasi = ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365);
    final specs = desc
        .split(RegExp(r'[\n;+]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return CatalogItem(
      id: 'paket-$idPaket',
      dbId: idPaket,
      idKategori: (json['id_kategori'] as num?)?.toInt(),
      name: nama,
      shortName: nama,
      category: (json['nama_kategori'] as String?) ?? 'Paket',
      type: ItemType.paket,
      durasiHari: durasi,
      pricePerDay: (json['harga_paket'] as num).round(),
      stock: 99,
      imageSource: (json['gambar'] as String?) ?? '',
      description: desc,
      specs: specs,
    );
  }
}

class CartEntry {
  final String itemId;
  final int quantity;
  final bool checked;

  const CartEntry({
    required this.itemId,
    required this.quantity,
    this.checked = true,
  });

  CartEntry copyWith({int? quantity, bool? checked}) => CartEntry(
        itemId: itemId,
        quantity: quantity ?? this.quantity,
        checked: checked ?? this.checked,
      );

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'quantity': quantity,
        'checked': checked,
      };

  factory CartEntry.fromJson(Map<String, dynamic> json) => CartEntry(
        itemId: json['itemId'] as String,
        quantity: (json['quantity'] as num).toInt(),
        checked: json['checked'] as bool? ?? true,
      );
}

/// ERD Table: `detail_transaksi`
class OrderItemSnapshot {
  final int? idDetail;
  final int? idAlat;
  final int? idPaket;
  final String itemId;
  final String name;
  final String imageSource;
  final int pricePerDay;
  final int quantity;
  final int subtotal;

  const OrderItemSnapshot({
    this.idDetail,
    this.idAlat,
    this.idPaket,
    required this.itemId,
    required this.name,
    required this.imageSource,
    required this.pricePerDay,
    required this.quantity,
    int? subtotal,
  }) : subtotal = subtotal ?? (pricePerDay * quantity);

  int get dailySubtotal => pricePerDay * quantity;

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) {
    final idAlat = (json['id_alat'] as num?)?.toInt();
    final idPaket = (json['id_paket'] as num?)?.toInt();
    final qty = (json['jumlah'] as num?)?.toInt() ?? 1;
    final unit = (json['harga_satuan'] as num?)?.round() ?? 0;
    return OrderItemSnapshot(
      idDetail: (json['id_detail'] as num?)?.toInt(),
      idAlat: idAlat,
      idPaket: idPaket,
      itemId: idAlat != null ? 'alat-$idAlat' : 'paket-${idPaket ?? 0}',
      name: (json['nama_item'] as String?) ?? 'Item Sewa',
      imageSource: (json['gambar_item'] as String?) ?? '',
      pricePerDay: unit,
      quantity: qty,
      subtotal: (json['subtotal'] as num?)?.round() ?? (unit * qty),
    );
  }
}

/// ERD Table: `riwayat_kondisi`
class RiwayatKondisiEntry {
  final int idRiwayat;
  final int idTransaksi;
  final int? idAlat;
  final String statusKondisi;
  final String fotoKondisi;
  final String catatan;
  final String waktu;

  const RiwayatKondisiEntry({
    required this.idRiwayat,
    required this.idTransaksi,
    this.idAlat,
    required this.statusKondisi,
    required this.fotoKondisi,
    required this.catatan,
    required this.waktu,
  });

  factory RiwayatKondisiEntry.fromJson(Map<String, dynamic> json) =>
      RiwayatKondisiEntry(
        idRiwayat: (json['id_riwayat'] as num).toInt(),
        idTransaksi: (json['id_transaksi'] as num?)?.toInt() ?? 0,
        idAlat: (json['id_alat'] as num?)?.toInt(),
        statusKondisi: (json['status_kondisi'] as String?) ?? 'Baik',
        fotoKondisi: (json['foto_kondisi'] as String?) ?? '',
        catatan: (json['catatan'] as String?) ?? '',
        waktu: (json['waktu'] as String?) ?? '',
      );
}

/// ERD Table: `transaksi_sewa`
class RentalTransaction {
  final int idTransaksi;
  final int idUser;
  final String tenantName;
  final String tenantEmail;
  final String tenantPhone;
  final String deliveryAddress;
  final List<OrderItemSnapshot> items;
  final List<RiwayatKondisiEntry> riwayatKondisi;
  final DateTime startDate;
  final int durationDays;
  final int totalAmount;
  final TxStatus status;
  final String paymentMethod;
  final String? buktiBayar;
  final int dendaNominal;
  final String? buktiDenda;
  final String? waktuBayar;
  final String? createdAt;

  const RentalTransaction({
    required this.idTransaksi,
    required this.idUser,
    required this.tenantName,
    this.tenantEmail = '',
    required this.tenantPhone,
    required this.deliveryAddress,
    required this.items,
    required this.riwayatKondisi,
    required this.startDate,
    required this.durationDays,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    this.buktiBayar,
    this.dendaNominal = 0,
    this.buktiDenda,
    this.waktuBayar,
    this.createdAt,
  });

  String get code => 'TS-${idTransaksi.toString().padLeft(4, '0')}';

  DateTime get endDate => startDate.add(Duration(days: durationDays));

  /// Number of days overdue if status is still `disewa` past `endDate`.
  int get overdueDays {
    if (status != TxStatus.disewa) return 0; // Hanya hitung telat jika status masih disewa
    final now = DateTime.now(); // Ambil waktu sekarang
    final today = DateTime(now.year, now.month, now.day); // Tanggal hari ini tanpa jam
    final due = DateTime(endDate.year, endDate.month, endDate.day); // Tanggal batas pengembalian
    final diff = today.difference(due).inDays; // Hitung selisih hari lewat jatuh tempo
    return diff > 0 ? diff : 0; // Jika negatif/0 berarti belum terlambat
  }

  bool get isOverdue => overdueDays > 0; // Bernilai true jika sudah melewati tanggal kembali

  /// Daily rate across all items, used to estimate overdue penalty (100% daily rate/day).
  int get estimatedLateFee {
    if (overdueDays <= 0) return 0; // Tidak ada denda jika belum telat
    final dailyRate = // Hitung tarif sewa rata-rata per hari
        durationDays > 0 ? (totalAmount / durationDays).round() : totalAmount;
    return dailyRate * overdueDays; // Estimasi denda = tarif harian x jumlah hari telat
  }

  /// Effective penalty fee: finalized `dendaNominal` when stored in DB, or live estimate while overdue.
  int get effectiveLateFee =>
      dendaNominal > 0 ? dendaNominal : estimatedLateFee;

  bool get hasLatePenalty =>
      status == TxStatus.menungguDenda ||
      status == TxStatus.verifikasiDenda ||
      dendaNominal > 0 ||
      isOverdue;

  String get summaryTitle {
    if (items.isEmpty) return 'Sewa Alat Pertanian';
    if (items.length == 1) return items.first.name;
    return '${items.first.name} +${items.length - 1} lainnya';
  }

  RiwayatKondisiEntry? get kondisiAwalEntry =>
      riwayatKondisi.isNotEmpty ? riwayatKondisi.first : null;

  RiwayatKondisiEntry? get kondisiAkhirEntry =>
      riwayatKondisi.length >= 2 ? riwayatKondisi.last : null;

  factory RentalTransaction.fromJson(Map<String, dynamic> json) {
    final details = (json['details'] as List<dynamic>? ?? [])
        .map((e) => OrderItemSnapshot.fromJson(e as Map<String, dynamic>))
        .toList();
    final kondisiList = (json['riwayat_kondisi'] as List<dynamic>? ?? [])
        .map((e) => RiwayatKondisiEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    return RentalTransaction(
      idTransaksi: (json['id_transaksi'] as num).toInt(),
      idUser: (json['id_user'] as num).toInt(),
      tenantName: (json['nama_penyewa'] as String?) ?? 'Penyewa',
      tenantEmail: (json['email_penyewa'] as String?) ?? '',
      tenantPhone: (json['no_hp_penyewa'] as String?) ?? '-',
      deliveryAddress: (json['alamat_pengiriman'] as String?) ?? '-',
      items: details,
      riwayatKondisi: kondisiList,
      startDate:
          DateTime.tryParse((json['tanggal_sewa'] as String?) ?? '') ??
              DateTime.now(),
      durationDays: ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365),
      totalAmount: (json['total_harga'] as num).round(),
      status: TxStatusX.fromDb(json['status'] as String?),
      paymentMethod: (json['metode_bayar'] as String?)?.isNotEmpty == true
          ? (json['metode_bayar'] as String)
          : 'Belum dipilih',
      buktiBayar: json['bukti_bayar'] as String?,
      dendaNominal: (json['denda_nominal'] as num?)?.round() ?? 0,
      buktiDenda: json['bukti_denda'] as String?,
      waktuBayar: json['waktu_bayar'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class TopRentedItem {
  final String namaItem;
  final int totalUnit;
  final int totalOrder;
  final int totalOmzet;

  const TopRentedItem({
    required this.namaItem,
    required this.totalUnit,
    required this.totalOrder,
    required this.totalOmzet,
  });

  factory TopRentedItem.fromJson(Map<String, dynamic> json) => TopRentedItem(
        namaItem: (json['nama_item'] as String?) ?? 'Item',
        totalUnit: (json['total_unit'] as num?)?.toInt() ?? 0,
        totalOrder: (json['total_order'] as num?)?.toInt() ?? 0,
        totalOmzet: (json['total_omzet'] as num?)?.round() ?? 0,
      );
}

class LaporanPendapatan {
  final int totalPendapatan;
  final int pendapatanBulanIni;
  final int totalTransaksiLunas;
  final int totalTerlambat;
  final List<TopRentedItem> topItems;

  const LaporanPendapatan({
    required this.totalPendapatan,
    required this.pendapatanBulanIni,
    required this.totalTransaksiLunas,
    required this.totalTerlambat,
    required this.topItems,
  });

  factory LaporanPendapatan.fromJson(Map<String, dynamic> json) =>
      LaporanPendapatan(
        totalPendapatan: (json['total_pendapatan'] as num?)?.round() ?? 0,
        pendapatanBulanIni:
            (json['pendapatan_bulan_ini'] as num?)?.round() ?? 0,
        totalTransaksiLunas:
            (json['total_transaksi_lunas'] as num?)?.toInt() ?? 0,
        totalTerlambat: (json['total_terlambat'] as num?)?.toInt() ?? 0,
        topItems: (json['top_items'] as List<dynamic>? ?? [])
            .map((e) => TopRentedItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ChatThreadSummary {
  final int idUser;
  final String nama;
  final String email;
  final String noHp;
  final String pesanTerakhir;
  final String? waktuTerakhir;
  final int unrepliedCount;

  const ChatThreadSummary({
    required this.idUser,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.pesanTerakhir,
    this.waktuTerakhir,
    this.unrepliedCount = 0,
  });

  factory ChatThreadSummary.fromJson(Map<String, dynamic> json) =>
      ChatThreadSummary(
        idUser: (json['id_user'] as num).toInt(),
        nama: (json['nama'] as String?) ?? 'Penyewa',
        email: (json['email'] as String?) ?? '',
        noHp: (json['no_hp'] as String?) ?? '',
        pesanTerakhir: (json['pesan_terakhir'] as String?) ?? '',
        waktuTerakhir: json['waktu_terakhir'] as String?,
        unrepliedCount: (json['unreplied_count'] as num?)?.toInt() ?? 0,
      );
}

/// ERD Table: `pesan_chat`
class ChatMessage {
  final int idChat;
  final int idPengirim;
  final int idPenerima;
  final String senderName;
  final bool isFromAdmin;
  final String text;
  final String timeLabel;

  const ChatMessage({
    required this.idChat,
    required this.idPengirim,
    required this.idPenerima,
    required this.senderName,
    required this.isFromAdmin,
    required this.text,
    required this.timeLabel,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawWaktu = (json['waktu'] as String?) ?? '';
    String hhmm = rawWaktu;
    if (rawWaktu.length >= 16) {
      hhmm = rawWaktu.substring(11, 16);
    }
    return ChatMessage(
      idChat: (json['id_chat'] as num).toInt(),
      idPengirim: (json['id_pengirim'] as num).toInt(),
      idPenerima: (json['id_penerima'] as num).toInt(),
      senderName: (json['nama_pengirim'] as String?) ?? 'Pengguna',
      isFromAdmin: json['role_pengirim'] == 'admin',
      text: (json['pesan'] as String?) ?? '',
      timeLabel: hhmm,
    );
  }
}
