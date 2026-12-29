import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // Import pustaka/modul ../../services/tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart

/// Real Authentication Login Screen (`/login`) connected to XAMPP MySQL `users`.

part 'login_screen.dart'; // Sertakan sub-file login_screen.dart
part 'register_screen.dart'; // Sertakan sub-file register_screen.dart

class _AuthSegmentedSwitcher extends StatelessWidget { // Definisi class _AuthSegmentedSwitcher
  final bool isLoginActive; // Inisialisasi nilai variabel
  final VoidCallback onTapLogin; // Inisialisasi nilai variabel
  final VoidCallback onTapRegister; // Inisialisasi nilai variabel

  const _AuthSegmentedSwitcher({ // Inisialisasi nilai variabel
    required this.isLoginActive, // Parameter properti yang diterima oleh class ini
    required this.onTapLogin, // Parameter properti yang diterima oleh class ini
    required this.onTapRegister, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainer, // Pengaturan warna elemen
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _SegmentButton( // Widget anak di dalam pembungkus ini
              label: 'Masuk', // Teks label yang ditampilkan pada komponen
              active: isLoginActive, // Eksekusi pernyataan/properti program
              onTap: onTapLogin, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _SegmentButton( // Widget anak di dalam pembungkus ini
              label: 'Register', // Teks label yang ditampilkan pada komponen
              active: !isLoginActive, // Eksekusi pernyataan/properti program
              onTap: onTapRegister, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget { // Definisi class _SegmentButton
  final String label; // Inisialisasi nilai variabel
  final bool active; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _SegmentButton({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.active, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: active // Pengaturan warna elemen
          ? TaniSewaColors.surfaceContainerLowest // Eksekusi pernyataan/properti program
          : Colors.transparent, // Eksekusi pernyataan/properti program
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
          ),
          child: Text( // Tampilkan widget teks di layar
            label, // Eksekusi pernyataan/properti program
            textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              color: active // Pengaturan warna elemen
                  ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
                  : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget { // Definisi class _LabeledField
  final String label; // Inisialisasi nilai variabel
  final TextStyle labelStyle; // Inisialisasi nilai variabel
  final Widget child; // Inisialisasi nilai variabel

  const _LabeledField({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.labelStyle, // Parameter properti yang diterima oleh class ini
    required this.child, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Column( // Kembalikan hasil widget/nilai dari fungsi ini
      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
      children: [ // Daftar widget anak di dalam tata letak ini
        Text(label, style: labelStyle), // Tampilkan widget teks di layar
        const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
        child, // Eksekusi pernyataan/properti program
      ],
    );
  }
}
