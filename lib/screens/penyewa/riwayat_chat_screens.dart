import 'dart:async'; // ambil modul dart:async

import 'package:flutter/material.dart'; // ambil modul material.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart

/// Riwayat Sewa & Kondisi Alat (`/riwayat`) with real-time automatic updates
/// whenever Admin verifies payment or uploads condition photos!

part 'riwayat_screen.dart'; // masukkan bagian file riwayat_screen.dart
part 'detail_pesanan_screen.dart'; // masukkan bagian file detail_pesanan_screen.dart
part 'chat_admin_screen.dart'; // masukkan bagian file chat_admin_screen.dart

class ConditionPhotoPair extends StatelessWidget { // cetakan data ConditionPhotoPair
  final RentalTransaction tx; // siapkan variabel data

  const ConditionPhotoPair({super.key, required this.tx}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final awal = tx.kondisiAwalEntry; // siapkan variabel awal
    final akhir = tx.kondisiAkhirEntry; // siapkan variabel akhir

    return Row( // kirim hasil baliknya
      children: [ // isi komponen di dalamnya
        Expanded( // isi sisa ruang yang masih kosong
          child: Column( // susun ke bawah (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              if (awal != null && awal.fotoKondisi.isNotEmpty) // cek kalau datanya sudah ada
                GestureDetector( // jalankan perintah ini
                  onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                    context, // jalankan perintah ini
                    title: 'Kondisi Awal #${tx.code}', // judul utama
                    imageSource: awal.fotoKondisi, // isi nilai untuk imageSource
                    caption: // isi nilai untuk caption
                        '${awal.statusKondisi}\n${awal.catatan}\nWaktu: ${awal.waktu}', // teks yang dikirim atau ditampilkan
                  ),
                  child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                    source: awal.fotoKondisi, // isi nilai untuk source
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 96, // atur ukuran lebar atau tinggi
                    borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
                    showBorder: true, // isi nilai untuk showBorder
                  ),
                )
              else // jalankan perintah ini
                const _WaitingAdminPhotoBox(), // siapkan variabel data
              const SizedBox(height: 4), // siapkan variabel data
              Text( // tulisan yang tampil di layar
                awal != null ? awal.statusKondisi : 'Foto Serah Terima', // isi nilai untuk awal != null ? awal.statusKondisi
                maxLines: 1, // isi nilai untuk maxLines
                overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onSurfaceVariant, // atur warna
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
        Expanded( // isi sisa ruang yang masih kosong
          child: Column( // susun ke bawah (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              if (akhir != null && akhir.fotoKondisi.isNotEmpty) // cek kalau datanya sudah ada
                GestureDetector( // jalankan perintah ini
                  onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                    context, // jalankan perintah ini
                    title: 'Kondisi Kembali #${tx.code}', // judul utama
                    imageSource: akhir.fotoKondisi, // isi nilai untuk imageSource
                    caption: // isi nilai untuk caption
                        '${akhir.statusKondisi}\n${akhir.catatan}\nWaktu: ${akhir.waktu}', // teks yang dikirim atau ditampilkan
                  ),
                  child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                    source: akhir.fotoKondisi, // isi nilai untuk source
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 96, // atur ukuran lebar atau tinggi
                    borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
                    showBorder: true, // isi nilai untuk showBorder
                  ),
                )
              else // jalankan perintah ini
                const _WaitingAdminPhotoBox(), // siapkan variabel data
              const SizedBox(height: 4), // siapkan variabel data
              Text( // tulisan yang tampil di layar
                akhir != null ? akhir.statusKondisi : 'Foto Pengembalian', // isi nilai untuk akhir != null ? akhir.statusKondisi
                maxLines: 1, // isi nilai untuk maxLines
                overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onSurfaceVariant, // atur warna
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WaitingAdminPhotoBox extends StatelessWidget { // cetakan data _WaitingAdminPhotoBox
  const _WaitingAdminPhotoBox(); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return CustomPaint( // kirim hasil baliknya
      painter: _DashedBorderPainter( // isi nilai untuk painter
        color: TaniSewaColors.outline, // atur warna
        radius: TaniSewaRadius.sm, // isi nilai untuk radius
      ),
      child: Container( // kotak pembungkus tampilan
        width: double.infinity, // atur ukuran lebar atau tinggi
        height: 96, // atur ukuran lebar atau tinggi
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          color: TaniSewaColors.surfaceContainerLow, // atur warna
          borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
        ),
        child: Column( // susun ke bawah (atas ke bawah)
          mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
          children: [ // isi komponen di dalamnya
            Icon( // gambar ikon
              Icons.photo_camera_outlined, // jalankan perintah ini
              size: 22, // isi nilai untuk size
              color: TaniSewaColors.onSurfaceVariant, // atur warna
            ),
            const SizedBox(height: 4), // siapkan variabel data
            Text( // tulisan yang tampil di layar
              'Menunggu Admin', // teks yang dikirim atau ditampilkan
              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                color: TaniSewaColors.onSurfaceVariant, // atur warna
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter { // cetakan data _DashedBorderPainter
  final Color color; // siapkan variabel data
  final double radius; // siapkan variabel data

  const _DashedBorderPainter({required this.color, required this.radius}); // siapkan variabel data

  @override // ubah fungsi bawaan
  void paint(Canvas canvas, Size size) { // jalankan perintah ini
    final paint = Paint() // siapkan variabel paint
      ..color = color // jalankan perintah ini
      ..style = PaintingStyle.stroke // jalankan perintah ini
      ..strokeWidth = 1.0; // jalankan perintah ini

    final rrect = RRect.fromRectAndRadius( // siapkan variabel rrect
      Offset.zero & size, // jalankan perintah ini
      Radius.circular(radius), // jalankan perintah ini
    );
    final path = Path()..addRRect(rrect); // siapkan variabel path
    for (final metric in path.computeMetrics()) { // ulang untuk semua data di daftar
      double dist = 0; // jalankan perintah ini
      while (dist < metric.length) { // jalankan perintah ini
        final next = (dist + 5).clamp(0.0, metric.length); // siapkan variabel next
        canvas.drawPath(metric.extractPath(dist, next), paint); // jalankan perintah ini
        dist += 9; // jalankan perintah ini
      }
    }
  }

  @override // ubah fungsi bawaan
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false; // jalankan perintah ini
}

/// Detail Pesanan Penyewa (`/riwayat/detail`) with live real-time photo & status sync!
/// Halaman detail pesanan penyewa (status real-time, biaya denda, & foto kondisi).
