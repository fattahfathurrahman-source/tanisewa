part of 'riwayat_chat_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Detail Pesanan Penyewa: rincian biaya, denda keterlambatan & foto kondisi.
// ============================================================================

class DetailPesananScreen extends StatefulWidget { // Definisi class DetailPesananScreen
  const DetailPesananScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<DetailPesananScreen> createState() => _DetailPesananScreenState(); // Eksekusi pernyataan/properti program
}

class _DetailPesananScreenState extends State<DetailPesananScreen> { // Definisi class _DetailPesananScreenState
  Timer? _liveTimer; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
      if (!mounted) return; // Pengecekan kondisi percabangan
      final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
      if (state.enableRealtimePolling) { // Pengecekan kondisi percabangan
        _liveTimer = Timer.periodic(const Duration(seconds: 2), (_) { // Eksekusi pernyataan/properti program
          if (mounted) { // Pengecekan kondisi percabangan
            unawaited(TaniSewaScope.of(context).refreshTransaksi()); // Eksekusi pernyataan/properti program
          }
        });
      }
    });
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _liveTimer?.cancel(); // Eksekusi pernyataan/properti program
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final tx = state.findTransaction(state.selectedTransactionId); // Cari data transaksi yang sedang dipilih
    if (tx == null) { // Pengecekan kondisi percabangan
      return const Scaffold( // Kembalikan struktur halaman Scaffold
        body: Center(child: Text('Pesanan tidak ditemukan')), // Tampilkan widget teks di layar
      );
    }

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Detail Pesanan', // Judul utama yang ditampilkan
        subtitle: '#${tx.code}', // Judul utama yang ditampilkan
        monoSubtitle: true, // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // Label badge status berwarna
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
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
                  'Status Penyewaan (Real-Time)', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TaniSewaStatusStepper(status: tx.status), // Indikator langkah progres status sewa (dipesan -> disewa -> dikembalikan)
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Rented Item Summary (`detail_transaksi`)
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
                  'Alat yang Disewa', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                for (int i = 0; i < tx.items.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                  if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // Pengecekan kondisi percabangan
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                        source: tx.items[i].imageSource, // Eksekusi pernyataan/properti program
                        width: 64, // Pengaturan ukuran lebar/tinggi elemen
                        height: 64, // Pengaturan ukuran lebar/tinggi elemen
                        borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
                        showBorder: true, // Eksekusi pernyataan/properti program
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                          crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                          children: [ // Daftar widget anak di dalam tata letak ini
                            Text( // Tampilkan widget teks di layar
                              tx.items[i].name, // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                            ),
                            const SizedBox(height: 2), // Inisialisasi nilai variabel
                            Text( // Tampilkan widget teks di layar
                              '${tx.items[i].quantity} unit · ${tx.durationDays} hari (${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)})', // Format tanggal/waktu ke format Indonesia
                              style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                                fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        'Harga Sewa (${tx.durationDays} hari)', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // Format angka nominal menjadi format mata uang Rupiah
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Metode Bayar', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
                      child: Text( // Tampilkan widget teks di layar
                        '${tx.paymentMethod} · ${tx.status.badgeLabel}', // Eksekusi pernyataan/properti program
                        textAlign: TextAlign.right, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                  ],
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                    icon: Icons.receipt_long_outlined, // Ikon pendukung pada komponen
                    label: 'Lihat Foto Bukti Pembayaran', // Teks label yang ditampilkan pada komponen
                    textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Pembayaran #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiBayar!, // Eksekusi pernyataan/properti program
                      caption: 'Metode: ${tx.paymentMethod}', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                    icon: Icons.receipt_long_outlined, // Ikon pendukung pada komponen
                    label: 'Lihat Foto Bukti Pembayaran Denda', // Teks label yang ditampilkan pada komponen
                    textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Pembayaran Denda #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          'Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        tx.status.isPaidAndVerified // Eksekusi pernyataan/properti program
                            ? 'Biaya Sewa (Lunas)' // Eksekusi pernyataan/properti program
                            : 'Total Tagihan Sewa', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // Format angka nominal menjadi format mata uang Rupiah
                      style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.primary, // Pengaturan warna elemen
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
                if (tx.hasLatePenalty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: 6), // Inisialisasi nilai variabel
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Text( // Tampilkan widget teks di layar
                          tx.dendaNominal > 0 // Eksekusi pernyataan/properti program
                              ? 'Biaya Denda Keterlambatan' // Eksekusi pernyataan/properti program
                              : 'Estimasi Denda (${tx.overdueDays} Hari)', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.error, // Pengaturan warna elemen
                            fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee), // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.error, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6), // Inisialisasi nilai variabel
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Text( // Tampilkan widget teks di layar
                          'Total Keseluruhan (Sewa + Denda)', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                        ),
                      ),
                      const SizedBox(width: 8), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah( // Format angka nominal menjadi format mata uang Rupiah
                          tx.totalAmount + tx.effectiveLateFee, // Eksekusi pernyataan/properti program
                        ),
                        style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Data Penyewa & Lokasi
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
                  'Data Penyewa & Lokasi', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Nama Penyewa', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Text(tx.tenantName, style: TaniSewaTextStyles.bodyMd), // Tampilkan widget teks di layar
                  ],
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Nomor HP', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Text( // Tampilkan widget teks di layar
                      tx.tenantPhone, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Alamat Lahan / Pengiriman', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: 2), // Inisialisasi nilai variabel
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd), // Tampilkan widget teks di layar
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Foto Kondisi Alat (`riwayat_kondisi`)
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
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        'Riwayat & Foto Kondisi Alat', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: 8, // Eksekusi pernyataan/properti program
                        vertical: 2, // Eksekusi pernyataan/properti program
                      ),
                      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                        color: TaniSewaColors.successContainer, // Pengaturan warna elemen
                        borderRadius: // Pembulatan sudut kotak
                            BorderRadius.circular(TaniSewaRadius.full), // Eksekusi pernyataan/properti program
                      ),
                      child: Text( // Tampilkan widget teks di layar
                        'Live', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          fontSize: 10, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onSuccessContainer, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                ConditionPhotoPair(tx: tx), // Eksekusi pernyataan/properti program
                if (tx.riwayatKondisi.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                  for (final log in tx.riwayatKondisi) // Perulangan untuk memproses setiap item dalam daftar
                    Padding( // Beri jarak ruang di sekeliling widget anak
                      padding: const EdgeInsets.symmetric(vertical: 3), // Pengaturan jarak isi di dalam elemen
                      child: Text( // Tampilkan widget teks di layar
                        '• ${log.statusKondisi}: ${log.catatan} (${log.waktu})', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          if (tx.status == TxStatus.menungguDenda) ...[ // Pengecekan kondisi percabangan
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm), // Eksekusi pernyataan/properti program
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              ),
              child: Text( // Tampilkan widget teks di layar
                'Anda memiliki tagihan denda keterlambatan sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}. Silakan bayar denda dan unggah bukti agar pesanan dapat diselesaikan.', // Format angka nominal menjadi format mata uang Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                ),
              ),
            ),
            TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
              icon: Icons.payments_outlined, // Ikon pendukung pada komponen
              label: // Teks label yang ditampilkan pada komponen
                  'Bayar Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // Format angka nominal menjadi format mata uang Rupiah
              onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // Navigasi berpindah ke halaman tujuan
              },
            ),
          ] else if (tx.status == TxStatus.verifikasiDenda) ...[ // Eksekusi pernyataan/properti program
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.warningContainer, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              ),
              child: Text( // Tampilkan widget teks di layar
                'Bukti pembayaran denda sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} sedang menunggu verifikasi Admin sebelum pesanan selesai.', // Format angka nominal menjadi format mata uang Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onWarningContainer, // Pengaturan warna elemen
                ),
              ),
            ),
          ] else if (tx.status == TxStatus.belumBayar || // Eksekusi pernyataan/properti program
              tx.status == TxStatus.ditolak) ...[ // Eksekusi pernyataan/properti program
            TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
              icon: Icons.payments_outlined, // Ikon pendukung pada komponen
              label: 'Bayar & Upload Bukti Sekarang', // Teks label yang ditampilkan pada komponen
              onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // Navigasi berpindah ke halaman tujuan
              },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
              icon: Icons.cancel_outlined, // Ikon pendukung pada komponen
              label: 'Batalkan Pesanan', // Teks label yang ditampilkan pada komponen
              textColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
              onTap: state.isBusy // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                  ? null // Eksekusi pernyataan/properti program
                  : () async { // Eksekusi pernyataan/properti program
                      final confirm = await showDialog<bool>( // Inisialisasi nilai confirm
                        context: context, // Eksekusi pernyataan/properti program
                        builder: (ctx) => AlertDialog( // Eksekusi pernyataan/properti program
                          backgroundColor: TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
                          title: const Text('Batalkan Pesanan?'), // Tampilkan widget teks di layar
                          content: Text( // Tampilkan widget teks di layar
                            'Pesanan #${tx.code} akan dibatalkan dan stok alat akan dikembalikan.', // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                          ),
                          actions: [ // Eksekusi pernyataan/properti program
                            TextButton( // Eksekusi pernyataan/properti program
                              onPressed: () => Navigator.pop(ctx, false), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                              child: const Text('Kembali'), // Tampilkan widget teks di layar
                            ),
                            FilledButton( // Eksekusi pernyataan/properti program
                              style: FilledButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
                                backgroundColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
                              ),
                              onPressed: () => Navigator.pop(ctx, true), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                              child: const Text('Ya, Batalkan'), // Tampilkan widget teks di layar
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) { // Pengecekan kondisi percabangan
                        try { // Blok eksekusi yang dijaga agar error bisa ditangani
                          await state.cancelTransaksi(tx.idTransaksi); // Tunggu proses asynchronous hingga selesai
                          if (!context.mounted) return; // Pengecekan kondisi percabangan
                          Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                        } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
                          if (!context.mounted) return; // Pengecekan kondisi percabangan
                          ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
                            SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
                          );
                        }
                      }
                    },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          ],
          TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
            icon: Icons.chat_outlined, // Ikon pendukung pada komponen
            label: 'Tanya Admin soal Pesanan Ini', // Teks label yang ditampilkan pada komponen
            onTap: () => Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
              context, // Eksekusi pernyataan/properti program
              TaniSewaRoutes.chat, // Eksekusi pernyataan/properti program
              arguments: // Eksekusi pernyataan/properti program
                  'Halo Admin, saya ingin menanyakan status Pesanan #${tx.code} (${tx.summaryTitle}).', // Eksekusi pernyataan/properti program
            ),
          ),
        ],
      ),
      bottomBar: TaniSewaPenyewaBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 2, // Eksekusi pernyataan/properti program
        cartCount: state.cartItemCount, // Eksekusi pernyataan/properti program
        onSelect: (idx) { // Eksekusi pernyataan/properti program
          if (idx == 0) { // Pengecekan kondisi percabangan
            Navigator.pushNamedAndRemoveUntil( // Navigasi berpindah ke halaman tujuan
              context, // Eksekusi pernyataan/properti program
              TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
              (_) => false, // Eksekusi pernyataan/properti program
            );
          } else if (idx == 1) { // Pengecekan kondisi percabangan
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // Pindah halaman dan ganti halaman saat ini dari riwayat
          } else if (idx == 2) { // Pengecekan kondisi percabangan
            Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
          }
        },
      ),
    );
  }
}

/// Real 2-Way Chat Konsultasi (`/chat`) backed by MySQL `pesan_chat`
/// with automatic 2-second real-time sync and unreplied badge per tenant!
/// Halaman chat konsultasi langsung antara Penyewa dan Admin.
