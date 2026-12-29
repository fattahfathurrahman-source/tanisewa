enum UserRole { penyewa, admin } // daftar pilihan UserRole

enum ItemType { alat, paket } // daftar pilihan ItemType

/// Exact `transaksi_sewa.status` ENUM values in MySQL.
enum TxStatus { // daftar pilihan TxStatus
  belumBayar, // jalankan perintah ini
  menungguVerifikasi, // jalankan perintah ini
  dipesan, // jalankan perintah ini
  disewa, // jalankan perintah ini
  menungguDenda, // jalankan perintah ini
  verifikasiDenda, // jalankan perintah ini
  dikembalikan, // jalankan perintah ini
  ditolak, // jalankan perintah ini
  dibatalkan, // jalankan perintah ini
}

extension TxStatusX on TxStatus { // tambahan fungsi bantu
  String get dbValue { // jalankan perintah ini
    switch (this) { // pilih jalur sesuai nilainya
      case TxStatus.belumBayar: // kalau nilainya cocok dengan ini
        return 'belum_bayar'; // kirim hasil baliknya
      case TxStatus.menungguVerifikasi: // kalau nilainya cocok dengan ini
        return 'menunggu_verifikasi'; // kirim hasil baliknya
      case TxStatus.dipesan: // kalau nilainya cocok dengan ini
        return 'dipesan'; // kirim hasil baliknya
      case TxStatus.disewa: // kalau nilainya cocok dengan ini
        return 'disewa'; // kirim hasil baliknya
      case TxStatus.menungguDenda: // kalau nilainya cocok dengan ini
        return 'menunggu_denda'; // kirim hasil baliknya
      case TxStatus.verifikasiDenda: // kalau nilainya cocok dengan ini
        return 'verifikasi_denda'; // kirim hasil baliknya
      case TxStatus.dikembalikan: // kalau nilainya cocok dengan ini
        return 'dikembalikan'; // kirim hasil baliknya
      case TxStatus.ditolak: // kalau nilainya cocok dengan ini
        return 'ditolak'; // kirim hasil baliknya
      case TxStatus.dibatalkan: // kalau nilainya cocok dengan ini
        return 'dibatalkan'; // kirim hasil baliknya
    }
  }

  String get badgeLabel { // jalankan perintah ini
    switch (this) { // pilih jalur sesuai nilainya
      case TxStatus.belumBayar: // kalau nilainya cocok dengan ini
        return 'Belum Bayar'; // kirim hasil baliknya
      case TxStatus.menungguVerifikasi: // kalau nilainya cocok dengan ini
        return 'Menunggu Verifikasi'; // kirim hasil baliknya
      case TxStatus.dipesan: // kalau nilainya cocok dengan ini
        return 'dipesan'; // kirim hasil baliknya
      case TxStatus.disewa: // kalau nilainya cocok dengan ini
        return 'disewa'; // kirim hasil baliknya
      case TxStatus.menungguDenda: // kalau nilainya cocok dengan ini
        return 'Menunggu Bayar Denda'; // kirim hasil baliknya
      case TxStatus.verifikasiDenda: // kalau nilainya cocok dengan ini
        return 'Verifikasi Denda'; // kirim hasil baliknya
      case TxStatus.dikembalikan: // kalau nilainya cocok dengan ini
        return 'dikembalikan'; // kirim hasil baliknya
      case TxStatus.ditolak: // kalau nilainya cocok dengan ini
        return 'Ditolak'; // kirim hasil baliknya
      case TxStatus.dibatalkan: // kalau nilainya cocok dengan ini
        return 'Dibatalkan'; // kirim hasil baliknya
    }
  }

  TxStatus? get nextRentalStage { // jalankan perintah ini
    switch (this) { // pilih jalur sesuai nilainya
      case TxStatus.dipesan: // kalau nilainya cocok dengan ini
        return TxStatus.disewa; // kirim hasil baliknya
      case TxStatus.disewa: // kalau nilainya cocok dengan ini
        return TxStatus.dikembalikan; // kirim hasil baliknya
      default: // pilihan bawaan kalau gak ada yang cocok
        return null; // kirim hasil baliknya
    }
  }

