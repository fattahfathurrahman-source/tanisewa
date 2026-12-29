import 'package:flutter/material.dart'; // ambil modul material.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart

/// Halaman Profil Saya & Pengaturan (`/profil`) untuk Penyewa maupun Admin.
class ProfilScreen extends StatefulWidget { // halaman ProfilScreen
  const ProfilScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<ProfilScreen> createState() => _ProfilScreenState(); // jalankan perintah ini
}

class _ProfilScreenState extends State<ProfilScreen> { // pengatur tampilan untuk ProfilScreen
  final TextEditingController _namaCtrl = TextEditingController(); // siapkan variabel _namaCtrl
  final TextEditingController _hpCtrl = TextEditingController(); // siapkan variabel _hpCtrl
  final TextEditingController _alamatCtrl = TextEditingController(); // siapkan variabel _alamatCtrl

  final TextEditingController _oldPassCtrl = TextEditingController(); // siapkan variabel _oldPassCtrl
  final TextEditingController _newPassCtrl = TextEditingController(); // siapkan variabel _newPassCtrl

  bool _initialized = false; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    if (!_initialized) { // cek kondisi sebelum lanjut
      final user = TaniSewaScope.of(context).currentUser; // ambil data aplikasi yang aktif sekarang
      if (user != null) { // cek kalau datanya sudah ada
        _namaCtrl.text = user.name; // jalankan perintah ini
        _hpCtrl.text = user.phone; // jalankan perintah ini
        _alamatCtrl.text = user.address; // jalankan perintah ini
      }
      _initialized = true; // jalankan perintah ini
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _namaCtrl.dispose(); // hapus controller supaya memori gak penuh
    _hpCtrl.dispose(); // hapus controller supaya memori gak penuh
    _alamatCtrl.dispose(); // hapus controller supaya memori gak penuh
    _oldPassCtrl.dispose(); // hapus controller supaya memori gak penuh
    _newPassCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  /// Menyimpan perubahan nama, nomor HP, dan alamat profil ke database.
  Future<void> _simpanProfil(TaniSewaState state) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      await state.updateProfile( // Kirim data profil terbaru ke server
        name: _namaCtrl.text.trim(), // isi nilai untuk name
        phone: _hpCtrl.text.trim(), // isi nilai untuk phone
        address: _alamatCtrl.text.trim(), // isi nilai untuk address
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Profil berhasil disimpan ke database.')), // siapkan variabel data
      );
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
      );
    }
  }

  /// Memvalidasi password lama dan memperbarui password baru user.
  Future<void> _ubahPassword(TaniSewaState state) async { // proses yang menunggu hasil dari server atau perangkat
    if (_oldPassCtrl.text.isEmpty || _newPassCtrl.text.length < 6) { // Cek password lama tidak kosong & baru min. 6 karakter
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar( // siapkan variabel data
          content: Text( // tulisan yang tampil di layar
            'Password lama wajib diisi dan password baru minimal 6 karakter.', // teks yang dikirim atau ditampilkan
          ),
        ),
      );
      return; // jalankan perintah ini
    }
    try { // coba jalankan proses berikut
      await state.changePassword( // Kirim permintaan ganti password ke API
        currentPassword: _oldPassCtrl.text, // isi nilai untuk currentPassword
        newPassword: _newPassCtrl.text, // isi nilai untuk newPassword
      );
      _oldPassCtrl.clear(); // Kosongkan kembali kolom password lama
      _newPassCtrl.clear(); // Kosongkan kembali kolom password baru
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Password akun berhasil diperbarui.')), // siapkan variabel data
      );
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
      );
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final user = state.currentUser; // siapkan variabel user
    if (user == null) { // cek kalau datanya belum ada
      return const Scaffold(body: Center(child: Text('Belum masuk'))); // tampilkan kerangka dasar halaman
    }

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Profil & Pengaturan', // judul utama
        subtitle: '${user.email} · ${user.role == UserRole.admin ? "Admin" : "Penyewa"}', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
          // Edit Data Profil
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Text('Data Akun', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Nama Lengkap', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: 4), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _namaCtrl, // sambungkan kotak ketik ke penampung teks
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Nomor HP / WhatsApp', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: 4), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _hpCtrl, // sambungkan kotak ketik ke penampung teks
                  keyboardType: TextInputType.phone, // isi nilai untuk keyboardType
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Alamat Lahan / Domisili', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: 4), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _alamatCtrl, // sambungkan kotak ketik ke penampung teks
                  maxLines: 2, // isi nilai untuk maxLines
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                TaniSewaPrimaryButton( // tombol utama warna coklat bata
                  icon: Icons.save_outlined, // ikon pendukung
                  label: 'Simpan Perubahan Profil', // tulisan pada tombol/label
                  loading: state.isBusy, // isi nilai untuk loading
                  onTap: () => _simpanProfil(state), // aksi saat tombol ditekan atau diubah
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Ganti Password
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Text('Keamanan & Password', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _oldPassCtrl, // sambungkan kotak ketik ke penampung teks
                  obscureText: true, // isi nilai untuk obscureText
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                  decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: 'Password saat ini', // isi nilai untuk hintText
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _newPassCtrl, // sambungkan kotak ketik ke penampung teks
                  obscureText: true, // isi nilai untuk obscureText
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                  decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: 'Password baru (min. 6 karakter)', // isi nilai untuk hintText
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                  icon: Icons.lock_reset_rounded, // ikon pendukung
                  label: 'Ubah Password', // tulisan pada tombol/label
                  onTap: state.isBusy ? null : () => _ubahPassword(state), // aksi saat tombol ditekan atau diubah
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Keluar
          TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
            icon: Icons.logout_rounded, // ikon pendukung
            label: 'Keluar dari Akun', // tulisan pada tombol/label
            textColor: TaniSewaColors.error, // isi nilai untuk textColor
            onTap: () async { // aksi saat tombol ditekan atau diubah
              await state.logout(); // tunggu sampai prosesnya selesai
              if (!context.mounted) return; // cek kondisi sebelum lanjut
              Navigator.pushNamedAndRemoveUntil( // buka halaman berikutnya
                context, // jalankan perintah ini
                TaniSewaRoutes.login, // jalankan perintah ini
                (_) => false, // jalankan perintah ini
              );
            },
          ),
        ],
      ),
    );
  }
}
