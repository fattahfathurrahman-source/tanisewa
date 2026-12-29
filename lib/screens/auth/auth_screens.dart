import 'package:flutter/material.dart'; // ambil modul material.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart

/// Real Authentication Login Screen (`/login`) connected to XAMPP MySQL `users`.

part 'login_screen.dart'; // masukkan bagian file login_screen.dart
part 'register_screen.dart'; // masukkan bagian file register_screen.dart

class _AuthSegmentedSwitcher extends StatelessWidget { // cetakan data _AuthSegmentedSwitcher
  final bool isLoginActive; // siapkan variabel data
  final VoidCallback onTapLogin; // siapkan variabel data
  final VoidCallback onTapRegister; // siapkan variabel data

  const _AuthSegmentedSwitcher({ // siapkan variabel data
    required this.isLoginActive, // data wajib yang diterima bagian ini
    required this.onTapLogin, // data wajib yang diterima bagian ini
    required this.onTapRegister, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainer, // atur warna
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          Expanded( // isi sisa ruang yang masih kosong
            child: _SegmentButton( // komponen tunggal di dalamnya
              label: 'Masuk', // tulisan pada tombol/label
              active: isLoginActive, // isi nilai untuk active
              onTap: onTapLogin, // aksi saat tombol ditekan atau diubah
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: _SegmentButton( // komponen tunggal di dalamnya
              label: 'Register', // tulisan pada tombol/label
              active: !isLoginActive, // isi nilai untuk active
              onTap: onTapRegister, // aksi saat tombol ditekan atau diubah
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget { // cetakan data _SegmentButton
  final String label; // siapkan variabel data
  final bool active; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _SegmentButton({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.active, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: active // atur warna
          ? TaniSewaColors.surfaceContainerLowest // jalankan perintah ini
          : Colors.transparent, // isi nilai untuk 
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
          ),
          child: Text( // tulisan yang tampil di layar
            label, // jalankan perintah ini
            textAlign: TextAlign.center, // isi nilai untuk textAlign
            style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
              color: active // atur warna
                  ? TaniSewaColors.primary // jalankan perintah ini
                  : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget { // cetakan data _LabeledField
  final String label; // siapkan variabel data
  final TextStyle labelStyle; // siapkan variabel data
  final Widget child; // siapkan variabel data

  const _LabeledField({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.labelStyle, // data wajib yang diterima bagian ini
    required this.child, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Column( // kirim hasil baliknya
      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
      children: [ // isi komponen di dalamnya
        Text(label, style: labelStyle), // tulisan yang tampil di layar
        const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
        child, // jalankan perintah ini
      ],
    );
  }
}