  bool get isPaidAndVerified => // jalankan perintah ini
      this == TxStatus.dipesan || // jalankan perintah ini
      this == TxStatus.disewa || // jalankan perintah ini
      this == TxStatus.menungguDenda || // jalankan perintah ini
      this == TxStatus.verifikasiDenda || // jalankan perintah ini
      this == TxStatus.dikembalikan; // jalankan perintah ini

  static TxStatus fromDb(String? raw) { // jalankan perintah ini
    switch (raw) { // pilih jalur sesuai nilainya
      case 'menunggu_verifikasi': // kalau nilainya cocok dengan ini
        return TxStatus.menungguVerifikasi; // kirim hasil baliknya
      case 'dipesan': // kalau nilainya cocok dengan ini
        return TxStatus.dipesan; // kirim hasil baliknya
      case 'disewa': // kalau nilainya cocok dengan ini
        return TxStatus.disewa; // kirim hasil baliknya
      case 'menunggu_denda': // kalau nilainya cocok dengan ini
        return TxStatus.menungguDenda; // kirim hasil baliknya
      case 'verifikasi_denda': // kalau nilainya cocok dengan ini
        return TxStatus.verifikasiDenda; // kirim hasil baliknya
      case 'dikembalikan': // kalau nilainya cocok dengan ini
        return TxStatus.dikembalikan; // kirim hasil baliknya
      case 'ditolak': // kalau nilainya cocok dengan ini
        return TxStatus.ditolak; // kirim hasil baliknya
      case 'dibatalkan': // kalau nilainya cocok dengan ini
        return TxStatus.dibatalkan; // kirim hasil baliknya
      case 'belum_bayar': // kalau nilainya cocok dengan ini
      default: // pilihan bawaan kalau gak ada yang cocok
        return TxStatus.belumBayar; // kirim hasil baliknya
    }
  }
}

/// ERD Table: `kategori_alat`
class KategoriAlat { // cetakan data KategoriAlat
  final int idKategori; // siapkan variabel data
  final String namaKategori; // siapkan variabel data

  const KategoriAlat({ // siapkan variabel data
    required this.idKategori, // data wajib yang diterima bagian ini
    required this.namaKategori, // data wajib yang diterima bagian ini
  });

  factory KategoriAlat.fromJson(Map<String, dynamic> json) => KategoriAlat( // ubah data JSON dari server jadi objek Dart
        idKategori: (json['id_kategori'] as num).toInt(), // ambil isi data dari respon server
        namaKategori: json['nama_kategori'] as String, // ambil isi data dari respon server
      );

  Map<String, dynamic> toJson() => { // jalankan perintah ini
        'id_kategori': idKategori, // teks yang dikirim atau ditampilkan
        'nama_kategori': namaKategori, // teks yang dikirim atau ditampilkan
      };
}

/// ERD Table: `users`
class AppUser { // cetakan data AppUser
  final int idUser; // siapkan variabel data
  final String name; // siapkan variabel data
  final String email; // siapkan variabel data
  final String phone; // siapkan variabel data
  final String address; // siapkan variabel data
  final UserRole role; // siapkan variabel data

  const AppUser({ // siapkan variabel data
    required this.idUser, // data wajib yang diterima bagian ini
    required this.name, // data wajib yang diterima bagian ini
    required this.email, // data wajib yang diterima bagian ini
    required this.phone, // data wajib yang diterima bagian ini
    required this.address, // data wajib yang diterima bagian ini
    required this.role, // data wajib yang diterima bagian ini
  });

  AppUser copyWith({ // jalankan perintah ini
    String? name, // jalankan perintah ini
    String? email, // jalankan perintah ini
    String? phone, // jalankan perintah ini
    String? address, // jalankan perintah ini
    UserRole? role, // jalankan perintah ini
  }) { // jalankan perintah ini
    return AppUser( // kirim hasil baliknya
      idUser: idUser, // isi nilai untuk idUser
      name: name ?? this.name, // data wajib yang diterima bagian ini
      email: email ?? this.email, // data wajib yang diterima bagian ini
      phone: phone ?? this.phone, // data wajib yang diterima bagian ini
      address: address ?? this.address, // data wajib yang diterima bagian ini
      role: role ?? this.role, // data wajib yang diterima bagian ini
    );
  }

