import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart
import 'package:flutter/services.dart'; // Import pustaka/modul package:flutter/services.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart

/// Laporan Pendapatan & Keterlambatan Admin (`/admin/laporan`)
class LaporanAdminScreen extends StatefulWidget { // Definisi class LaporanAdminScreen
  const LaporanAdminScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<LaporanAdminScreen> createState() => _LaporanAdminScreenState(); // Eksekusi pernyataan/properti program
}

class _LaporanAdminScreenState extends State<LaporanAdminScreen> { // Definisi class _LaporanAdminScreenState
  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
      if (mounted) { // Pengecekan kondisi percabangan
        TaniSewaScope.of(context).refreshLaporan(); // Eksekusi pernyataan/properti program
      }
    });
  }

  Future<void> _salinCsv(TaniSewaState state) async { // Fungsi asynchronous yang mengembalikan Future
    final buf = StringBuffer(); // Inisialisasi nilai buf
    buf.writeln( // Eksekusi pernyataan/properti program
      'Kode,Penyewa,No_HP,Tanggal_Sewa,Durasi_Hari,Total_Harga,Metode_Bayar,Status,Keterlambatan_Hari', // Eksekusi pernyataan/properti program
    );
    for (final tx in state.transactions) { // Perulangan untuk memproses setiap item dalam daftar
      final tgl = // Inisialisasi nilai tgl
          '${tx.startDate.year}-${tx.startDate.month.toString().padLeft(2, '0')}-${tx.startDate.day.toString().padLeft(2, '0')}'; // Eksekusi pernyataan/properti program
      final safeName = tx.tenantName.replaceAll(',', ' '); // Inisialisasi nilai safeName
      final safeMethod = tx.paymentMethod.replaceAll(',', ' '); // Inisialisasi nilai safeMethod
      buf.writeln( // Eksekusi pernyataan/properti program
        '${tx.code},$safeName,${tx.tenantPhone},$tgl,${tx.durationDays},${tx.totalAmount},$safeMethod,${tx.status.dbValue},${tx.overdueDays}', // Eksekusi pernyataan/properti program
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString())); // Tunggu proses asynchronous hingga selesai
    if (!mounted) return; // Pengecekan kondisi percabangan
    ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
      const SnackBar( // Inisialisasi nilai variabel
        content: Text( // Tampilkan widget teks di layar
          'Data laporan CSV berhasil disalin! Siap ditempel ke Excel / Google Sheets.', // Eksekusi pernyataan/properti program
        ),
      ),
    );
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final laporan = state.laporan; // Inisialisasi nilai laporan
    final overdueList = state.transactions.where((t) => t.isOverdue).toList(); // Inisialisasi nilai overdueList

    final totalPendapatan = laporan?.totalPendapatan ?? state.totalPendapatanLunas; // Inisialisasi nilai totalPendapatan
    final bulanIni = laporan?.pendapatanBulanIni ?? state.totalPendapatanLunas; // Inisialisasi nilai bulanIni
    final totalOrder = laporan?.totalTransaksiLunas ?? // Inisialisasi nilai totalOrder
        state.transactions.where((t) => t.status.isPaidAndVerified).length; // Eksekusi pernyataan/properti program
    final totalTerlambat = laporan?.totalTerlambat ?? overdueList.length; // Inisialisasi nilai totalTerlambat
    final topItems = laporan?.topItems ?? const <TopRentedItem>[]; // Inisialisasi nilai topItems

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Laporan Pendapatan', // Judul utama yang ditampilkan
        subtitle: 'Rekap Omzet & Keterlambatan Sewa', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
        actions: [ // Eksekusi pernyataan/properti program
          TaniSewaCircleIconButton( // Eksekusi pernyataan/properti program
            icon: Icons.refresh_rounded, // Ikon pendukung pada komponen
            tooltip: 'Perbarui laporan', // Eksekusi pernyataan/properti program
            iconColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
            onTap: () => state.refreshLaporan(), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
          ),
        ],
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: () => state.refreshLaporan(), // Eksekusi pernyataan/properti program
        child: ListView( // Daftar konten yang dapat digulir (scroll)
          physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
            vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          ),
          children: [ // Daftar widget anak di dalam tata letak ini
            // Hero Total Omzet
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.primary, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              ),
              child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                children: [ // Daftar widget anak di dalam tata letak ini
                  Text( // Tampilkan widget teks di layar
                    'Total Pendapatan Terverifikasi', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onPrimaryContainer, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: 4), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    TaniSewaFormatters.rupiah(totalPendapatan), // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.displayLgMobile.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                      fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                    ),
                  ),
                  const SizedBox(height: 8), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Bulan Ini: ${TaniSewaFormatters.rupiah(bulanIni)} · $totalOrder Transaksi Lunas', // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onPrimaryContainer, // Pengaturan warna elemen
                      fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // 2-Column KPI
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                      border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Transaksi Lunas', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                        const SizedBox(height: 4), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '$totalOrder', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.headlineLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.success, // Pengaturan warna elemen
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: totalTerlambat > 0 // Pengaturan warna elemen
                          ? TaniSewaColors.errorContainer // Eksekusi pernyataan/properti program
                          : TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                      border: Border.all( // Garis tepi pembungkus
                        color: totalTerlambat > 0 // Pengaturan warna elemen
                            ? TaniSewaColors.error // Eksekusi pernyataan/properti program
                            : TaniSewaColors.outlineVariant, // Eksekusi pernyataan/properti program
                      ),
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Sewa Terlambat', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: totalTerlambat > 0 // Pengaturan warna elemen
                                ? TaniSewaColors.onErrorContainer // Eksekusi pernyataan/properti program
                                : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                          ),
                        ),
                        const SizedBox(height: 4), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '$totalTerlambat', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.headlineLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: totalTerlambat > 0 // Pengaturan warna elemen
                                ? TaniSewaColors.onErrorContainer // Eksekusi pernyataan/properti program
                                : TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Top Rented Items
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
                  Text( // Tampilkan widget teks di layar
                    'Alat & Paket Paling Laris', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  if (topItems.isEmpty) // Pengecekan kondisi percabangan
                    Text( // Tampilkan widget teks di layar
                      'Belum ada data transaksi lunas untuk dianalisis.', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    )
                  else // Eksekusi pernyataan/properti program
                    for (int i = 0; i < topItems.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                      if (i > 0) const Divider(height: 16), // Pengecekan kondisi percabangan
                      Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Container( // Wadah pembungkus dengan padding, warna latar, atau border
                            width: 26, // Pengaturan ukuran lebar/tinggi elemen
                            height: 26, // Pengaturan ukuran lebar/tinggi elemen
                            alignment: Alignment.center, // Eksekusi pernyataan/properti program
                            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                              color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                              shape: BoxShape.circle, // Eksekusi pernyataan/properti program
                            ),
                            child: Text( // Tampilkan widget teks di layar
                              '${i + 1}', // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.primary, // Pengaturan warna elemen
                              ),
                            ),
                          ),
                          const SizedBox(width: 10), // Inisialisasi nilai variabel
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                              children: [ // Daftar widget anak di dalam tata letak ini
                                Text( // Tampilkan widget teks di layar
                                  topItems[i].namaItem, // Eksekusi pernyataan/properti program
                                  style: TaniSewaTextStyles.labelLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                                ),
                                Text( // Tampilkan widget teks di layar
                                  '${topItems[i].totalUnit} unit · ${topItems[i].totalOrder} order', // Eksekusi pernyataan/properti program
                                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                                    fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text( // Tampilkan widget teks di layar
                            TaniSewaFormatters.rupiah(topItems[i].totalOmzet), // Format angka nominal menjadi format mata uang Rupiah
                            style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: TaniSewaColors.primary, // Pengaturan warna elemen
                            ),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Overdue Rentals
            if (overdueList.isNotEmpty) ...[ // Pengecekan kondisi percabangan
              Text( // Tampilkan widget teks di layar
                'Daftar Penyewaan Terlambat', // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.titleLg, // Pengaturan gaya huruf, ukuran, dan warna teks
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              for (final tx in overdueList) ...[ // Perulangan untuk memproses setiap item dalam daftar
                Container( // Wadah pembungkus dengan padding, warna latar, atau border
                  margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm), // Eksekusi pernyataan/properti program
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                  decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                    color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                    borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                    border: Border.all(color: TaniSewaColors.error), // Pengaturan warna elemen
                  ),
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: Text( // Tampilkan widget teks di layar
                              'Sewa #${tx.code} · ${tx.tenantName}', // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                              ),
                            ),
                          ),
                          TaniSewaBadge( // Label badge status berwarna
                            label: 'Telat ${tx.overdueDays} hr', // Teks label yang ditampilkan pada komponen
                            tone: BadgeTone.error, // Eksekusi pernyataan/properti program
                          ),
                        ],
                      ),
                      const SizedBox(height: 4), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        '${tx.summaryTitle} · Estimasi Denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}', // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                        ),
                      ),
                      const SizedBox(height: 8), // Inisialisasi nilai variabel
                      TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                        icon: Icons.visibility_outlined, // Ikon pendukung pada komponen
                        label: 'Buka Detail & Hubungi Penyewa', // Teks label yang ditampilkan pada komponen
                        onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                          Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                            context, // Eksekusi pernyataan/properti program
                            TaniSewaRoutes.adminTransaksiDetail, // Eksekusi pernyataan/properti program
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
      bottomBar: Container( // Wadah pembungkus dengan padding, warna latar, atau border
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
          border: Border( // Garis tepi pembungkus
            top: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
          ),
        ),
        child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
          icon: Icons.download_rounded, // Ikon pendukung pada komponen
          label: 'Salin Laporan CSV (Excel)', // Teks label yang ditampilkan pada komponen
          onTap: () => _salinCsv(state), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        ),
      ),
    );
  }
}
