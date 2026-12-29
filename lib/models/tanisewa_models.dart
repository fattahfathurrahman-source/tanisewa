enum UserRole { penyewa, admin } // Definisi enum pilihan UserRole

enum ItemType { alat, paket } // Definisi enum pilihan ItemType

/// Exact `transaksi_sewa.status` ENUM values in MySQL.
enum TxStatus { // Definisi enum pilihan TxStatus
  belumBayar, // Eksekusi pernyataan/properti program
  menungguVerifikasi, // Eksekusi pernyataan/properti program
  dipesan, // Eksekusi pernyataan/properti program
  disewa, // Eksekusi pernyataan/properti program
  menungguDenda, // Eksekusi pernyataan/properti program
  verifikasiDenda, // Eksekusi pernyataan/properti program
  dikembalikan, // Eksekusi pernyataan/properti program
  ditolak, // Eksekusi pernyataan/properti program
  dibatalkan, // Eksekusi pernyataan/properti program
}

extension TxStatusX on TxStatus { // Ekstensi helper tambahan untuk tipe data
  String get dbValue { // Eksekusi pernyataan/properti program
    switch (this) { // Percabangan nilai menggunakan switch
      case TxStatus.belumBayar: // Kasus nilai yang diperiksa pada switch
        return 'belum_bayar'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.menungguVerifikasi: // Kasus nilai yang diperiksa pada switch
        return 'menunggu_verifikasi'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dipesan: // Kasus nilai yang diperiksa pada switch
        return 'dipesan'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.disewa: // Kasus nilai yang diperiksa pada switch
        return 'disewa'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.menungguDenda: // Kasus nilai yang diperiksa pada switch
        return 'menunggu_denda'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.verifikasiDenda: // Kasus nilai yang diperiksa pada switch
        return 'verifikasi_denda'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dikembalikan: // Kasus nilai yang diperiksa pada switch
        return 'dikembalikan'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.ditolak: // Kasus nilai yang diperiksa pada switch
        return 'ditolak'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dibatalkan: // Kasus nilai yang diperiksa pada switch
        return 'dibatalkan'; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  String get badgeLabel { // Eksekusi pernyataan/properti program
    switch (this) { // Percabangan nilai menggunakan switch
      case TxStatus.belumBayar: // Kasus nilai yang diperiksa pada switch
        return 'Belum Bayar'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.menungguVerifikasi: // Kasus nilai yang diperiksa pada switch
        return 'Menunggu Verifikasi'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dipesan: // Kasus nilai yang diperiksa pada switch
        return 'dipesan'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.disewa: // Kasus nilai yang diperiksa pada switch
        return 'disewa'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.menungguDenda: // Kasus nilai yang diperiksa pada switch
        return 'Menunggu Bayar Denda'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.verifikasiDenda: // Kasus nilai yang diperiksa pada switch
        return 'Verifikasi Denda'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dikembalikan: // Kasus nilai yang diperiksa pada switch
        return 'dikembalikan'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.ditolak: // Kasus nilai yang diperiksa pada switch
        return 'Ditolak'; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dibatalkan: // Kasus nilai yang diperiksa pada switch
        return 'Dibatalkan'; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  TxStatus? get nextRentalStage { // Eksekusi pernyataan/properti program
    switch (this) { // Percabangan nilai menggunakan switch
      case TxStatus.dipesan: // Kasus nilai yang diperiksa pada switch
        return TxStatus.disewa; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.disewa: // Kasus nilai yang diperiksa pada switch
        return TxStatus.dikembalikan; // Kembalikan hasil widget/nilai dari fungsi ini
      default: // Kasus bawaan jika tidak ada yang cocok
        return null; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  bool get isPaidAndVerified => // Eksekusi pernyataan/properti program
      this == TxStatus.dipesan || // Eksekusi pernyataan/properti program
      this == TxStatus.disewa || // Eksekusi pernyataan/properti program
      this == TxStatus.menungguDenda || // Eksekusi pernyataan/properti program
      this == TxStatus.verifikasiDenda || // Eksekusi pernyataan/properti program
      this == TxStatus.dikembalikan; // Eksekusi pernyataan/properti program

  static TxStatus fromDb(String? raw) { // Eksekusi pernyataan/properti program
    switch (raw) { // Percabangan nilai menggunakan switch
      case 'menunggu_verifikasi': // Kasus nilai yang diperiksa pada switch
        return TxStatus.menungguVerifikasi; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'dipesan': // Kasus nilai yang diperiksa pada switch
        return TxStatus.dipesan; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'disewa': // Kasus nilai yang diperiksa pada switch
        return TxStatus.disewa; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'menunggu_denda': // Kasus nilai yang diperiksa pada switch
        return TxStatus.menungguDenda; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'verifikasi_denda': // Kasus nilai yang diperiksa pada switch
        return TxStatus.verifikasiDenda; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'dikembalikan': // Kasus nilai yang diperiksa pada switch
        return TxStatus.dikembalikan; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'ditolak': // Kasus nilai yang diperiksa pada switch
        return TxStatus.ditolak; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'dibatalkan': // Kasus nilai yang diperiksa pada switch
        return TxStatus.dibatalkan; // Kembalikan hasil widget/nilai dari fungsi ini
      case 'belum_bayar': // Kasus nilai yang diperiksa pada switch
      default: // Kasus bawaan jika tidak ada yang cocok
        return TxStatus.belumBayar; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }
}

/// ERD Table: `kategori_alat`
class KategoriAlat { // Definisi class KategoriAlat
  final int idKategori; // Inisialisasi nilai variabel
  final String namaKategori; // Inisialisasi nilai variabel

  const KategoriAlat({ // Inisialisasi nilai variabel
    required this.idKategori, // Parameter properti yang diterima oleh class ini
    required this.namaKategori, // Parameter properti yang diterima oleh class ini
  });

  factory KategoriAlat.fromJson(Map<String, dynamic> json) => KategoriAlat( // Factory constructor untuk membuat objek dari data JSON
        idKategori: (json['id_kategori'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
        namaKategori: json['nama_kategori'] as String, // Ambil nilai field dari objek JSON respon server
      );

  Map<String, dynamic> toJson() => { // Eksekusi pernyataan/properti program
        'id_kategori': idKategori, // Eksekusi pernyataan/properti program
        'nama_kategori': namaKategori, // Eksekusi pernyataan/properti program
      };
}

/// ERD Table: `users`
class AppUser { // Definisi class AppUser
  final int idUser; // Inisialisasi nilai variabel
  final String name; // Inisialisasi nilai variabel
  final String email; // Inisialisasi nilai variabel
  final String phone; // Inisialisasi nilai variabel
  final String address; // Inisialisasi nilai variabel
  final UserRole role; // Inisialisasi nilai variabel

  const AppUser({ // Inisialisasi nilai variabel
    required this.idUser, // Parameter properti yang diterima oleh class ini
    required this.name, // Parameter properti yang diterima oleh class ini
    required this.email, // Parameter properti yang diterima oleh class ini
    required this.phone, // Parameter properti yang diterima oleh class ini
    required this.address, // Parameter properti yang diterima oleh class ini
    required this.role, // Parameter properti yang diterima oleh class ini
  });

  AppUser copyWith({ // Eksekusi pernyataan/properti program
    String? name, // Eksekusi pernyataan/properti program
    String? email, // Eksekusi pernyataan/properti program
    String? phone, // Eksekusi pernyataan/properti program
    String? address, // Eksekusi pernyataan/properti program
    UserRole? role, // Eksekusi pernyataan/properti program
  }) { // Eksekusi pernyataan/properti program
    return AppUser( // Kembalikan hasil widget/nilai dari fungsi ini
      idUser: idUser, // Eksekusi pernyataan/properti program
      name: name ?? this.name, // Parameter properti yang diterima oleh class ini
      email: email ?? this.email, // Parameter properti yang diterima oleh class ini
      phone: phone ?? this.phone, // Parameter properti yang diterima oleh class ini
      address: address ?? this.address, // Parameter properti yang diterima oleh class ini
      role: role ?? this.role, // Parameter properti yang diterima oleh class ini
    );
  }

  Map<String, dynamic> toJson() => { // Eksekusi pernyataan/properti program
        'id_user': idUser, // Eksekusi pernyataan/properti program
        'nama': name, // Eksekusi pernyataan/properti program
        'email': email, // Eksekusi pernyataan/properti program
        'no_hp': phone, // Eksekusi pernyataan/properti program
        'alamat': address, // Eksekusi pernyataan/properti program
        'role': role.name, // Eksekusi pernyataan/properti program
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser( // Factory constructor untuk membuat objek dari data JSON
        idUser: (json['id_user'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        name: (json['nama'] ?? json['name'] ?? '') as String, // Ambil nilai field dari objek JSON respon server
        email: (json['email'] ?? '') as String, // Ambil nilai field dari objek JSON respon server
        phone: (json['no_hp'] ?? json['phone'] ?? '') as String, // Ambil nilai field dari objek JSON respon server
        address: (json['alamat'] ?? json['address'] ?? '') as String, // Ambil nilai field dari objek JSON respon server
        role: json['role'] == 'admin' ? UserRole.admin : UserRole.penyewa, // Ambil nilai field dari objek JSON respon server
      );
}

/// ERD Tables: `alat` & `paket_sewa`
class CatalogItem { // Definisi class CatalogItem
  final String id; // Inisialisasi nilai variabel
  final int dbId; // Inisialisasi nilai variabel
  final int? idKategori; // Inisialisasi nilai variabel
  final String name; // Inisialisasi nilai variabel
  final String shortName; // Inisialisasi nilai variabel
  final String category; // Inisialisasi nilai variabel
  final ItemType type; // Inisialisasi nilai variabel
  final int durasiHari; // Inisialisasi nilai variabel
  final int pricePerDay; // Inisialisasi nilai variabel
  final int stock; // Inisialisasi nilai variabel
  final String imageSource; // Inisialisasi nilai variabel
  final String description; // Inisialisasi nilai variabel
  final List<String> specs; // Inisialisasi nilai variabel

  const CatalogItem({ // Inisialisasi nilai variabel
    required this.id, // Parameter properti yang diterima oleh class ini
    required this.dbId, // Parameter properti yang diterima oleh class ini
    required this.idKategori, // Parameter properti yang diterima oleh class ini
    required this.name, // Parameter properti yang diterima oleh class ini
    required this.shortName, // Parameter properti yang diterima oleh class ini
    required this.category, // Parameter properti yang diterima oleh class ini
    required this.type, // Parameter properti yang diterima oleh class ini
    this.durasiHari = 1, // Parameter properti yang diterima oleh class ini
    required this.pricePerDay, // Parameter properti yang diterima oleh class ini
    required this.stock, // Parameter properti yang diterima oleh class ini
    required this.imageSource, // Parameter properti yang diterima oleh class ini
    required this.description, // Parameter properti yang diterima oleh class ini
    required this.specs, // Parameter properti yang diterima oleh class ini
  });

  int get unitDailyRate => // Eksekusi pernyataan/properti program
      type == ItemType.paket && durasiHari > 0 // Eksekusi pernyataan/properti program
          ? (pricePerDay / durasiHari).round() // Eksekusi pernyataan/properti program
          : pricePerDay; // Eksekusi pernyataan/properti program

  factory CatalogItem.fromAlatJson(Map<String, dynamic> json) { // Factory constructor untuk membuat objek dari data JSON
    final idAlat = (json['id_alat'] as num).toInt(); // Inisialisasi nilai idAlat
    final nama = json['nama_alat'] as String; // Inisialisasi nilai nama
    final desc = (json['deskripsi'] as String?) ?? ''; // Inisialisasi nilai desc
    final specs = desc // Inisialisasi nilai specs
        .split(RegExp(r'[\n;]+')) // Eksekusi pernyataan/properti program
        .map((e) => e.trim()) // Eksekusi pernyataan/properti program
        .where((e) => e.isNotEmpty) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    return CatalogItem( // Kembalikan hasil widget/nilai dari fungsi ini
      id: 'alat-$idAlat', // Eksekusi pernyataan/properti program
      dbId: idAlat, // Eksekusi pernyataan/properti program
      idKategori: (json['id_kategori'] as num?)?.toInt(), // Ambil nilai field dari objek JSON respon server
      name: nama, // Eksekusi pernyataan/properti program
      shortName: nama, // Eksekusi pernyataan/properti program
      category: (json['nama_kategori'] as String?) ?? 'Umum', // Ambil nilai field dari objek JSON respon server
      type: ItemType.alat, // Eksekusi pernyataan/properti program
      durasiHari: 1, // Eksekusi pernyataan/properti program
      pricePerDay: (json['harga_sewa'] as num).round(), // Ambil nilai field dari objek JSON respon server
      stock: (json['stok'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
      imageSource: (json['gambar'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      description: desc, // Eksekusi pernyataan/properti program
      specs: specs, // Eksekusi pernyataan/properti program
    );
  }

  factory CatalogItem.fromPaketJson(Map<String, dynamic> json) { // Factory constructor untuk membuat objek dari data JSON
    final idPaket = (json['id_paket'] as num).toInt(); // Inisialisasi nilai idPaket
    final nama = json['nama_paket'] as String; // Inisialisasi nilai nama
    final desc = (json['deskripsi'] as String?) ?? ''; // Inisialisasi nilai desc
    final durasi = ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365); // Inisialisasi nilai durasi
    final specs = desc // Inisialisasi nilai specs
        .split(RegExp(r'[\n;+]+')) // Eksekusi pernyataan/properti program
        .map((e) => e.trim()) // Eksekusi pernyataan/properti program
        .where((e) => e.isNotEmpty) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    return CatalogItem( // Kembalikan hasil widget/nilai dari fungsi ini
      id: 'paket-$idPaket', // Eksekusi pernyataan/properti program
      dbId: idPaket, // Eksekusi pernyataan/properti program
      idKategori: (json['id_kategori'] as num?)?.toInt(), // Ambil nilai field dari objek JSON respon server
      name: nama, // Eksekusi pernyataan/properti program
      shortName: nama, // Eksekusi pernyataan/properti program
      category: (json['nama_kategori'] as String?) ?? 'Paket', // Ambil nilai field dari objek JSON respon server
      type: ItemType.paket, // Eksekusi pernyataan/properti program
      durasiHari: durasi, // Eksekusi pernyataan/properti program
      pricePerDay: (json['harga_paket'] as num).round(), // Ambil nilai field dari objek JSON respon server
      stock: 99, // Eksekusi pernyataan/properti program
      imageSource: (json['gambar'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      description: desc, // Eksekusi pernyataan/properti program
      specs: specs, // Eksekusi pernyataan/properti program
    );
  }
}

class CartEntry { // Definisi class CartEntry
  final String itemId; // Inisialisasi nilai variabel
  final int quantity; // Inisialisasi nilai variabel
  final bool checked; // Inisialisasi nilai variabel

  const CartEntry({ // Inisialisasi nilai variabel
    required this.itemId, // Parameter properti yang diterima oleh class ini
    required this.quantity, // Parameter properti yang diterima oleh class ini
    this.checked = true, // Parameter properti yang diterima oleh class ini
  });

  CartEntry copyWith({int? quantity, bool? checked}) => CartEntry( // Eksekusi pernyataan/properti program
        itemId: itemId, // Eksekusi pernyataan/properti program
        quantity: quantity ?? this.quantity, // Parameter properti yang diterima oleh class ini
        checked: checked ?? this.checked, // Parameter properti yang diterima oleh class ini
      );

  Map<String, dynamic> toJson() => { // Eksekusi pernyataan/properti program
        'itemId': itemId, // Eksekusi pernyataan/properti program
        'quantity': quantity, // Eksekusi pernyataan/properti program
        'checked': checked, // Eksekusi pernyataan/properti program
      };

  factory CartEntry.fromJson(Map<String, dynamic> json) => CartEntry( // Factory constructor untuk membuat objek dari data JSON
        itemId: json['itemId'] as String, // Ambil nilai field dari objek JSON respon server
        quantity: (json['quantity'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
        checked: json['checked'] as bool? ?? true, // Ambil nilai field dari objek JSON respon server
      );
}

/// ERD Table: `detail_transaksi`
class OrderItemSnapshot { // Definisi class OrderItemSnapshot
  final int? idDetail; // Inisialisasi nilai variabel
  final int? idAlat; // Inisialisasi nilai variabel
  final int? idPaket; // Inisialisasi nilai variabel
  final String itemId; // Inisialisasi nilai variabel
  final String name; // Inisialisasi nilai variabel
  final String imageSource; // Inisialisasi nilai variabel
  final int pricePerDay; // Inisialisasi nilai variabel
  final int quantity; // Inisialisasi nilai variabel
  final int subtotal; // Inisialisasi nilai variabel

  const OrderItemSnapshot({ // Inisialisasi nilai variabel
    this.idDetail, // Parameter properti yang diterima oleh class ini
    this.idAlat, // Parameter properti yang diterima oleh class ini
    this.idPaket, // Parameter properti yang diterima oleh class ini
    required this.itemId, // Parameter properti yang diterima oleh class ini
    required this.name, // Parameter properti yang diterima oleh class ini
    required this.imageSource, // Parameter properti yang diterima oleh class ini
    required this.pricePerDay, // Parameter properti yang diterima oleh class ini
    required this.quantity, // Parameter properti yang diterima oleh class ini
    int? subtotal, // Eksekusi pernyataan/properti program
  }) : subtotal = subtotal ?? (pricePerDay * quantity); // Eksekusi pernyataan/properti program

  int get dailySubtotal => pricePerDay * quantity; // Eksekusi pernyataan/properti program

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) { // Factory constructor untuk membuat objek dari data JSON
    final idAlat = (json['id_alat'] as num?)?.toInt(); // Inisialisasi nilai idAlat
    final idPaket = (json['id_paket'] as num?)?.toInt(); // Inisialisasi nilai idPaket
    final qty = (json['jumlah'] as num?)?.toInt() ?? 1; // Inisialisasi nilai qty
    final unit = (json['harga_satuan'] as num?)?.round() ?? 0; // Inisialisasi nilai unit
    return OrderItemSnapshot( // Kembalikan hasil widget/nilai dari fungsi ini
      idDetail: (json['id_detail'] as num?)?.toInt(), // Ambil nilai field dari objek JSON respon server
      idAlat: idAlat, // Eksekusi pernyataan/properti program
      idPaket: idPaket, // Eksekusi pernyataan/properti program
      itemId: idAlat != null ? 'alat-$idAlat' : 'paket-${idPaket ?? 0}', // Eksekusi pernyataan/properti program
      name: (json['nama_item'] as String?) ?? 'Item Sewa', // Ambil nilai field dari objek JSON respon server
      imageSource: (json['gambar_item'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      pricePerDay: unit, // Eksekusi pernyataan/properti program
      quantity: qty, // Eksekusi pernyataan/properti program
      subtotal: (json['subtotal'] as num?)?.round() ?? (unit * qty), // Ambil nilai field dari objek JSON respon server
    );
  }
}

/// ERD Table: `riwayat_kondisi`
class RiwayatKondisiEntry { // Definisi class RiwayatKondisiEntry
  final int idRiwayat; // Inisialisasi nilai variabel
  final int idTransaksi; // Inisialisasi nilai variabel
  final int? idAlat; // Inisialisasi nilai variabel
  final String statusKondisi; // Inisialisasi nilai variabel
  final String fotoKondisi; // Inisialisasi nilai variabel
  final String catatan; // Inisialisasi nilai variabel
  final String waktu; // Inisialisasi nilai variabel

  const RiwayatKondisiEntry({ // Inisialisasi nilai variabel
    required this.idRiwayat, // Parameter properti yang diterima oleh class ini
    required this.idTransaksi, // Parameter properti yang diterima oleh class ini
    this.idAlat, // Parameter properti yang diterima oleh class ini
    required this.statusKondisi, // Parameter properti yang diterima oleh class ini
    required this.fotoKondisi, // Parameter properti yang diterima oleh class ini
    required this.catatan, // Parameter properti yang diterima oleh class ini
    required this.waktu, // Parameter properti yang diterima oleh class ini
  });

  factory RiwayatKondisiEntry.fromJson(Map<String, dynamic> json) => // Factory constructor untuk membuat objek dari data JSON
      RiwayatKondisiEntry( // Eksekusi pernyataan/properti program
        idRiwayat: (json['id_riwayat'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
        idTransaksi: (json['id_transaksi'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        idAlat: (json['id_alat'] as num?)?.toInt(), // Ambil nilai field dari objek JSON respon server
        statusKondisi: (json['status_kondisi'] as String?) ?? 'Baik', // Ambil nilai field dari objek JSON respon server
        fotoKondisi: (json['foto_kondisi'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
        catatan: (json['catatan'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
        waktu: (json['waktu'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      );
}

/// ERD Table: `transaksi_sewa`
class RentalTransaction { // Definisi class RentalTransaction
  final int idTransaksi; // Inisialisasi nilai variabel
  final int idUser; // Inisialisasi nilai variabel
  final String tenantName; // Inisialisasi nilai variabel
  final String tenantEmail; // Inisialisasi nilai variabel
  final String tenantPhone; // Inisialisasi nilai variabel
  final String deliveryAddress; // Inisialisasi nilai variabel
  final List<OrderItemSnapshot> items; // Inisialisasi nilai variabel
  final List<RiwayatKondisiEntry> riwayatKondisi; // Inisialisasi nilai variabel
  final DateTime startDate; // Inisialisasi nilai variabel
  final int durationDays; // Inisialisasi nilai variabel
  final int totalAmount; // Inisialisasi nilai variabel
  final TxStatus status; // Inisialisasi nilai variabel
  final String paymentMethod; // Inisialisasi nilai variabel
  final String? buktiBayar; // Inisialisasi nilai variabel
  final int dendaNominal; // Inisialisasi nilai variabel
  final String? buktiDenda; // Inisialisasi nilai variabel
  final String? waktuBayar; // Inisialisasi nilai variabel
  final String? createdAt; // Inisialisasi nilai variabel

  const RentalTransaction({ // Inisialisasi nilai variabel
    required this.idTransaksi, // Parameter properti yang diterima oleh class ini
    required this.idUser, // Parameter properti yang diterima oleh class ini
    required this.tenantName, // Parameter properti yang diterima oleh class ini
    this.tenantEmail = '', // Parameter properti yang diterima oleh class ini
    required this.tenantPhone, // Parameter properti yang diterima oleh class ini
    required this.deliveryAddress, // Parameter properti yang diterima oleh class ini
    required this.items, // Parameter properti yang diterima oleh class ini
    required this.riwayatKondisi, // Parameter properti yang diterima oleh class ini
    required this.startDate, // Parameter properti yang diterima oleh class ini
    required this.durationDays, // Parameter properti yang diterima oleh class ini
    required this.totalAmount, // Parameter properti yang diterima oleh class ini
    required this.status, // Parameter properti yang diterima oleh class ini
    required this.paymentMethod, // Parameter properti yang diterima oleh class ini
    this.buktiBayar, // Parameter properti yang diterima oleh class ini
    this.dendaNominal = 0, // Parameter properti yang diterima oleh class ini
    this.buktiDenda, // Parameter properti yang diterima oleh class ini
    this.waktuBayar, // Parameter properti yang diterima oleh class ini
    this.createdAt, // Parameter properti yang diterima oleh class ini
  });

  String get code => 'TS-${idTransaksi.toString().padLeft(4, '0')}'; // Eksekusi pernyataan/properti program

  DateTime get endDate => startDate.add(Duration(days: durationDays)); // Eksekusi pernyataan/properti program

  /// Number of days overdue if status is still `disewa` past `endDate`.
  int get overdueDays { // Eksekusi pernyataan/properti program
    if (status != TxStatus.disewa) return 0; // Hanya hitung telat jika status masih disewa
    final now = DateTime.now(); // Ambil waktu sekarang
    final today = DateTime(now.year, now.month, now.day); // Tanggal hari ini tanpa jam
    final due = DateTime(endDate.year, endDate.month, endDate.day); // Tanggal batas pengembalian
    final diff = today.difference(due).inDays; // Hitung selisih hari lewat jatuh tempo
    return diff > 0 ? diff : 0; // Jika negatif/0 berarti belum terlambat
  }

  bool get isOverdue => overdueDays > 0; // Bernilai true jika sudah melewati tanggal kembali

  /// Daily rate across all items, used to estimate overdue penalty (100% daily rate/day).
  int get estimatedLateFee { // Eksekusi pernyataan/properti program
    if (overdueDays <= 0) return 0; // Tidak ada denda jika belum telat
    final dailyRate = // Hitung tarif sewa rata-rata per hari
        durationDays > 0 ? (totalAmount / durationDays).round() : totalAmount; // Eksekusi pernyataan/properti program
    return dailyRate * overdueDays; // Estimasi denda = tarif harian x jumlah hari telat
  }

  /// Effective penalty fee: finalized `dendaNominal` when stored in DB, or live estimate while overdue.
  int get effectiveLateFee => // Eksekusi pernyataan/properti program
      dendaNominal > 0 ? dendaNominal : estimatedLateFee; // Eksekusi pernyataan/properti program

  bool get hasLatePenalty => // Eksekusi pernyataan/properti program
      status == TxStatus.menungguDenda || // Eksekusi pernyataan/properti program
      status == TxStatus.verifikasiDenda || // Eksekusi pernyataan/properti program
      dendaNominal > 0 || // Eksekusi pernyataan/properti program
      isOverdue; // Eksekusi pernyataan/properti program

  String get summaryTitle { // Eksekusi pernyataan/properti program
    if (items.isEmpty) return 'Sewa Alat Pertanian'; // Pengecekan kondisi percabangan
    if (items.length == 1) return items.first.name; // Pengecekan kondisi percabangan
    return '${items.first.name} +${items.length - 1} lainnya'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  RiwayatKondisiEntry? get kondisiAwalEntry => // Eksekusi pernyataan/properti program
      riwayatKondisi.isNotEmpty ? riwayatKondisi.first : null; // Eksekusi pernyataan/properti program

  RiwayatKondisiEntry? get kondisiAkhirEntry => // Eksekusi pernyataan/properti program
      riwayatKondisi.length >= 2 ? riwayatKondisi.last : null; // Eksekusi pernyataan/properti program

  factory RentalTransaction.fromJson(Map<String, dynamic> json) { // Factory constructor untuk membuat objek dari data JSON
    final details = (json['details'] as List<dynamic>? ?? []) // Inisialisasi nilai details
        .map((e) => OrderItemSnapshot.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program
    final kondisiList = (json['riwayat_kondisi'] as List<dynamic>? ?? []) // Inisialisasi nilai kondisiList
        .map((e) => RiwayatKondisiEntry.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program

    return RentalTransaction( // Kembalikan hasil widget/nilai dari fungsi ini
      idTransaksi: (json['id_transaksi'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
      idUser: (json['id_user'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
      tenantName: (json['nama_penyewa'] as String?) ?? 'Penyewa', // Ambil nilai field dari objek JSON respon server
      tenantEmail: (json['email_penyewa'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      tenantPhone: (json['no_hp_penyewa'] as String?) ?? '-', // Ambil nilai field dari objek JSON respon server
      deliveryAddress: (json['alamat_pengiriman'] as String?) ?? '-', // Ambil nilai field dari objek JSON respon server
      items: details, // Eksekusi pernyataan/properti program
      riwayatKondisi: kondisiList, // Eksekusi pernyataan/properti program
      startDate: // Eksekusi pernyataan/properti program
          DateTime.tryParse((json['tanggal_sewa'] as String?) ?? '') ?? // Ambil nilai field dari objek JSON respon server
              DateTime.now(), // Eksekusi pernyataan/properti program
      durationDays: ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365), // Ambil nilai field dari objek JSON respon server
      totalAmount: (json['total_harga'] as num).round(), // Ambil nilai field dari objek JSON respon server
      status: TxStatusX.fromDb(json['status'] as String?), // Ambil nilai field dari objek JSON respon server
      paymentMethod: (json['metode_bayar'] as String?)?.isNotEmpty == true // Ambil nilai field dari objek JSON respon server
          ? (json['metode_bayar'] as String) // Ambil nilai field dari objek JSON respon server
          : 'Belum dipilih', // Eksekusi pernyataan/properti program
      buktiBayar: json['bukti_bayar'] as String?, // Ambil nilai field dari objek JSON respon server
      dendaNominal: (json['denda_nominal'] as num?)?.round() ?? 0, // Ambil nilai field dari objek JSON respon server
      buktiDenda: json['bukti_denda'] as String?, // Ambil nilai field dari objek JSON respon server
      waktuBayar: json['waktu_bayar'] as String?, // Ambil nilai field dari objek JSON respon server
      createdAt: json['created_at'] as String?, // Ambil nilai field dari objek JSON respon server
    );
  }
}

class TopRentedItem { // Definisi class TopRentedItem
  final String namaItem; // Inisialisasi nilai variabel
  final int totalUnit; // Inisialisasi nilai variabel
  final int totalOrder; // Inisialisasi nilai variabel
  final int totalOmzet; // Inisialisasi nilai variabel

  const TopRentedItem({ // Inisialisasi nilai variabel
    required this.namaItem, // Parameter properti yang diterima oleh class ini
    required this.totalUnit, // Parameter properti yang diterima oleh class ini
    required this.totalOrder, // Parameter properti yang diterima oleh class ini
    required this.totalOmzet, // Parameter properti yang diterima oleh class ini
  });

  factory TopRentedItem.fromJson(Map<String, dynamic> json) => TopRentedItem( // Factory constructor untuk membuat objek dari data JSON
        namaItem: (json['nama_item'] as String?) ?? 'Item', // Ambil nilai field dari objek JSON respon server
        totalUnit: (json['total_unit'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        totalOrder: (json['total_order'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        totalOmzet: (json['total_omzet'] as num?)?.round() ?? 0, // Ambil nilai field dari objek JSON respon server
      );
}

class LaporanPendapatan { // Definisi class LaporanPendapatan
  final int totalPendapatan; // Inisialisasi nilai variabel
  final int pendapatanBulanIni; // Inisialisasi nilai variabel
  final int totalTransaksiLunas; // Inisialisasi nilai variabel
  final int totalTerlambat; // Inisialisasi nilai variabel
  final List<TopRentedItem> topItems; // Inisialisasi nilai variabel

  const LaporanPendapatan({ // Inisialisasi nilai variabel
    required this.totalPendapatan, // Parameter properti yang diterima oleh class ini
    required this.pendapatanBulanIni, // Parameter properti yang diterima oleh class ini
    required this.totalTransaksiLunas, // Parameter properti yang diterima oleh class ini
    required this.totalTerlambat, // Parameter properti yang diterima oleh class ini
    required this.topItems, // Parameter properti yang diterima oleh class ini
  });

  factory LaporanPendapatan.fromJson(Map<String, dynamic> json) => // Factory constructor untuk membuat objek dari data JSON
      LaporanPendapatan( // Eksekusi pernyataan/properti program
        totalPendapatan: (json['total_pendapatan'] as num?)?.round() ?? 0, // Ambil nilai field dari objek JSON respon server
        pendapatanBulanIni: // Eksekusi pernyataan/properti program
            (json['pendapatan_bulan_ini'] as num?)?.round() ?? 0, // Ambil nilai field dari objek JSON respon server
        totalTransaksiLunas: // Eksekusi pernyataan/properti program
            (json['total_transaksi_lunas'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        totalTerlambat: (json['total_terlambat'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
        topItems: (json['top_items'] as List<dynamic>? ?? []) // Ambil nilai field dari objek JSON respon server
            .map((e) => TopRentedItem.fromJson(e as Map<String, dynamic>)) // Eksekusi pernyataan/properti program
            .toList(), // Eksekusi pernyataan/properti program
      );
}

class ChatThreadSummary { // Definisi class ChatThreadSummary
  final int idUser; // Inisialisasi nilai variabel
  final String nama; // Inisialisasi nilai variabel
  final String email; // Inisialisasi nilai variabel
  final String noHp; // Inisialisasi nilai variabel
  final String pesanTerakhir; // Inisialisasi nilai variabel
  final String? waktuTerakhir; // Inisialisasi nilai variabel
  final int unrepliedCount; // Inisialisasi nilai variabel

  const ChatThreadSummary({ // Inisialisasi nilai variabel
    required this.idUser, // Parameter properti yang diterima oleh class ini
    required this.nama, // Parameter properti yang diterima oleh class ini
    required this.email, // Parameter properti yang diterima oleh class ini
    required this.noHp, // Parameter properti yang diterima oleh class ini
    required this.pesanTerakhir, // Parameter properti yang diterima oleh class ini
    this.waktuTerakhir, // Parameter properti yang diterima oleh class ini
    this.unrepliedCount = 0, // Parameter properti yang diterima oleh class ini
  });

  factory ChatThreadSummary.fromJson(Map<String, dynamic> json) => // Factory constructor untuk membuat objek dari data JSON
      ChatThreadSummary( // Eksekusi pernyataan/properti program
        idUser: (json['id_user'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
        nama: (json['nama'] as String?) ?? 'Penyewa', // Ambil nilai field dari objek JSON respon server
        email: (json['email'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
        noHp: (json['no_hp'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
        pesanTerakhir: (json['pesan_terakhir'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
        waktuTerakhir: json['waktu_terakhir'] as String?, // Ambil nilai field dari objek JSON respon server
        unrepliedCount: (json['unreplied_count'] as num?)?.toInt() ?? 0, // Ambil nilai field dari objek JSON respon server
      );
}

/// ERD Table: `pesan_chat`
class ChatMessage { // Definisi class ChatMessage
  final int idChat; // Inisialisasi nilai variabel
  final int idPengirim; // Inisialisasi nilai variabel
  final int idPenerima; // Inisialisasi nilai variabel
  final String senderName; // Inisialisasi nilai variabel
  final bool isFromAdmin; // Inisialisasi nilai variabel
  final String text; // Inisialisasi nilai variabel
  final String timeLabel; // Inisialisasi nilai variabel

  const ChatMessage({ // Inisialisasi nilai variabel
    required this.idChat, // Parameter properti yang diterima oleh class ini
    required this.idPengirim, // Parameter properti yang diterima oleh class ini
    required this.idPenerima, // Parameter properti yang diterima oleh class ini
    required this.senderName, // Parameter properti yang diterima oleh class ini
    required this.isFromAdmin, // Parameter properti yang diterima oleh class ini
    required this.text, // Parameter properti yang diterima oleh class ini
    required this.timeLabel, // Parameter properti yang diterima oleh class ini
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) { // Factory constructor untuk membuat objek dari data JSON
    final rawWaktu = (json['waktu'] as String?) ?? ''; // Inisialisasi nilai rawWaktu
    String hhmm = rawWaktu; // Eksekusi pernyataan/properti program
    if (rawWaktu.length >= 16) { // Pengecekan kondisi percabangan
      hhmm = rawWaktu.substring(11, 16); // Eksekusi pernyataan/properti program
    }
    return ChatMessage( // Kembalikan hasil widget/nilai dari fungsi ini
      idChat: (json['id_chat'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
      idPengirim: (json['id_pengirim'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
      idPenerima: (json['id_penerima'] as num).toInt(), // Ambil nilai field dari objek JSON respon server
      senderName: (json['nama_pengirim'] as String?) ?? 'Pengguna', // Ambil nilai field dari objek JSON respon server
      isFromAdmin: json['role_pengirim'] == 'admin', // Ambil nilai field dari objek JSON respon server
      text: (json['pesan'] as String?) ?? '', // Ambil nilai field dari objek JSON respon server
      timeLabel: hhmm, // Eksekusi pernyataan/properti program
    );
  }
}
