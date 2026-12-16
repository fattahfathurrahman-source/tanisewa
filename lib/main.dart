import 'package:flutter/material.dart';

import 'models/tanisewa_models.dart';
import 'routes/tanisewa_routes.dart';
import 'screens/admin/admin_screens.dart';
import 'screens/admin/laporan_screen.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/auth/profil_screen.dart';
import 'screens/penyewa/katalog_screen.dart';
import 'screens/penyewa/keranjang_checkout_screens.dart';
import 'screens/penyewa/riwayat_chat_screens.dart';
import 'state/tanisewa_state.dart';
import 'theme/tanisewa_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = TaniSewaState();
  await state.initialize();
  runApp(TaniSewaApp(state: state));
}

class TaniSewaApp extends StatelessWidget {
  final TaniSewaState state;

  const TaniSewaApp({super.key, required this.state});

  String get _initialRoute {
    final user = state.currentUser;
    if (user == null) return TaniSewaRoutes.login;
    return user.role == UserRole.admin
        ? TaniSewaRoutes.admin
        : TaniSewaRoutes.katalog;
  }

  @override
  Widget build(BuildContext context) {
    return TaniSewaScope(
      state: state,
      child: MaterialApp(
        title: 'TaniSewa — Penyewaan Alat Pertanian',
        debugShowCheckedModeBanner: false,
        theme: TaniSewaTheme.light(),
        initialRoute: _initialRoute,
            routes: {
              // Auth & Profile
              TaniSewaRoutes.login: (_) => const LoginScreen(),
              TaniSewaRoutes.register: (_) => const RegisterScreen(),
              TaniSewaRoutes.profil: (_) => const ProfilScreen(),

              // Penyewa
              TaniSewaRoutes.katalog: (_) => const KatalogScreen(),
              TaniSewaRoutes.detail: (_) => const DetailAlatScreen(),
              TaniSewaRoutes.keranjang: (_) => const KeranjangScreen(),
              TaniSewaRoutes.ajukanSewa: (_) => const AjukanSewaScreen(),
              TaniSewaRoutes.pembayaran: (_) => const PembayaranScreen(),
              TaniSewaRoutes.pembayaranSukses: (_) =>
                  const PembayaranBerhasilScreen(),
              TaniSewaRoutes.riwayat: (_) => const RiwayatScreen(),
              TaniSewaRoutes.riwayatDetail: (_) => const DetailPesananScreen(),
              TaniSewaRoutes.chat: (_) => const ChatAdminScreen(),

              // Admin
              TaniSewaRoutes.admin: (_) => const RingkasanAdminScreen(),
              TaniSewaRoutes.adminMaster: (_) => const MasterDataScreen(),
              TaniSewaRoutes.adminMasterForm: (_) =>
                  const FormMasterDataScreen(),
              TaniSewaRoutes.adminVerifikasi: (_) =>
                  const VerifikasiFotoScreen(),
              TaniSewaRoutes.adminTransaksiDetail: (_) =>
                  const AdminDetailTransaksiScreen(),
              TaniSewaRoutes.adminKamera: (_) => const KameraUbahStatusScreen(),
              TaniSewaRoutes.adminLaporan: (_) => const LaporanAdminScreen(),
            },
      ),
    );
  }
}
