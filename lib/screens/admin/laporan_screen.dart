import 'package:flutter/material.dart'; // ambil modul material.dart
import 'package:flutter/services.dart'; // ambil modul services.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart

/// Laporan Pendapatan & Keterlambatan Admin (`/admin/laporan`)
class LaporanAdminScreen extends StatefulWidget { // halaman LaporanAdminScreen
  const LaporanAdminScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<LaporanAdminScreen> createState() => _LaporanAdminScreenState(); // jalankan perintah ini
}

class _LaporanAdminScreenState extends State<LaporanAdminScreen> { // pengatur tampilan untuk LaporanAdminScreen
  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
      if (mounted) { // cek kondisi sebelum lanjut
        TaniSewaScope.of(context).refreshLaporan(); // jalankan perintah ini
      }
    });
  }

  Future<void> _salinCsv(TaniSewaState state) async { // proses yang menunggu hasil dari server atau perangkat
    final buf = StringBuffer(); // siapkan variabel buf
    buf.writeln( // jalankan perintah ini
      'Kode,Penyewa,No_HP,Tanggal_Sewa,Durasi_Hari,Total_Harga,Metode_Bayar,Status,Keterlambatan_Hari', // teks yang dikirim atau ditampilkan
    );
    for (final tx in state.transactions) { // ulang untuk semua data di daftar
      final tgl = // siapkan variabel tgl
          '${tx.startDate.year}-${tx.startDate.month.toString().padLeft(2, '0')}-${tx.startDate.day.toString().padLeft(2, '0')}'; // teks yang dikirim atau ditampilkan
      final safeName = tx.tenantName.replaceAll(',', ' '); // siapkan variabel safeName
      final safeMethod = tx.paymentMethod.replaceAll(',', ' '); // siapkan variabel safeMethod
      buf.writeln( // jalankan perintah ini
        '${tx.code},$safeName,${tx.tenantPhone},$tgl,${tx.durationDays},${tx.totalAmount},$safeMethod,${tx.status.dbValue},${tx.overdueDays}', // teks yang dikirim atau ditampilkan
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString())); // tunggu sampai prosesnya selesai
    if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
    ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
      const SnackBar( // siapkan variabel data
        content: Text( // tulisan yang tampil di layar
          'Data laporan CSV berhasil disalin! Siap ditempel ke Excel / Google Sheets.', // teks yang dikirim atau ditampilkan
        ),
      ),
    );
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final laporan = state.laporan; // siapkan variabel laporan
    final overdueList = state.transactions.where((t) => t.isOverdue).toList(); // siapkan variabel overdueList

    final totalPendapatan = laporan?.totalPendapatan ?? state.totalPendapatanLunas; // siapkan variabel totalPendapatan
    final bulanIni = laporan?.pendapatanBulanIni ?? state.totalPendapatanLunas; // siapkan variabel bulanIni
    final totalOrder = laporan?.totalTransaksiLunas ?? // siapkan variabel totalOrder
        state.transactions.where((t) => t.status.isPaidAndVerified).length; // jalankan perintah ini
    final totalTerlambat = laporan?.totalTerlambat ?? overdueList.length; // siapkan variabel totalTerlambat
    final topItems = laporan?.topItems ?? const <TopRentedItem>[]; // siapkan variabel topItems

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Laporan Pendapatan', // judul utama
        subtitle: 'Rekap Omzet & Keterlambatan Sewa', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
        actions: [ // isi nilai untuk actions
          TaniSewaCircleIconButton( // jalankan perintah ini
            icon: Icons.refresh_rounded, // ikon pendukung
            tooltip: 'Perbarui laporan', // isi nilai untuk tooltip
            iconColor: TaniSewaColors.primary, // isi nilai untuk iconColor
            onTap: () => state.refreshLaporan(), // aksi saat tombol ditekan atau diubah
          ),
        ],
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: () => state.refreshLaporan(), // isi nilai untuk onRefresh
        child: ListView( // daftar yang bisa digeser naik-turun
          physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
            vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
          ),
          children: [ // isi komponen di dalamnya
            // Hero Total Omzet
            Container( // kotak pembungkus tampilan
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.primary, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              ),
              child: Column( // susun ke bawah (atas ke bawah)
                crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                children: [ // isi komponen di dalamnya
                  Text( // tulisan yang tampil di layar
                    'Total Pendapatan Terverifikasi', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onPrimaryContainer, // atur warna
                    ),
                  ),
                  const SizedBox(height: 4), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    TaniSewaFormatters.rupiah(totalPendapatan), // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.displayLgMobile.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onPrimary, // atur warna
                      fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                    ),
                  ),
                  const SizedBox(height: 8), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Bulan Ini: ${TaniSewaFormatters.rupiah(bulanIni)} · $totalOrder Transaksi Lunas', // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onPrimaryContainer, // atur warna
                      fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // 2-Column KPI
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.surfaceContainerLowest, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                      border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Transaksi Lunas', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                        const SizedBox(height: 4), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '$totalOrder', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.headlineLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.success, // atur warna
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: totalTerlambat > 0 // atur warna
                          ? TaniSewaColors.errorContainer // jalankan perintah ini
                          : TaniSewaColors.surfaceContainerLowest, // isi nilai untuk 
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                      border: Border.all( // garis pinggir kotak
                        color: totalTerlambat > 0 // atur warna
                            ? TaniSewaColors.error // jalankan perintah ini
                            : TaniSewaColors.outlineVariant, // isi nilai untuk 
                      ),
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Sewa Terlambat', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: totalTerlambat > 0 // atur warna
                                ? TaniSewaColors.onErrorContainer // jalankan perintah ini
                                : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                          ),
                        ),
                        const SizedBox(height: 4), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '$totalTerlambat', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.headlineLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: totalTerlambat > 0 // atur warna
                                ? TaniSewaColors.onErrorContainer // jalankan perintah ini
                                : TaniSewaColors.onSurface, // isi nilai untuk 
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Top Rented Items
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
                  Text( // tulisan yang tampil di layar
                    'Alat & Paket Paling Laris', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  if (topItems.isEmpty) // cek kalau isiannya masih kosong
                    Text( // tulisan yang tampil di layar
                      'Belum ada data transaksi lunas untuk dianalisis.', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    )
                  else // jalankan perintah ini
                    for (int i = 0; i < topItems.length; i++) ...[ // ulang untuk semua data di daftar
                      if (i > 0) const Divider(height: 16), // cek kondisi sebelum lanjut
                      Row( // susun ke samping (kiri ke kanan)
                        children: [ // isi komponen di dalamnya
                          Container( // kotak pembungkus tampilan
                            width: 26, // atur ukuran lebar atau tinggi
                            height: 26, // atur ukuran lebar atau tinggi
                            alignment: Alignment.center, // isi nilai untuk alignment
                            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                              color: TaniSewaColors.surfaceContainerLow, // atur warna
                              shape: BoxShape.circle, // isi nilai untuk shape
                            ),
                            child: Text( // tulisan yang tampil di layar
                              '${i + 1}', // teks yang dikirim atau ditampilkan
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.primary, // atur warna
                              ),
                            ),
                          ),
                          const SizedBox(width: 10), // siapkan variabel data
                          Expanded( // isi sisa ruang yang masih kosong
                            child: Column( // susun ke bawah (atas ke bawah)
                              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                              children: [ // isi komponen di dalamnya
                                Text( // tulisan yang tampil di layar
                                  topItems[i].namaItem, // jalankan perintah ini
                                  style: TaniSewaTextStyles.labelLg, // atur bentuk, ukuran, dan warna tulisan
                                ),
                                Text( // tulisan yang tampil di layar
                                  '${topItems[i].totalUnit} unit · ${topItems[i].totalOrder} order', // teks yang dikirim atau ditampilkan
                                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                                    fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text( // tulisan yang tampil di layar
                            TaniSewaFormatters.rupiah(topItems[i].totalOmzet), // ubah angka jadi tulisan Rupiah
                            style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              color: TaniSewaColors.primary, // atur warna
                            ),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Overdue Rentals
            if (overdueList.isNotEmpty) ...[ // cek apakah pengembaliannya telat
              Text( // tulisan yang tampil di layar
                'Daftar Penyewaan Terlambat', // teks yang dikirim atau ditampilkan
                style: TaniSewaTextStyles.titleLg, // atur bentuk, ukuran, dan warna tulisan
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              for (final tx in overdueList) ...[ // ulang untuk semua data di daftar
                Container( // kotak pembungkus tampilan
                  margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm), // isi nilai untuk margin
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                  decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                    color: TaniSewaColors.errorContainer, // atur warna
                    borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                    border: Border.all(color: TaniSewaColors.error), // atur warna
                  ),
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Row( // susun ke samping (kiri ke kanan)
                        children: [ // isi komponen di dalamnya
                          Expanded( // isi sisa ruang yang masih kosong
                            child: Text( // tulisan yang tampil di layar
                              'Sewa #${tx.code} · ${tx.tenantName}', // teks yang dikirim atau ditampilkan
                              style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.onErrorContainer, // atur warna
                              ),
                            ),
                          ),
                          TaniSewaBadge( // label kecil penanda status
                            label: 'Telat ${tx.overdueDays} hr', // tulisan pada tombol/label
                            tone: BadgeTone.error, // isi nilai untuk tone
                          ),
                        ],
                      ),
                      const SizedBox(height: 4), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        '${tx.summaryTitle} · Estimasi Denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}', // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onErrorContainer, // atur warna
                        ),
                      ),
                      const SizedBox(height: 8), // siapkan variabel data
                      TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                        icon: Icons.visibility_outlined, // ikon pendukung
                        label: 'Buka Detail & Hubungi Penyewa', // tulisan pada tombol/label
                        onTap: () { // aksi saat tombol ditekan atau diubah
                          state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                          Navigator.pushNamed( // buka halaman berikutnya
                            context, // jalankan perintah ini
                            TaniSewaRoutes.adminTransaksiDetail, // jalankan perintah ini
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      bottomBar: Container( // kotak pembungkus tampilan
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          color: TaniSewaColors.surfaceContainerLowest, // atur warna
          border: Border( // garis pinggir kotak
            top: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
          ),
        ),
        child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
          icon: Icons.download_rounded, // ikon pendukung
          label: 'Salin Laporan CSV (Excel)', // tulisan pada tombol/label
          onTap: () => _salinCsv(state), // aksi saat tombol ditekan atau diubah
        ),
      ),
    );
  }
}
