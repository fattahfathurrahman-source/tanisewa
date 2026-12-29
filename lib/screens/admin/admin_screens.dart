import 'dart:async'; // Import pustaka/modul dart:async

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // Import pustaka/modul ../../services/tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart
import '../penyewa/riwayat_chat_screens.dart' show ConditionPhotoPair; // Import pustaka/modul ../penyewa/riwayat_chat_screens.dart

part 'ringkasan_admin_screen.dart'; // Sertakan sub-file ringkasan_admin_screen.dart
part 'detail_transaksi_admin_screen.dart'; // Sertakan sub-file detail_transaksi_admin_screen.dart
part 'master_data_screen.dart'; // Sertakan sub-file master_data_screen.dart
part 'verifikasi_admin_screen.dart'; // Sertakan sub-file verifikasi_admin_screen.dart
part 'kamera_kondisi_screen.dart'; // Sertakan sub-file kamera_kondisi_screen.dart

void _handleAdminBottomNav(BuildContext context, int currentIdx, int targetIdx) { // Eksekusi pernyataan/properti program
  if (currentIdx == targetIdx) return; // Pengecekan kondisi percabangan
  switch (targetIdx) { // Percabangan nilai menggunakan switch
    case 0: // Kasus nilai yang diperiksa pada switch
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.admin); // Pindah halaman dan ganti halaman saat ini dari riwayat
      break; // Eksekusi pernyataan/properti program
    case 1: // Kasus nilai yang diperiksa pada switch
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminMaster); // Pindah halaman dan ganti halaman saat ini dari riwayat
      break; // Eksekusi pernyataan/properti program
    case 2: // Kasus nilai yang diperiksa pada switch
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminVerifikasi); // Pindah halaman dan ganti halaman saat ini dari riwayat
      break; // Eksekusi pernyataan/properti program
  }
}

List<Widget> _buildAdminTopActions(BuildContext context, TaniSewaState state) { // Eksekusi pernyataan/properti program
  return const [ // Kembalikan hasil widget/nilai dari fungsi ini
    TaniSewaChatIconButton(tooltip: 'Chat Konsultasi Penyewa'), // Eksekusi pernyataan/properti program
    TaniSewaProfileIconButton(), // Eksekusi pernyataan/properti program
  ];
}

void _openAdminTransactionDetail( // Eksekusi pernyataan/properti program
  BuildContext context, // Eksekusi pernyataan/properti program
  TaniSewaState state, // Eksekusi pernyataan/properti program
  RentalTransaction tx, // Eksekusi pernyataan/properti program
) { // Eksekusi pernyataan/properti program
  state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
  Navigator.pushNamed(context, TaniSewaRoutes.adminTransaksiDetail); // Navigasi berpindah ke halaman tujuan
}

class _AdminVerificationCard extends StatelessWidget { // Definisi class _AdminVerificationCard
  final RentalTransaction tx; // Inisialisasi nilai variabel

  const _AdminVerificationCard({required this.tx}); // Inisialisasi nilai variabel

