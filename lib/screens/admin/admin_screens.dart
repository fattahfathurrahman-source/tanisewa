import 'dart:async'; // ambil modul dart:async

import 'package:flutter/material.dart'; // ambil modul material.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart
import '../penyewa/riwayat_chat_screens.dart' show ConditionPhotoPair; // ambil modul riwayat_chat_screens.dart

part 'ringkasan_admin_screen.dart'; // masukkan bagian file ringkasan_admin_screen.dart
part 'detail_transaksi_admin_screen.dart'; // masukkan bagian file detail_transaksi_admin_screen.dart
part 'master_data_screen.dart'; // masukkan bagian file master_data_screen.dart
part 'verifikasi_admin_screen.dart'; // masukkan bagian file verifikasi_admin_screen.dart
part 'kamera_kondisi_screen.dart'; // masukkan bagian file kamera_kondisi_screen.dart

void _handleAdminBottomNav(BuildContext context, int currentIdx, int targetIdx) { // jalankan perintah ini
  if (currentIdx == targetIdx) return; // cek kondisi sebelum lanjut
  switch (targetIdx) { // pilih jalur sesuai nilainya
    case 0: // kalau nilainya cocok dengan ini
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.admin); // pindah ke halaman baru dan tutup halaman ini
      break; // jalankan perintah ini
    case 1: // kalau nilainya cocok dengan ini
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminMaster); // pindah ke halaman baru dan tutup halaman ini
      break; // jalankan perintah ini
    case 2: // kalau nilainya cocok dengan ini
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminVerifikasi); // pindah ke halaman baru dan tutup halaman ini
      break; // jalankan perintah ini
  }
}

List<Widget> _buildAdminTopActions(BuildContext context, TaniSewaState state) { // jalankan perintah ini
  return const [ // kirim hasil baliknya
    TaniSewaChatIconButton(tooltip: 'Chat Konsultasi Penyewa'), // isi nilai untuk TaniSewaChatIconButton(tooltip
    TaniSewaProfileIconButton(), // jalankan perintah ini
  ];
}

void _openAdminTransactionDetail( // jalankan perintah ini
  BuildContext context, // jalankan perintah ini
  TaniSewaState state, // jalankan perintah ini
  RentalTransaction tx, // jalankan perintah ini
) { // jalankan perintah ini
  state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
  Navigator.pushNamed(context, TaniSewaRoutes.adminTransaksiDetail); // buka halaman berikutnya
}

class _AdminVerificationCard extends StatelessWidget { // cetakan data _AdminVerificationCard
  final RentalTransaction tx; // siapkan variabel data

  const _AdminVerificationCard({required this.tx}); // siapkan variabel data