  Map<String, dynamic> toJson() => { // jalankan perintah ini
        'id_user': idUser, // teks yang dikirim atau ditampilkan
        'nama': name, // teks yang dikirim atau ditampilkan
        'email': email, // teks yang dikirim atau ditampilkan
        'no_hp': phone, // teks yang dikirim atau ditampilkan
        'alamat': address, // teks yang dikirim atau ditampilkan
        'role': role.name, // teks yang dikirim atau ditampilkan
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser( // ubah data JSON dari server jadi objek Dart
        idUser: (json['id_user'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        name: (json['nama'] ?? json['name'] ?? '') as String, // ambil isi data dari respon server
        email: (json['email'] ?? '') as String, // ambil isi data dari respon server
        phone: (json['no_hp'] ?? json['phone'] ?? '') as String, // ambil isi data dari respon server
        address: (json['alamat'] ?? json['address'] ?? '') as String, // ambil isi data dari respon server
        role: json['role'] == 'admin' ? UserRole.admin : UserRole.penyewa, // ambil isi data dari respon server
      );
}

/// ERD Tables: `alat` & `paket_sewa`
class CatalogItem { // cetakan data CatalogItem
  final String id; // siapkan variabel data
  final int dbId; // siapkan variabel data
  final int? idKategori; // siapkan variabel data
  final String name; // siapkan variabel data
  final String shortName; // siapkan variabel data
  final String category; // siapkan variabel data
  final ItemType type; // siapkan variabel data
  final int durasiHari; // siapkan variabel data
  final int pricePerDay; // siapkan variabel data
  final int stock; // siapkan variabel data
  final String imageSource; // siapkan variabel data
  final String description; // siapkan variabel data
  final List<String> specs; // siapkan variabel data

  const CatalogItem({ // siapkan variabel data
    required this.id, // data wajib yang diterima bagian ini
    required this.dbId, // data wajib yang diterima bagian ini
    required this.idKategori, // data wajib yang diterima bagian ini
    required this.name, // data wajib yang diterima bagian ini
    required this.shortName, // data wajib yang diterima bagian ini
    required this.category, // data wajib yang diterima bagian ini
    required this.type, // data wajib yang diterima bagian ini
    this.durasiHari = 1, // data wajib yang diterima bagian ini
    required this.pricePerDay, // data wajib yang diterima bagian ini
    required this.stock, // data wajib yang diterima bagian ini
    required this.imageSource, // data wajib yang diterima bagian ini
    required this.description, // data wajib yang diterima bagian ini
    required this.specs, // data wajib yang diterima bagian ini
  });

  int get unitDailyRate => // jalankan perintah ini
      type == ItemType.paket && durasiHari > 0 // jalankan perintah ini
          ? (pricePerDay / durasiHari).round() // jalankan perintah ini
          : pricePerDay; // jalankan perintah ini

  factory CatalogItem.fromAlatJson(Map<String, dynamic> json) { // ubah data JSON dari server jadi objek Dart
    final idAlat = (json['id_alat'] as num).toInt(); // siapkan variabel idAlat
    final nama = json['nama_alat'] as String; // siapkan variabel nama
    final desc = (json['deskripsi'] as String?) ?? ''; // siapkan variabel desc
    final specs = desc // siapkan variabel specs
        .split(RegExp(r'[\n;]+')) // jalankan perintah ini
        .map((e) => e.trim()) // jalankan perintah ini
        .where((e) => e.isNotEmpty) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    return CatalogItem( // kirim hasil baliknya
      id: 'alat-$idAlat', // isi nilai untuk id
      dbId: idAlat, // isi nilai untuk dbId
      idKategori: (json['id_kategori'] as num?)?.toInt(), // ambil isi data dari respon server
      name: nama, // isi nilai untuk name
      shortName: nama, // isi nilai untuk shortName
      category: (json['nama_kategori'] as String?) ?? 'Umum', // ambil isi data dari respon server
      type: ItemType.alat, // isi nilai untuk type
      durasiHari: 1, // isi nilai untuk durasiHari
      pricePerDay: (json['harga_sewa'] as num).round(), // ambil isi data dari respon server
      stock: (json['stok'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
      imageSource: (json['gambar'] as String?) ?? '', // ambil isi data dari respon server
      description: desc, // isi nilai untuk description
      specs: specs, // isi nilai untuk specs
    );
  }

  factory CatalogItem.fromPaketJson(Map<String, dynamic> json) { // ubah data JSON dari server jadi objek Dart
    final idPaket = (json['id_paket'] as num).toInt(); // siapkan variabel idPaket
    final nama = json['nama_paket'] as String; // siapkan variabel nama
    final desc = (json['deskripsi'] as String?) ?? ''; // siapkan variabel desc
    final durasi = ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365); // siapkan variabel durasi
    final specs = desc // siapkan variabel specs
        .split(RegExp(r'[\n;+]+')) // jalankan perintah ini
        .map((e) => e.trim()) // jalankan perintah ini
        .where((e) => e.isNotEmpty) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    return CatalogItem( // kirim hasil baliknya
      id: 'paket-$idPaket', // isi nilai untuk id
      dbId: idPaket, // isi nilai untuk dbId
      idKategori: (json['id_kategori'] as num?)?.toInt(), // ambil isi data dari respon server
      name: nama, // isi nilai untuk name
      shortName: nama, // isi nilai untuk shortName
      category: (json['nama_kategori'] as String?) ?? 'Paket', // ambil isi data dari respon server
      type: ItemType.paket, // isi nilai untuk type
      durasiHari: durasi, // isi nilai untuk durasiHari
      pricePerDay: (json['harga_paket'] as num).round(), // ambil isi data dari respon server
      stock: 99, // isi nilai untuk stock
      imageSource: (json['gambar'] as String?) ?? '', // ambil isi data dari respon server
      description: desc, // isi nilai untuk description
      specs: specs, // isi nilai untuk specs
    );
  }
}

class CartEntry { // cetakan data CartEntry
  final String itemId; // siapkan variabel data
  final int quantity; // siapkan variabel data
  final bool checked; // siapkan variabel data

  const CartEntry({ // siapkan variabel data
    required this.itemId, // data wajib yang diterima bagian ini
    required this.quantity, // data wajib yang diterima bagian ini
    this.checked = true, // data wajib yang diterima bagian ini
  });

  CartEntry copyWith({int? quantity, bool? checked}) => CartEntry( // jalankan perintah ini
        itemId: itemId, // isi nilai untuk itemId
        quantity: quantity ?? this.quantity, // data wajib yang diterima bagian ini
        checked: checked ?? this.checked, // data wajib yang diterima bagian ini
      );

  Map<String, dynamic> toJson() => { // jalankan perintah ini
        'itemId': itemId, // teks yang dikirim atau ditampilkan
        'quantity': quantity, // teks yang dikirim atau ditampilkan
        'checked': checked, // teks yang dikirim atau ditampilkan
      };

  factory CartEntry.fromJson(Map<String, dynamic> json) => CartEntry( // ubah data JSON dari server jadi objek Dart
        itemId: json['itemId'] as String, // ambil isi data dari respon server
        quantity: (json['quantity'] as num).toInt(), // ambil isi data dari respon server
        checked: json['checked'] as bool? ?? true, // ambil isi data dari respon server
      );
}

/// ERD Table: `detail_transaksi`
class OrderItemSnapshot { // cetakan data OrderItemSnapshot
  final int? idDetail; // siapkan variabel data
  final int? idAlat; // siapkan variabel data
  final int? idPaket; // siapkan variabel data
  final String itemId; // siapkan variabel data
  final String name; // siapkan variabel data
  final String imageSource; // siapkan variabel data
  final int pricePerDay; // siapkan variabel data
  final int quantity; // siapkan variabel data
  final int subtotal; // siapkan variabel data

  const OrderItemSnapshot({ // siapkan variabel data
    this.idDetail, // data wajib yang diterima bagian ini
    this.idAlat, // data wajib yang diterima bagian ini
    this.idPaket, // data wajib yang diterima bagian ini
    required this.itemId, // data wajib yang diterima bagian ini
    required this.name, // data wajib yang diterima bagian ini
    required this.imageSource, // data wajib yang diterima bagian ini
    required this.pricePerDay, // data wajib yang diterima bagian ini
    required this.quantity, // data wajib yang diterima bagian ini
    int? subtotal, // jalankan perintah ini
  }) : subtotal = subtotal ?? (pricePerDay * quantity); // jalankan perintah ini

  int get dailySubtotal => pricePerDay * quantity; // jalankan perintah ini

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) { // ubah data JSON dari server jadi objek Dart
    final idAlat = (json['id_alat'] as num?)?.toInt(); // siapkan variabel idAlat
    final idPaket = (json['id_paket'] as num?)?.toInt(); // siapkan variabel idPaket
    final qty = (json['jumlah'] as num?)?.toInt() ?? 1; // siapkan variabel qty
    final unit = (json['harga_satuan'] as num?)?.round() ?? 0; // siapkan variabel unit
    return OrderItemSnapshot( // kirim hasil baliknya
      idDetail: (json['id_detail'] as num?)?.toInt(), // ambil isi data dari respon server
      idAlat: idAlat, // isi nilai untuk idAlat
      idPaket: idPaket, // isi nilai untuk idPaket
      itemId: idAlat != null ? 'alat-$idAlat' : 'paket-${idPaket ?? 0}', // isi nilai untuk itemId
      name: (json['nama_item'] as String?) ?? 'Item Sewa', // ambil isi data dari respon server
      imageSource: (json['gambar_item'] as String?) ?? '', // ambil isi data dari respon server
      pricePerDay: unit, // isi nilai untuk pricePerDay
      quantity: qty, // isi nilai untuk quantity
      subtotal: (json['subtotal'] as num?)?.round() ?? (unit * qty), // ambil isi data dari respon server
    );
  }
}

/// ERD Table: `riwayat_kondisi`
class RiwayatKondisiEntry { // cetakan data RiwayatKondisiEntry
  final int idRiwayat; // siapkan variabel data
  final int idTransaksi; // siapkan variabel data
  final int? idAlat; // siapkan variabel data
  final String statusKondisi; // siapkan variabel data
  final String fotoKondisi; // siapkan variabel data
  final String catatan; // siapkan variabel data
  final String waktu; // siapkan variabel data

  const RiwayatKondisiEntry({ // siapkan variabel data
    required this.idRiwayat, // data wajib yang diterima bagian ini
    required this.idTransaksi, // data wajib yang diterima bagian ini
    this.idAlat, // data wajib yang diterima bagian ini
    required this.statusKondisi, // data wajib yang diterima bagian ini
    required this.fotoKondisi, // data wajib yang diterima bagian ini
    required this.catatan, // data wajib yang diterima bagian ini
    required this.waktu, // data wajib yang diterima bagian ini
  });

  factory RiwayatKondisiEntry.fromJson(Map<String, dynamic> json) => // ubah data JSON dari server jadi objek Dart
      RiwayatKondisiEntry( // jalankan perintah ini
        idRiwayat: (json['id_riwayat'] as num).toInt(), // ambil isi data dari respon server
        idTransaksi: (json['id_transaksi'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        idAlat: (json['id_alat'] as num?)?.toInt(), // ambil isi data dari respon server
        statusKondisi: (json['status_kondisi'] as String?) ?? 'Baik', // ambil isi data dari respon server
        fotoKondisi: (json['foto_kondisi'] as String?) ?? '', // ambil isi data dari respon server
        catatan: (json['catatan'] as String?) ?? '', // ambil isi data dari respon server
        waktu: (json['waktu'] as String?) ?? '', // ambil isi data dari respon server
      );
}

/// ERD Table: `transaksi_sewa`
class RentalTransaction { // cetakan data RentalTransaction
  final int idTransaksi; // siapkan variabel data
  final int idUser; // siapkan variabel data
  final String tenantName; // siapkan variabel data
  final String tenantEmail; // siapkan variabel data
  final String tenantPhone; // siapkan variabel data
  final String deliveryAddress; // siapkan variabel data
  final List<OrderItemSnapshot> items; // siapkan variabel data
  final List<RiwayatKondisiEntry> riwayatKondisi; // siapkan variabel data
  final DateTime startDate; // siapkan variabel data
  final int durationDays; // siapkan variabel data
  final int totalAmount; // siapkan variabel data
  final TxStatus status; // siapkan variabel data
  final String paymentMethod; // siapkan variabel data
  final String? buktiBayar; // siapkan variabel data
  final int dendaNominal; // siapkan variabel data
  final String? buktiDenda; // siapkan variabel data
  final String? waktuBayar; // siapkan variabel data
  final String? createdAt; // siapkan variabel data

  const RentalTransaction({ // siapkan variabel data
    required this.idTransaksi, // data wajib yang diterima bagian ini
    required this.idUser, // data wajib yang diterima bagian ini
    required this.tenantName, // data wajib yang diterima bagian ini
    this.tenantEmail = '', // data wajib yang diterima bagian ini
    required this.tenantPhone, // data wajib yang diterima bagian ini
    required this.deliveryAddress, // data wajib yang diterima bagian ini
    required this.items, // data wajib yang diterima bagian ini
    required this.riwayatKondisi, // data wajib yang diterima bagian ini
    required this.startDate, // data wajib yang diterima bagian ini
    required this.durationDays, // data wajib yang diterima bagian ini
    required this.totalAmount, // data wajib yang diterima bagian ini
    required this.status, // data wajib yang diterima bagian ini
    required this.paymentMethod, // data wajib yang diterima bagian ini
    this.buktiBayar, // data wajib yang diterima bagian ini
    this.dendaNominal = 0, // data wajib yang diterima bagian ini
    this.buktiDenda, // data wajib yang diterima bagian ini
    this.waktuBayar, // data wajib yang diterima bagian ini
    this.createdAt, // data wajib yang diterima bagian ini
  });

  String get code => 'TS-${idTransaksi.toString().padLeft(4, '0')}'; // jalankan perintah ini

  DateTime get endDate => startDate.add(Duration(days: durationDays)); // jalankan perintah ini

  /// Number of days overdue if status is still `disewa` past `endDate`.
  int get overdueDays { // jalankan perintah ini
    if (status != TxStatus.disewa) return 0; // Hanya hitung telat jika status masih disewa
    final now = DateTime.now(); // Ambil waktu sekarang
    final today = DateTime(now.year, now.month, now.day); // Tanggal hari ini tanpa jam
    final due = DateTime(endDate.year, endDate.month, endDate.day); // Tanggal batas pengembalian
    final diff = today.difference(due).inDays; // Hitung selisih hari lewat jatuh tempo
    return diff > 0 ? diff : 0; // Jika negatif/0 berarti belum terlambat
  }

  bool get isOverdue => overdueDays > 0; // Bernilai true jika sudah melewati tanggal kembali

  /// Daily rate across all items, used to estimate overdue penalty (100% daily rate/day).
  int get estimatedLateFee { // jalankan perintah ini
    if (overdueDays <= 0) return 0; // Tidak ada denda jika belum telat
    final dailyRate = // Hitung tarif sewa rata-rata per hari
        durationDays > 0 ? (totalAmount / durationDays).round() : totalAmount; // jalankan perintah ini
    return dailyRate * overdueDays; // Estimasi denda = tarif harian x jumlah hari telat
  }

  /// Effective penalty fee: finalized `dendaNominal` when stored in DB, or live estimate while overdue.
  int get effectiveLateFee => // jalankan perintah ini
      dendaNominal > 0 ? dendaNominal : estimatedLateFee; // jalankan perintah ini

  bool get hasLatePenalty => // jalankan perintah ini
      status == TxStatus.menungguDenda || // jalankan perintah ini
      status == TxStatus.verifikasiDenda || // jalankan perintah ini
      dendaNominal > 0 || // jalankan perintah ini
      isOverdue; // jalankan perintah ini

  String get summaryTitle { // jalankan perintah ini
    if (items.isEmpty) return 'Sewa Alat Pertanian'; // cek kalau isiannya masih kosong
    if (items.length == 1) return items.first.name; // cek kondisi sebelum lanjut
    return '${items.first.name} +${items.length - 1} lainnya'; // kirim hasil baliknya
  }

  RiwayatKondisiEntry? get kondisiAwalEntry => // jalankan perintah ini
      riwayatKondisi.isNotEmpty ? riwayatKondisi.first : null; // jalankan perintah ini

  RiwayatKondisiEntry? get kondisiAkhirEntry => // jalankan perintah ini
      riwayatKondisi.length >= 2 ? riwayatKondisi.last : null; // jalankan perintah ini

  factory RentalTransaction.fromJson(Map<String, dynamic> json) { // ubah data JSON dari server jadi objek Dart
    final details = (json['details'] as List<dynamic>? ?? []) // siapkan variabel details
        .map((e) => OrderItemSnapshot.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini
    final kondisiList = (json['riwayat_kondisi'] as List<dynamic>? ?? []) // siapkan variabel kondisiList
        .map((e) => RiwayatKondisiEntry.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
        .toList(); // jalankan perintah ini

    return RentalTransaction( // kirim hasil baliknya
      idTransaksi: (json['id_transaksi'] as num).toInt(), // ambil isi data dari respon server
      idUser: (json['id_user'] as num).toInt(), // ambil isi data dari respon server
      tenantName: (json['nama_penyewa'] as String?) ?? 'Penyewa', // ambil isi data dari respon server
      tenantEmail: (json['email_penyewa'] as String?) ?? '', // ambil isi data dari respon server
      tenantPhone: (json['no_hp_penyewa'] as String?) ?? '-', // ambil isi data dari respon server
      deliveryAddress: (json['alamat_pengiriman'] as String?) ?? '-', // ambil isi data dari respon server
      items: details, // isi nilai untuk items
      riwayatKondisi: kondisiList, // isi nilai untuk riwayatKondisi
      startDate: // isi nilai untuk startDate
          DateTime.tryParse((json['tanggal_sewa'] as String?) ?? '') ?? // ambil isi data dari respon server
              DateTime.now(), // jalankan perintah ini
      durationDays: ((json['durasi_hari'] as num?)?.toInt() ?? 1).clamp(1, 365), // ambil isi data dari respon server
      totalAmount: (json['total_harga'] as num).round(), // ambil isi data dari respon server
      status: TxStatusX.fromDb(json['status'] as String?), // ambil isi data dari respon server
      paymentMethod: (json['metode_bayar'] as String?)?.isNotEmpty == true // ambil isi data dari respon server
          ? (json['metode_bayar'] as String) // ambil isi data dari respon server
          : 'Belum dipilih', // isi nilai untuk 
      buktiBayar: json['bukti_bayar'] as String?, // ambil isi data dari respon server
      dendaNominal: (json['denda_nominal'] as num?)?.round() ?? 0, // ambil isi data dari respon server
      buktiDenda: json['bukti_denda'] as String?, // ambil isi data dari respon server
      waktuBayar: json['waktu_bayar'] as String?, // ambil isi data dari respon server
      createdAt: json['created_at'] as String?, // ambil isi data dari respon server
    );
  }
}

class TopRentedItem { // cetakan data TopRentedItem
  final String namaItem; // siapkan variabel data
  final int totalUnit; // siapkan variabel data
  final int totalOrder; // siapkan variabel data
  final int totalOmzet; // siapkan variabel data

  const TopRentedItem({ // siapkan variabel data
    required this.namaItem, // data wajib yang diterima bagian ini
    required this.totalUnit, // data wajib yang diterima bagian ini
    required this.totalOrder, // data wajib yang diterima bagian ini
    required this.totalOmzet, // data wajib yang diterima bagian ini
  });

  factory TopRentedItem.fromJson(Map<String, dynamic> json) => TopRentedItem( // ubah data JSON dari server jadi objek Dart
        namaItem: (json['nama_item'] as String?) ?? 'Item', // ambil isi data dari respon server
        totalUnit: (json['total_unit'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        totalOrder: (json['total_order'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        totalOmzet: (json['total_omzet'] as num?)?.round() ?? 0, // ambil isi data dari respon server
      );
}

class LaporanPendapatan { // cetakan data LaporanPendapatan
  final int totalPendapatan; // siapkan variabel data
  final int pendapatanBulanIni; // siapkan variabel data
  final int totalTransaksiLunas; // siapkan variabel data
  final int totalTerlambat; // siapkan variabel data
  final List<TopRentedItem> topItems; // siapkan variabel data

  const LaporanPendapatan({ // siapkan variabel data
    required this.totalPendapatan, // data wajib yang diterima bagian ini
    required this.pendapatanBulanIni, // data wajib yang diterima bagian ini
    required this.totalTransaksiLunas, // data wajib yang diterima bagian ini
    required this.totalTerlambat, // data wajib yang diterima bagian ini
    required this.topItems, // data wajib yang diterima bagian ini
  });

  factory LaporanPendapatan.fromJson(Map<String, dynamic> json) => // ubah data JSON dari server jadi objek Dart
      LaporanPendapatan( // jalankan perintah ini
        totalPendapatan: (json['total_pendapatan'] as num?)?.round() ?? 0, // ambil isi data dari respon server
        pendapatanBulanIni: // isi nilai untuk pendapatanBulanIni
            (json['pendapatan_bulan_ini'] as num?)?.round() ?? 0, // ambil isi data dari respon server
        totalTransaksiLunas: // isi nilai untuk totalTransaksiLunas
            (json['total_transaksi_lunas'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        totalTerlambat: (json['total_terlambat'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
        topItems: (json['top_items'] as List<dynamic>? ?? []) // ambil isi data dari respon server
            .map((e) => TopRentedItem.fromJson(e as Map<String, dynamic>)) // jalankan perintah ini
            .toList(), // jalankan perintah ini
      );
}

class ChatThreadSummary { // cetakan data ChatThreadSummary
  final int idUser; // siapkan variabel data
  final String nama; // siapkan variabel data
  final String email; // siapkan variabel data
  final String noHp; // siapkan variabel data
  final String pesanTerakhir; // siapkan variabel data
  final String? waktuTerakhir; // siapkan variabel data
  final int unrepliedCount; // siapkan variabel data

  const ChatThreadSummary({ // siapkan variabel data
    required this.idUser, // data wajib yang diterima bagian ini
    required this.nama, // data wajib yang diterima bagian ini
    required this.email, // data wajib yang diterima bagian ini
    required this.noHp, // data wajib yang diterima bagian ini
    required this.pesanTerakhir, // data wajib yang diterima bagian ini
    this.waktuTerakhir, // data wajib yang diterima bagian ini
    this.unrepliedCount = 0, // data wajib yang diterima bagian ini
  });

  factory ChatThreadSummary.fromJson(Map<String, dynamic> json) => // ubah data JSON dari server jadi objek Dart
      ChatThreadSummary( // jalankan perintah ini
        idUser: (json['id_user'] as num).toInt(), // ambil isi data dari respon server
        nama: (json['nama'] as String?) ?? 'Penyewa', // ambil isi data dari respon server
        email: (json['email'] as String?) ?? '', // ambil isi data dari respon server
        noHp: (json['no_hp'] as String?) ?? '', // ambil isi data dari respon server
        pesanTerakhir: (json['pesan_terakhir'] as String?) ?? '', // ambil isi data dari respon server
        waktuTerakhir: json['waktu_terakhir'] as String?, // ambil isi data dari respon server
        unrepliedCount: (json['unreplied_count'] as num?)?.toInt() ?? 0, // ambil isi data dari respon server
      );
}

/// ERD Table: `pesan_chat`
class ChatMessage { // cetakan data ChatMessage
  final int idChat; // siapkan variabel data
  final int idPengirim; // siapkan variabel data
  final int idPenerima; // siapkan variabel data
  final String senderName; // siapkan variabel data
  final bool isFromAdmin; // siapkan variabel data
  final String text; // siapkan variabel data
  final String timeLabel; // siapkan variabel data

  const ChatMessage({ // siapkan variabel data
    required this.idChat, // data wajib yang diterima bagian ini
    required this.idPengirim, // data wajib yang diterima bagian ini
    required this.idPenerima, // data wajib yang diterima bagian ini
    required this.senderName, // data wajib yang diterima bagian ini
    required this.isFromAdmin, // data wajib yang diterima bagian ini
    required this.text, // data wajib yang diterima bagian ini
    required this.timeLabel, // data wajib yang diterima bagian ini
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) { // ubah data JSON dari server jadi objek Dart
    final rawWaktu = (json['waktu'] as String?) ?? ''; // siapkan variabel rawWaktu
    String hhmm = rawWaktu; // jalankan perintah ini
    if (rawWaktu.length >= 16) { // cek kondisi sebelum lanjut
      hhmm = rawWaktu.substring(11, 16); // jalankan perintah ini
    }
    return ChatMessage( // kirim hasil baliknya
      idChat: (json['id_chat'] as num).toInt(), // ambil isi data dari respon server
      idPengirim: (json['id_pengirim'] as num).toInt(), // ambil isi data dari respon server
      idPenerima: (json['id_penerima'] as num).toInt(), // ambil isi data dari respon server
      senderName: (json['nama_pengirim'] as String?) ?? 'Pengguna', // ambil isi data dari respon server
      isFromAdmin: json['role_pengirim'] == 'admin', // ambil isi data dari respon server
      text: (json['pesan'] as String?) ?? '', // ambil isi data dari respon server
      timeLabel: hhmm, // isi nilai untuk timeLabel
    );
  }
}