  Future<void> _decidePayment( // Fungsi asynchronous yang mengembalikan Future
    BuildContext context, // Eksekusi pernyataan/properti program
    TaniSewaState state, { // Eksekusi pernyataan/properti program
    required bool setujui, // Parameter properti yang diterima oleh class ini
  }) async { // Eksekusi pernyataan/properti program
    final isPenalty = tx.status == TxStatus.verifikasiDenda; // Cek apakah Admin sedang memverifikasi bukti denda
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      if (isPenalty) { // Pengecekan kondisi percabangan
        await state.verifikasiDendaAdmin( // Setujui/Tolak bukti denda (jika disetujui -> status dikembalikan & stok pulih)
          idTransaksi: tx.idTransaksi, // Eksekusi pernyataan/properti program
          setujui: setujui, // Eksekusi pernyataan/properti program
        );
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        await state.verifikasiPembayaranAdmin( // Setujui/Tolak bukti bayar awal (jika disetujui -> status dipesan)
          idTransaksi: tx.idTransaksi, // Eksekusi pernyataan/properti program
          setujui: setujui, // Eksekusi pernyataan/properti program
        );
      }
      if (!context.mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar( // Eksekusi pernyataan/properti program
          content: Text( // Tampilkan widget teks di layar
            isPenalty // Eksekusi pernyataan/properti program
                ? (setujui // Eksekusi pernyataan/properti program
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.' // Eksekusi pernyataan/properti program
                    : 'Bukti denda #${tx.code} ditolak. Penyewa diminta unggah ulang.') // Eksekusi pernyataan/properti program
                : (setujui // Eksekusi pernyataan/properti program
                    ? 'Pembayaran #${tx.code} disetujui. Status kini "dipesan".' // Eksekusi pernyataan/properti program
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'), // Eksekusi pernyataan/properti program
          ),
        ),
      );
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!context.mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
      );
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi; // Inisialisasi nilai isPaymentReview
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda; // Inisialisasi nilai isPenaltyReview
    final isReviewStage = isPaymentReview || isPenaltyReview; // Inisialisasi nilai isReviewStage
    final isConditionStage = // Inisialisasi nilai isConditionStage
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa; // Eksekusi pernyataan/properti program
    final reviewPhoto = isPenaltyReview ? tx.buktiDenda : tx.buktiBayar; // Inisialisasi nilai reviewPhoto

    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
        side: BorderSide( // Eksekusi pernyataan/properti program
          color: isReviewStage // Pengaturan warna elemen
              ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
              : TaniSewaColors.outlineVariant, // Eksekusi pernyataan/properti program
        ),
      ),
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
        onTap: () => _openAdminTransactionDetail(context, state, tx), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              Row( // Susun widget anak secara horizontal (kiri ke kanan)
                crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Sewa #${tx.code}', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                        ),
                        const SizedBox(height: 2), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '${tx.tenantName} · ${tx.summaryTitle} (${tx.durationDays} Hari)', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                        const SizedBox(height: 2), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          tx.hasLatePenalty // Eksekusi pernyataan/properti program
                              ? '${TaniSewaFormatters.rupiah(tx.totalAmount)} · Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}' // Format angka nominal menjadi format mata uang Rupiah
                              : '${TaniSewaFormatters.rupiah(tx.totalAmount)} · ${tx.paymentMethod}', // Format angka nominal menjadi format mata uang Rupiah
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: tx.hasLatePenalty // Pengaturan warna elemen
                                ? TaniSewaColors.error // Eksekusi pernyataan/properti program
                                : TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                        const SizedBox(height: 2), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          'Lokasi: ${tx.deliveryAddress} (${tx.tenantPhone})', // Eksekusi pernyataan/properti program
                          maxLines: 1, // Eksekusi pernyataan/properti program
                          overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                            fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8), // Inisialisasi nilai variabel
                  Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.end, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
                      if (tx.isOverdue) ...[ // Pengecekan kondisi percabangan
                        const SizedBox(height: 4), // Inisialisasi nilai variabel
                        TaniSewaBadge( // Label badge status berwarna
                          label: 'Telat ${tx.overdueDays} hr', // Teks label yang ditampilkan pada komponen
                          tone: BadgeTone.error, // Eksekusi pernyataan/properti program
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              if (isReviewStage && // Pengecekan kondisi percabangan
                  reviewPhoto != null && // Eksekusi pernyataan/properti program
                  reviewPhoto.isNotEmpty) ...[ // Eksekusi pernyataan/properti program
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                GestureDetector( // Eksekusi pernyataan/properti program
                  onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    context, // Eksekusi pernyataan/properti program
                    title: isPenaltyReview // Judul utama yang ditampilkan
                        ? 'Bukti Pembayaran Denda #${tx.code}' // Eksekusi pernyataan/properti program
                        : 'Bukti Pembayaran #${tx.code}', // Eksekusi pernyataan/properti program
                    imageSource: reviewPhoto, // Eksekusi pernyataan/properti program
                    caption: isPenaltyReview // Eksekusi pernyataan/properti program
                        ? '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})' // Format angka nominal menjadi format mata uang Rupiah
                        : '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                  ),
                  child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                    source: reviewPhoto, // Eksekusi pernyataan/properti program
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 140, // Pengaturan ukuran lebar/tinggi elemen
                    borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
                    showBorder: true, // Eksekusi pernyataan/properti program
                  ),
                ),
              ],

              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              const Divider(height: 1), // Inisialisasi nilai variabel
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

              if (isReviewStage) // Pengecekan kondisi percabangan
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      icon: Icons.visibility_outlined, // Ikon pendukung pada komponen
                      label: 'Detail', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      textColor: TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                        vertical: 9, // Eksekusi pernyataan/properti program
                      ),
                      onTap: () => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          _openAdminTransactionDetail(context, state, tx), // Eksekusi pernyataan/properti program
                    ),
                    const SizedBox(width: 6), // Inisialisasi nilai variabel
                    TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      label: 'Tolak', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      textColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                        vertical: 9, // Eksekusi pernyataan/properti program
                      ),
                      onTap: state.isBusy // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          ? null // Eksekusi pernyataan/properti program
                          : () => // Eksekusi pernyataan/properti program
                              _decidePayment(context, state, setujui: false), // Eksekusi pernyataan/properti program
                    ),
                    const SizedBox(width: 6), // Inisialisasi nilai variabel
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                        icon: Icons.verified_outlined, // Ikon pendukung pada komponen
                        label: 'Setujui', // Teks label yang ditampilkan pada komponen
                        padding: const EdgeInsets.symmetric(vertical: 9), // Pengaturan jarak isi di dalam elemen
                        onTap: state.isBusy // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                            ? null // Eksekusi pernyataan/properti program
                            : () => // Eksekusi pernyataan/properti program
                                _decidePayment(context, state, setujui: true), // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                )
              else if (isConditionStage) // Pengecekan kondisi percabangan
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      icon: Icons.visibility_outlined, // Ikon pendukung pada komponen
                      label: 'Lihat Detail', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      textColor: TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                        vertical: 9, // Eksekusi pernyataan/properti program
                      ),
                      onTap: () => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          _openAdminTransactionDetail(context, state, tx), // Eksekusi pernyataan/properti program
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                        icon: Icons.photo_camera_outlined, // Ikon pendukung pada komponen
                        label: tx.status == TxStatus.dipesan // Teks label yang ditampilkan pada komponen
                            ? 'Foto & Disewa' // Eksekusi pernyataan/properti program
                            : 'Foto & Kembali', // Eksekusi pernyataan/properti program
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                          vertical: 9, // Eksekusi pernyataan/properti program
                        ),
                        onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                          Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                            context, // Eksekusi pernyataan/properti program
                            TaniSewaRoutes.adminKamera, // Eksekusi pernyataan/properti program
                          );
                        },
                      ),
                    ),
                  ],
                )
              else // Eksekusi pernyataan/properti program
                TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                  icon: Icons.visibility_outlined, // Ikon pendukung pada komponen
                  label: 'Lihat Detail Transaksi', // Teks label yang ditampilkan pada komponen
                  trailingIcon: Icons.chevron_right_rounded, // Eksekusi pernyataan/properti program
                  onTap: () => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      _openAdminTransactionDetail(context, state, tx), // Eksekusi pernyataan/properti program
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Complete Admin Transaction Detail Screen (`/admin/transaksi/detail`)
/// Shows full tenant profile, items, payment receipt verification, condition photos & actions!
