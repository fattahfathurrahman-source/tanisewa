import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Halaman Profil Saya & Pengaturan (`/profil`) untuk Penyewa maupun Admin.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _hpCtrl = TextEditingController();
  final TextEditingController _alamatCtrl = TextEditingController();

  final TextEditingController _oldPassCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = TaniSewaScope.of(context).currentUser;
      if (user != null) {
        _namaCtrl.text = user.name;
        _hpCtrl.text = user.phone;
        _alamatCtrl.text = user.address;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _alamatCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  /// Menyimpan perubahan nama, nomor HP, dan alamat profil ke database.
  Future<void> _simpanProfil(TaniSewaState state) async {
    try {
      await state.updateProfile( // Kirim data profil terbaru ke server
        name: _namaCtrl.text.trim(),
        phone: _hpCtrl.text.trim(),
        address: _alamatCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan ke database.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  /// Memvalidasi password lama dan memperbarui password baru user.
  Future<void> _ubahPassword(TaniSewaState state) async {
    if (_oldPassCtrl.text.isEmpty || _newPassCtrl.text.length < 6) { // Cek password lama tidak kosong & baru min. 6 karakter
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password lama wajib diisi dan password baru minimal 6 karakter.',
          ),
        ),
      );
      return;
    }
    try {
      await state.changePassword( // Kirim permintaan ganti password ke API
        currentPassword: _oldPassCtrl.text,
        newPassword: _newPassCtrl.text,
      );
      _oldPassCtrl.clear(); // Kosongkan kembali kolom password lama
      _newPassCtrl.clear(); // Kosongkan kembali kolom password baru
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password akun berhasil diperbarui.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final user = state.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Belum masuk')));
    }

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Profil & Pengaturan',
        subtitle: '${user.email} · ${user.role == UserRole.admin ? "Admin" : "Penyewa"}',
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
        ),
        children: [
          // Edit Data Profil
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data Akun', style: TaniSewaTextStyles.titleMd),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Nama Lengkap',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _namaCtrl,
                  style: TaniSewaTextStyles.bodyMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Nomor HP / WhatsApp',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _hpCtrl,
                  keyboardType: TextInputType.phone,
                  style: TaniSewaTextStyles.bodyMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Alamat Lahan / Domisili',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _alamatCtrl,
                  maxLines: 2,
                  style: TaniSewaTextStyles.bodyMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                TaniSewaPrimaryButton(
                  icon: Icons.save_outlined,
                  label: 'Simpan Perubahan Profil',
                  loading: state.isBusy,
                  onTap: () => _simpanProfil(state),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Ganti Password
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Keamanan & Password', style: TaniSewaTextStyles.titleMd),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                TextField(
                  controller: _oldPassCtrl,
                  obscureText: true,
                  style: TaniSewaTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText: 'Password saat ini',
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                TextField(
                  controller: _newPassCtrl,
                  obscureText: true,
                  style: TaniSewaTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText: 'Password baru (min. 6 karakter)',
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd),
                TaniSewaSecondaryButton(
                  icon: Icons.lock_reset_rounded,
                  label: 'Ubah Password',
                  onTap: state.isBusy ? null : () => _ubahPassword(state),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Keluar
          TaniSewaSecondaryButton(
            icon: Icons.logout_rounded,
            label: 'Keluar dari Akun',
            textColor: TaniSewaColors.error,
            onTap: () async {
              await state.logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                TaniSewaRoutes.login,
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
