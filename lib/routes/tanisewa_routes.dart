class TaniSewaRoutes {
  TaniSewaRoutes._();

  // Auth & Profile
  static const String login = '/login';
  static const String register = '/register';
  static const String profil = '/profil';

  // Penyewa
  static const String katalog = '/katalog';
  static const String detail = '/detail';
  static const String keranjang = '/keranjang';
  static const String ajukanSewa = '/ajukan-sewa';
  static const String pembayaran = '/pembayaran';
  static const String pembayaranSukses = '/pembayaran-sukses';
  static const String riwayat = '/riwayat';
  static const String riwayatDetail = '/riwayat/detail';
  static const String chat = '/chat';

  // Admin
  static const String admin = '/admin';
  static const String adminMaster = '/admin/master';
  static const String adminMasterForm = '/admin/master/form';
  static const String adminVerifikasi = '/admin/verifikasi';
  static const String adminTransaksiDetail = '/admin/transaksi/detail';
  static const String adminKamera = '/admin/kamera';
  static const String adminLaporan = '/admin/laporan';
}