  Future<void> _decidePayment( // proses yang menunggu hasil dari server atau perangkat
    BuildContext context, // jalankan perintah ini
    TaniSewaState state, { // jalankan perintah ini
    required bool setujui, // data wajib yang diterima bagian ini
  }) async { // jalankan perintah ini
    final isPenalty = tx.status == TxStatus.verifikasiDenda; // Cek apakah Admin sedang memverifikasi bukti denda
    try { // coba jalankan proses berikut
      if (isPenalty) { // cek apakah transaksi ini kena denda
        await state.verifikasiDendaAdmin( // Setujui/Tolak bukti denda (jika disetujui -> status dikembalikan & stok pulih)
          idTransaksi: tx.idTransaksi, // isi nilai untuk idTransaksi
          setujui: setujui, // isi nilai untuk setujui
        );
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        await state.verifikasiPembayaranAdmin( // Setujui/Tolak bukti bayar awal (jika disetujui -> status dipesan)
          idTransaksi: tx.idTransaksi, // isi nilai untuk idTransaksi
          setujui: setujui, // isi nilai untuk setujui
        );
      }
      if (!context.mounted) return; // cek kondisi sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar( // jalankan perintah ini
          content: Text( // tulisan yang tampil di layar
            isPenalty // jalankan perintah ini
                ? (setujui // jalankan perintah ini
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.' // jalankan perintah ini
                    : 'Bukti denda #${tx.code} ditolak. Penyewa diminta unggah ulang.') // isi nilai untuk 
                : (setujui // isi nilai untuk 
                    ? 'Pembayaran #${tx.code} disetujui. Status kini "dipesan".' // jalankan perintah ini
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'), // isi nilai untuk 
          ),
        ),
      );
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!context.mounted) return; // cek kondisi sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
      );
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi; // siapkan variabel isPaymentReview
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda; // siapkan variabel isPenaltyReview
    final isReviewStage = isPaymentReview || isPenaltyReview; // siapkan variabel isReviewStage
    final isConditionStage = // siapkan variabel isConditionStage
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa; // jalankan perintah ini
    final reviewPhoto = isPenaltyReview ? tx.buktiDenda : tx.buktiBayar; // siapkan variabel reviewPhoto

    return Material( // kirim hasil baliknya
      color: TaniSewaColors.surfaceContainerLowest, // atur warna
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
        side: BorderSide( // isi nilai untuk side
          color: isReviewStage // atur warna
              ? TaniSewaColors.primary // jalankan perintah ini
              : TaniSewaColors.outlineVariant, // isi nilai untuk 
        ),
      ),
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
        onTap: () => _openAdminTransactionDetail(context, state, tx), // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
          child: Column( // susun ke bawah (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              Row( // susun ke samping (kiri ke kanan)
                crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Sewa #${tx.code}', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                        ),
                        const SizedBox(height: 2), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '${tx.tenantName} · ${tx.summaryTitle} (${tx.durationDays} Hari)', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                        const SizedBox(height: 2), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          tx.hasLatePenalty // jalankan perintah ini
                              ? '${TaniSewaFormatters.rupiah(tx.totalAmount)} · Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}' // ubah angka jadi tulisan Rupiah
                              : '${TaniSewaFormatters.rupiah(tx.totalAmount)} · ${tx.paymentMethod}', // ubah angka jadi tulisan Rupiah
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: tx.hasLatePenalty // atur warna
                                ? TaniSewaColors.error // jalankan perintah ini
                                : TaniSewaColors.primary, // isi nilai untuk 
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                        const SizedBox(height: 2), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          'Lokasi: ${tx.deliveryAddress} (${tx.tenantPhone})', // teks yang dikirim atau ditampilkan
                          maxLines: 1, // isi nilai untuk maxLines
                          overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                            fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8), // siapkan variabel data
                  Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.end, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
                      if (tx.isOverdue) ...[ // cek apakah pengembaliannya telat
                        const SizedBox(height: 4), // siapkan variabel data
                        TaniSewaBadge( // label kecil penanda status
                          label: 'Telat ${tx.overdueDays} hr', // tulisan pada tombol/label
                          tone: BadgeTone.error, // isi nilai untuk tone
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              if (isReviewStage && // cek kondisi sebelum lanjut
                  reviewPhoto != null && // jalankan perintah ini
                  reviewPhoto.isNotEmpty) ...[ // jalankan perintah ini
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                GestureDetector( // jalankan perintah ini
                  onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                    context, // jalankan perintah ini
                    title: isPenaltyReview // judul utama
                        ? 'Bukti Pembayaran Denda #${tx.code}' // jalankan perintah ini
                        : 'Bukti Pembayaran #${tx.code}', // isi nilai untuk 
                    imageSource: reviewPhoto, // isi nilai untuk imageSource
                    caption: isPenaltyReview // isi nilai untuk caption
                        ? '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})' // ubah angka jadi tulisan Rupiah
                        : '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                  ),
                  child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                    source: reviewPhoto, // isi nilai untuk source
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 140, // atur ukuran lebar atau tinggi
                    borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
                    showBorder: true, // isi nilai untuk showBorder
                  ),
                ),
              ],

              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              const Divider(height: 1), // siapkan variabel data
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

              if (isReviewStage) // cek kondisi sebelum lanjut
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      icon: Icons.visibility_outlined, // ikon pendukung
                      label: 'Detail', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      textColor: TaniSewaColors.onSurface, // isi nilai untuk textColor
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                        vertical: 9, // isi nilai untuk vertical
                      ),
                      onTap: () => // aksi saat tombol ditekan atau diubah
                          _openAdminTransactionDetail(context, state, tx), // jalankan perintah ini
                    ),
                    const SizedBox(width: 6), // siapkan variabel data
                    TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      label: 'Tolak', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      textColor: TaniSewaColors.error, // isi nilai untuk textColor
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                        vertical: 9, // isi nilai untuk vertical
                      ),
                      onTap: state.isBusy // aksi saat tombol ditekan atau diubah
                          ? null // jalankan perintah ini
                          : () => // isi nilai untuk 
                              _decidePayment(context, state, setujui: false), // isi nilai untuk _decidePayment(context, state, setujui
                    ),
                    const SizedBox(width: 6), // siapkan variabel data
                    Expanded( // isi sisa ruang yang masih kosong
                      child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                        icon: Icons.verified_outlined, // ikon pendukung
                        label: 'Setujui', // tulisan pada tombol/label
                        padding: const EdgeInsets.symmetric(vertical: 9), // atur jarak di dalam kotak
                        onTap: state.isBusy // aksi saat tombol ditekan atau diubah
                            ? null // jalankan perintah ini
                            : () => // isi nilai untuk 
                                _decidePayment(context, state, setujui: true), // isi nilai untuk _decidePayment(context, state, setujui
                      ),
                    ),
                  ],
                )
              else if (isConditionStage) // cek kondisi sebelum lanjut
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      icon: Icons.visibility_outlined, // ikon pendukung
                      label: 'Lihat Detail', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      textColor: TaniSewaColors.onSurface, // isi nilai untuk textColor
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                        vertical: 9, // isi nilai untuk vertical
                      ),
                      onTap: () => // aksi saat tombol ditekan atau diubah
                          _openAdminTransactionDetail(context, state, tx), // jalankan perintah ini
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Expanded( // isi sisa ruang yang masih kosong
                      child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                        icon: Icons.photo_camera_outlined, // ikon pendukung
                        label: tx.status == TxStatus.dipesan // tulisan pada tombol/label
                            ? 'Foto & Disewa' // jalankan perintah ini
                            : 'Foto & Kembali', // isi nilai untuk 
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                          vertical: 9, // isi nilai untuk vertical
                        ),
                        onTap: () { // aksi saat tombol ditekan atau diubah
                          state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                          Navigator.pushNamed( // buka halaman berikutnya
                            context, // jalankan perintah ini
                            TaniSewaRoutes.adminKamera, // jalankan perintah ini
                          );
                        },
                      ),
                    ),
                  ],
                )
              else // jalankan perintah ini
                TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                  icon: Icons.visibility_outlined, // ikon pendukung
                  label: 'Lihat Detail Transaksi', // tulisan pada tombol/label
                  trailingIcon: Icons.chevron_right_rounded, // isi nilai untuk trailingIcon
                  onTap: () => // aksi saat tombol ditekan atau diubah
                      _openAdminTransactionDetail(context, state, tx), // jalankan perintah ini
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
