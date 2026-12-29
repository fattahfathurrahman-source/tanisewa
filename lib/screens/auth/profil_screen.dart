import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // Import pustaka/modul ../../services/tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart

/// Halaman Profil Saya & Pengaturan (`/profil`) untuk Penyewa maupun Admin.
class ProfilScreen extends StatefulWidget { // Definisi class ProfilScreen
  const ProfilScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<ProfilScreen> createState() => _ProfilScreenState(); // Eksekusi pernyataan/properti program
}

class _ProfilScreenState extends State<ProfilScreen> { // Definisi class _ProfilScreenState
  final TextEditingController _namaCtrl = TextEditingController(); // Inisialisasi nilai _namaCtrl
  final TextEditingController _hpCtrl = TextEditingController(); // Inisialisasi nilai _hpCtrl
  final TextEditingController _alamatCtrl = TextEditingController(); // Inisialisasi nilai _alamatCtrl

  final TextEditingController _oldPassCtrl = TextEditingController(); // Inisialisasi nilai _oldPassCtrl
  final TextEditingController _newPassCtrl = TextEditingController(); // Inisialisasi nilai _newPassCtrl

  bool _initialized = false; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    if (!_initialized) { // Pengecekan kondisi percabangan
      final user = TaniSewaScope.of(context).currentUser; // Ambil akses state global TaniSewaState
      if (user != null) { // Pengecekan kondisi percabangan
        _namaCtrl.text = user.name; // Eksekusi pernyataan/properti program
        _hpCtrl.text = user.phone; // Eksekusi pernyataan/properti program
        _alamatCtrl.text = user.address; // Eksekusi pernyataan/properti program
      }
      _initialized = true; // Eksekusi pernyataan/properti program
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _namaCtrl.dispose(); // Bebaskan memori controller/timer
    _hpCtrl.dispose(); // Bebaskan memori controller/timer
    _alamatCtrl.dispose(); // Bebaskan memori controller/timer
    _oldPassCtrl.dispose(); // Bebaskan memori controller/timer
    _newPassCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  /// Menyimpan perubahan nama, nomor HP, dan alamat profil ke database.
  Future<void> _simpanProfil(TaniSewaState state) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.updateProfile( // Kirim data profil terbaru ke server
        name: _namaCtrl.text.trim(), // Eksekusi pernyataan/properti program
        phone: _hpCtrl.text.trim(), // Eksekusi pernyataan/properti program
        address: _alamatCtrl.text.trim(), // Eksekusi pernyataan/properti program
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Profil berhasil disimpan ke database.')), // Inisialisasi nilai variabel
      );
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
      );
    }
  }

  /// Memvalidasi password lama dan memperbarui password baru user.
  Future<void> _ubahPassword(TaniSewaState state) async { // Fungsi asynchronous yang mengembalikan Future
    if (_oldPassCtrl.text.isEmpty || _newPassCtrl.text.length < 6) { // Cek password lama tidak kosong & baru min. 6 karakter
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar( // Inisialisasi nilai variabel
          content: Text( // Tampilkan widget teks di layar
            'Password lama wajib diisi dan password baru minimal 6 karakter.', // Eksekusi pernyataan/properti program
          ),
        ),
      );
      return; // Eksekusi pernyataan/properti program
    }
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.changePassword( // Kirim permintaan ganti password ke API
        currentPassword: _oldPassCtrl.text, // Eksekusi pernyataan/properti program
        newPassword: _newPassCtrl.text, // Eksekusi pernyataan/properti program
      );
      _oldPassCtrl.clear(); // Kosongkan kembali kolom password lama
      _newPassCtrl.clear(); // Kosongkan kembali kolom password baru
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Password akun berhasil diperbarui.')), // Inisialisasi nilai variabel
      );
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
      );
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final user = state.currentUser; // Inisialisasi nilai user
    if (user == null) { // Pengecekan kondisi percabangan
      return const Scaffold(body: Center(child: Text('Belum masuk'))); // Kembalikan struktur halaman Scaffold
    }

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Profil & Pengaturan', // Judul utama yang ditampilkan
        subtitle: '${user.email} · ${user.role == UserRole.admin ? "Admin" : "Penyewa"}', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
          // Edit Data Profil
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Text('Data Akun', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Nama Lengkap', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _namaCtrl, // Hubungkan input dengan controller teks
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Nomor HP / WhatsApp', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _hpCtrl, // Hubungkan input dengan controller teks
                  keyboardType: TextInputType.phone, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Alamat Lahan / Domisili', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _alamatCtrl, // Hubungkan input dengan controller teks
                  maxLines: 2, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                  icon: Icons.save_outlined, // Ikon pendukung pada komponen
                  label: 'Simpan Perubahan Profil', // Teks label yang ditampilkan pada komponen
                  loading: state.isBusy, // Eksekusi pernyataan/properti program
                  onTap: () => _simpanProfil(state), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Ganti Password
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Text('Keamanan & Password', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _oldPassCtrl, // Hubungkan input dengan controller teks
                  obscureText: true, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: 'Password saat ini', // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _newPassCtrl, // Hubungkan input dengan controller teks
                  obscureText: true, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: 'Password baru (min. 6 karakter)', // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                  icon: Icons.lock_reset_rounded, // Ikon pendukung pada komponen
                  label: 'Ubah Password', // Teks label yang ditampilkan pada komponen
                  onTap: state.isBusy ? null : () => _ubahPassword(state), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Keluar
          TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
            icon: Icons.logout_rounded, // Ikon pendukung pada komponen
            label: 'Keluar dari Akun', // Teks label yang ditampilkan pada komponen
            textColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
            onTap: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
              await state.logout(); // Tunggu proses asynchronous hingga selesai
              if (!context.mounted) return; // Pengecekan kondisi percabangan
              Navigator.pushNamedAndRemoveUntil( // Navigasi berpindah ke halaman tujuan
                context, // Eksekusi pernyataan/properti program
                TaniSewaRoutes.login, // Eksekusi pernyataan/properti program
                (_) => false, // Eksekusi pernyataan/properti program
              );
            },
          ),
        ],
      ),
    );
  }
}
