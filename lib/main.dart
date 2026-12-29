import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import 'models/tanisewa_models.dart'; // Import pustaka/modul models/tanisewa_models.dart
import 'routes/tanisewa_routes.dart'; // Import pustaka/modul routes/tanisewa_routes.dart
import 'screens/admin/admin_screens.dart'; // Import pustaka/modul screens/admin/admin_screens.dart
import 'screens/admin/laporan_screen.dart'; // Import pustaka/modul screens/admin/laporan_screen.dart
import 'screens/auth/auth_screens.dart'; // Import pustaka/modul screens/auth/auth_screens.dart
import 'screens/auth/profil_screen.dart'; // Import pustaka/modul screens/auth/profil_screen.dart
import 'screens/penyewa/katalog_screen.dart'; // Import pustaka/modul screens/penyewa/katalog_screen.dart
import 'screens/penyewa/keranjang_checkout_screens.dart'; // Import pustaka/modul screens/penyewa/keranjang_checkout_screens.dart
import 'screens/penyewa/riwayat_chat_screens.dart'; // Import pustaka/modul screens/penyewa/riwayat_chat_screens.dart
import 'state/tanisewa_state.dart'; // Import pustaka/modul state/tanisewa_state.dart
import 'theme/tanisewa_theme.dart'; // Import pustaka/modul theme/tanisewa_theme.dart

Future<void> main() async { // Fungsi asynchronous yang mengembalikan Future
  WidgetsFlutterBinding.ensureInitialized(); // Siapkan binding Flutter sebelum akses penyimpanan lokal
  final state = TaniSewaState(); // Buat instance state global aplikasi
  await state.initialize(); // Muat sesi login & URL server yang tersimpan
  runApp(TaniSewaApp(state: state)); // Jalankan widget root TaniSewaApp
}

class TaniSewaApp extends StatelessWidget { // Definisi class TaniSewaApp
  final TaniSewaState state; // Inisialisasi nilai variabel

  const TaniSewaApp({super.key, required this.state}); // Inisialisasi nilai variabel

  String get _initialRoute { // Eksekusi pernyataan/properti program
    final user = state.currentUser; // Cek apakah sudah ada user yang login
    if (user == null) return TaniSewaRoutes.login; // Jika belum login, buka halaman Login
    return user.role == UserRole.admin // Arahkan halaman awal sesuai role (Admin atau Penyewa)
        ? TaniSewaRoutes.admin // Eksekusi pernyataan/properti program
        : TaniSewaRoutes.katalog; // Eksekusi pernyataan/properti program
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return TaniSewaScope( // Sebarkan TaniSewaState ke seluruh halaman di bawahnya
      state: state, // Eksekusi pernyataan/properti program
      child: MaterialApp( // Widget anak di dalam pembungkus ini
        title: 'TaniSewa — Penyewaan Alat Pertanian', // Judul aplikasi
        debugShowCheckedModeBanner: false, // Hilangkan pita DEBUG di pojok kanan atas
        theme: TaniSewaTheme.light(), // Pakai tema terang TaniSewa
        initialRoute: _initialRoute, // Tentukan rute halaman pertama saat aplikasi dibuka
            routes: { // Eksekusi pernyataan/properti program
              // Auth & Profile
              TaniSewaRoutes.login: (_) => const LoginScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.register: (_) => const RegisterScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.profil: (_) => const ProfilScreen(), // Eksekusi pernyataan/properti program

              // Penyewa
              TaniSewaRoutes.katalog: (_) => const KatalogScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.detail: (_) => const DetailAlatScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.keranjang: (_) => const KeranjangScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.ajukanSewa: (_) => const AjukanSewaScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.pembayaran: (_) => const PembayaranScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.pembayaranSukses: (_) => // Eksekusi pernyataan/properti program
                  const PembayaranBerhasilScreen(), // Inisialisasi nilai variabel
              TaniSewaRoutes.riwayat: (_) => const RiwayatScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.riwayatDetail: (_) => const DetailPesananScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.chat: (_) => const ChatAdminScreen(), // Eksekusi pernyataan/properti program

              // Admin
              TaniSewaRoutes.admin: (_) => const RingkasanAdminScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.adminMaster: (_) => const MasterDataScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.adminMasterForm: (_) => // Eksekusi pernyataan/properti program
                  const FormMasterDataScreen(), // Inisialisasi nilai variabel
              TaniSewaRoutes.adminVerifikasi: (_) => // Eksekusi pernyataan/properti program
                  const VerifikasiFotoScreen(), // Inisialisasi nilai variabel
              TaniSewaRoutes.adminTransaksiDetail: (_) => // Eksekusi pernyataan/properti program
                  const AdminDetailTransaksiScreen(), // Inisialisasi nilai variabel
              TaniSewaRoutes.adminKamera: (_) => const KameraUbahStatusScreen(), // Eksekusi pernyataan/properti program
              TaniSewaRoutes.adminLaporan: (_) => const LaporanAdminScreen(), // Eksekusi pernyataan/properti program
            },
      ),
    );
  }
}
