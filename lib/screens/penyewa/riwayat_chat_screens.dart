import 'dart:async'; // Import pustaka/modul dart:async

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // Import pustaka/modul ../../services/tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart

/// Riwayat Sewa & Kondisi Alat (`/riwayat`) with real-time automatic updates
/// whenever Admin verifies payment or uploads condition photos!

part 'riwayat_screen.dart'; // Sertakan sub-file riwayat_screen.dart
part 'detail_pesanan_screen.dart'; // Sertakan sub-file detail_pesanan_screen.dart
part 'chat_admin_screen.dart'; // Sertakan sub-file chat_admin_screen.dart

class ConditionPhotoPair extends StatelessWidget { // Definisi class ConditionPhotoPair
  final RentalTransaction tx; // Inisialisasi nilai variabel

  const ConditionPhotoPair({super.key, required this.tx}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final awal = tx.kondisiAwalEntry; // Inisialisasi nilai awal
    final akhir = tx.kondisiAkhirEntry; // Inisialisasi nilai akhir

    return Row( // Kembalikan hasil widget/nilai dari fungsi ini
      children: [ // Daftar widget anak di dalam tata letak ini
        Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              if (awal != null && awal.fotoKondisi.isNotEmpty) // Pengecekan kondisi percabangan
                GestureDetector( // Eksekusi pernyataan/properti program
                  onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    context, // Eksekusi pernyataan/properti program
                    title: 'Kondisi Awal #${tx.code}', // Judul utama yang ditampilkan
                    imageSource: awal.fotoKondisi, // Eksekusi pernyataan/properti program
                    caption: // Eksekusi pernyataan/properti program
                        '${awal.statusKondisi}\n${awal.catatan}\nWaktu: ${awal.waktu}', // Eksekusi pernyataan/properti program
                  ),
                  child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                    source: awal.fotoKondisi, // Eksekusi pernyataan/properti program
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 96, // Pengaturan ukuran lebar/tinggi elemen
                    borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
                    showBorder: true, // Eksekusi pernyataan/properti program
                  ),
                )
              else // Eksekusi pernyataan/properti program
                const _WaitingAdminPhotoBox(), // Inisialisasi nilai variabel
              const SizedBox(height: 4), // Inisialisasi nilai variabel
              Text( // Tampilkan widget teks di layar
                awal != null ? awal.statusKondisi : 'Foto Serah Terima', // Eksekusi pernyataan/properti program
                maxLines: 1, // Eksekusi pernyataan/properti program
                overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
        Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              if (akhir != null && akhir.fotoKondisi.isNotEmpty) // Pengecekan kondisi percabangan
                GestureDetector( // Eksekusi pernyataan/properti program
                  onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    context, // Eksekusi pernyataan/properti program
                    title: 'Kondisi Kembali #${tx.code}', // Judul utama yang ditampilkan
                    imageSource: akhir.fotoKondisi, // Eksekusi pernyataan/properti program
                    caption: // Eksekusi pernyataan/properti program
                        '${akhir.statusKondisi}\n${akhir.catatan}\nWaktu: ${akhir.waktu}', // Eksekusi pernyataan/properti program
                  ),
                  child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                    source: akhir.fotoKondisi, // Eksekusi pernyataan/properti program
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 96, // Pengaturan ukuran lebar/tinggi elemen
                    borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
                    showBorder: true, // Eksekusi pernyataan/properti program
                  ),
                )
              else // Eksekusi pernyataan/properti program
                const _WaitingAdminPhotoBox(), // Inisialisasi nilai variabel
              const SizedBox(height: 4), // Inisialisasi nilai variabel
              Text( // Tampilkan widget teks di layar
                akhir != null ? akhir.statusKondisi : 'Foto Pengembalian', // Eksekusi pernyataan/properti program
                maxLines: 1, // Eksekusi pernyataan/properti program
                overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WaitingAdminPhotoBox extends StatelessWidget { // Definisi class _WaitingAdminPhotoBox
  const _WaitingAdminPhotoBox(); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return CustomPaint( // Kembalikan hasil widget/nilai dari fungsi ini
      painter: _DashedBorderPainter( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.outline, // Pengaturan warna elemen
        radius: TaniSewaRadius.sm, // Eksekusi pernyataan/properti program
      ),
      child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
        width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
        height: 96, // Pengaturan ukuran lebar/tinggi elemen
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
          borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
        ),
        child: Column( // Susun widget anak secara vertikal (atas ke bawah)
          mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
          children: [ // Daftar widget anak di dalam tata letak ini
            Icon( // Tampilkan ikon Material di layar
              Icons.photo_camera_outlined, // Eksekusi pernyataan/properti program
              size: 22, // Eksekusi pernyataan/properti program
              color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
            ),
            const SizedBox(height: 4), // Inisialisasi nilai variabel
            Text( // Tampilkan widget teks di layar
              'Menunggu Admin', // Eksekusi pernyataan/properti program
              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter { // Definisi class _DashedBorderPainter
  final Color color; // Inisialisasi nilai variabel
  final double radius; // Inisialisasi nilai variabel

  const _DashedBorderPainter({required this.color, required this.radius}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  void paint(Canvas canvas, Size size) { // Eksekusi pernyataan/properti program
    final paint = Paint() // Inisialisasi nilai paint
      ..color = color // Eksekusi pernyataan/properti program
      ..style = PaintingStyle.stroke // Eksekusi pernyataan/properti program
      ..strokeWidth = 1.0; // Eksekusi pernyataan/properti program

    final rrect = RRect.fromRectAndRadius( // Inisialisasi nilai rrect
      Offset.zero & size, // Eksekusi pernyataan/properti program
      Radius.circular(radius), // Eksekusi pernyataan/properti program
    );
    final path = Path()..addRRect(rrect); // Inisialisasi nilai path
    for (final metric in path.computeMetrics()) { // Perulangan untuk memproses setiap item dalam daftar
      double dist = 0; // Eksekusi pernyataan/properti program
      while (dist < metric.length) { // Eksekusi pernyataan/properti program
        final next = (dist + 5).clamp(0.0, metric.length); // Inisialisasi nilai next
        canvas.drawPath(metric.extractPath(dist, next), paint); // Eksekusi pernyataan/properti program
        dist += 9; // Eksekusi pernyataan/properti program
      }
    }
  }

  @override // Menimpa (override) method bawaan class induk
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false; // Eksekusi pernyataan/properti program
}

/// Detail Pesanan Penyewa (`/riwayat/detail`) with live real-time photo & status sync!
/// Halaman detail pesanan penyewa (status real-time, biaya denda, & foto kondisi).
