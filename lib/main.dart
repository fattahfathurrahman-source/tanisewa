import 'package:flutter/material.dart'; // ambil modul material.dart

import 'models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import 'routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import 'screens/admin/admin_screens.dart'; // ambil modul admin_screens.dart
import 'screens/admin/laporan_screen.dart'; // ambil modul laporan_screen.dart
import 'screens/auth/auth_screens.dart'; // ambil modul auth_screens.dart
import 'screens/auth/profil_screen.dart'; // ambil modul profil_screen.dart
import 'screens/penyewa/katalog_screen.dart'; // ambil modul katalog_screen.dart
import 'screens/penyewa/keranjang_checkout_screens.dart'; // ambil modul keranjang_checkout_screens.dart
import 'screens/penyewa/riwayat_chat_screens.dart'; // ambil modul riwayat_chat_screens.dart
import 'state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import 'theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart

Future<void> main() async { // proses yang menunggu hasil dari server atau perangkat
  WidgetsFlutterBinding.ensureInitialized(); // Siapkan binding Flutter sebelum akses penyimpanan lokal
  final state = TaniSewaState(); // Buat instance state global aplikasi
  await state.initialize(); // Muat sesi login & URL server yang tersimpan
  runApp(TaniSewaApp(state: state)); // Jalankan widget root TaniSewaApp
}

class TaniSewaApp extends StatelessWidget { // cetakan data TaniSewaApp
  final TaniSewaState state; // siapkan variabel data

  const TaniSewaApp({super.key, required this.state}); // siapkan variabel data

  String get _initialRoute { // jalankan perintah ini
    final user = state.currentUser; // Cek apakah sudah ada user yang login
    if (user == null) return TaniSewaRoutes.login; // Jika belum login, buka halaman Login
    return user.role == UserRole.admin // Arahkan halaman awal sesuai role (Admin atau Penyewa)
        ? TaniSewaRoutes.admin // jalankan perintah ini
        : TaniSewaRoutes.katalog; // jalankan perintah ini
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return TaniSewaScope( // Sebarkan TaniSewaState ke seluruh halaman di bawahnya
      state: state, // isi nilai untuk state
      child: MaterialApp( // komponen tunggal di dalamnya
        title: 'TaniSewa — Penyewaan Alat Pertanian', // Judul aplikasi
        debugShowCheckedModeBanner: false, // Hilangkan pita DEBUG di pojok kanan atas
        theme: TaniSewaTheme.light(), // Pakai tema terang TaniSewa
        initialRoute: _initialRoute, // Tentukan rute halaman pertama saat aplikasi dibuka
            routes: { // isi nilai untuk routes
              // Auth & Profile
              TaniSewaRoutes.login: (_) => const LoginScreen(), // isi nilai untuk TaniSewaRoutes.login
              TaniSewaRoutes.register: (_) => const RegisterScreen(), // isi nilai untuk TaniSewaRoutes.register
              TaniSewaRoutes.profil: (_) => const ProfilScreen(), // isi nilai untuk TaniSewaRoutes.profil

              // Penyewa
              TaniSewaRoutes.katalog: (_) => const KatalogScreen(), // isi nilai untuk TaniSewaRoutes.katalog
              TaniSewaRoutes.detail: (_) => const DetailAlatScreen(), // isi nilai untuk TaniSewaRoutes.detail
              TaniSewaRoutes.keranjang: (_) => const KeranjangScreen(), // isi nilai untuk TaniSewaRoutes.keranjang
              TaniSewaRoutes.ajukanSewa: (_) => const AjukanSewaScreen(), // isi nilai untuk TaniSewaRoutes.ajukanSewa
              TaniSewaRoutes.pembayaran: (_) => const PembayaranScreen(), // isi nilai untuk TaniSewaRoutes.pembayaran
              TaniSewaRoutes.pembayaranSukses: (_) => // isi nilai untuk TaniSewaRoutes.pembayaranSukses
                  const PembayaranBerhasilScreen(), // siapkan variabel data
              TaniSewaRoutes.riwayat: (_) => const RiwayatScreen(), // isi nilai untuk TaniSewaRoutes.riwayat
              TaniSewaRoutes.riwayatDetail: (_) => const DetailPesananScreen(), // isi nilai untuk TaniSewaRoutes.riwayatDetail
              TaniSewaRoutes.chat: (_) => const ChatAdminScreen(), // isi nilai untuk TaniSewaRoutes.chat

              // Admin
              TaniSewaRoutes.admin: (_) => const RingkasanAdminScreen(), // isi nilai untuk TaniSewaRoutes.admin
              TaniSewaRoutes.adminMaster: (_) => const MasterDataScreen(), // isi nilai untuk TaniSewaRoutes.adminMaster
              TaniSewaRoutes.adminMasterForm: (_) => // isi nilai untuk TaniSewaRoutes.adminMasterForm
                  const FormMasterDataScreen(), // siapkan variabel data
              TaniSewaRoutes.adminVerifikasi: (_) => // isi nilai untuk TaniSewaRoutes.adminVerifikasi
                  const VerifikasiFotoScreen(), // siapkan variabel data
              TaniSewaRoutes.adminTransaksiDetail: (_) => // isi nilai untuk TaniSewaRoutes.adminTransaksiDetail
                  const AdminDetailTransaksiScreen(), // siapkan variabel data
              TaniSewaRoutes.adminKamera: (_) => const KameraUbahStatusScreen(), // isi nilai untuk TaniSewaRoutes.adminKamera
              TaniSewaRoutes.adminLaporan: (_) => const LaporanAdminScreen(), // isi nilai untuk TaniSewaRoutes.adminLaporan
            },
      ),
    );
  }
}
