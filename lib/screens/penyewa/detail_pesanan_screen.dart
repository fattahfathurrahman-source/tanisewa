part of 'riwayat_chat_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Detail Pesanan Penyewa: rincian biaya, denda keterlambatan & foto kondisi.
// ============================================================================

class DetailPesananScreen extends StatefulWidget { // halaman DetailPesananScreen
  const DetailPesananScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<DetailPesananScreen> createState() => _DetailPesananScreenState(); // jalankan perintah ini
}

class _DetailPesananScreenState extends State<DetailPesananScreen> { // pengatur tampilan untuk DetailPesananScreen
  Timer? _liveTimer; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
      if (state.enableRealtimePolling) { // cek kondisi sebelum lanjut
        _liveTimer = Timer.periodic(const Duration(seconds: 2), (_) { // isi nilai untuk _liveTimer = Timer.periodic(const Duration(seconds
          if (mounted) { // cek kondisi sebelum lanjut
            unawaited(TaniSewaScope.of(context).refreshTransaksi()); // jalankan perintah ini
          }
        });
      }
    });
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _liveTimer?.cancel(); // jalankan perintah ini
    super.dispose(); // jalankan pembersihan halaman
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final tx = state.findTransaction(state.selectedTransactionId); // cari data transaksi yang dipilih
    if (tx == null) { // cek kalau datanya belum ada
      return const Scaffold( // tampilkan kerangka dasar halaman
        body: Center(child: Text('Pesanan tidak ditemukan')), // tulisan yang tampil di layar
      );
    }

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Detail Pesanan', // judul utama
        subtitle: '#${tx.code}', // judul utama
        monoSubtitle: true, // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // label kecil penanda status
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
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
                  'Status Penyewaan (Real-Time)', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TaniSewaStatusStepper(status: tx.status), // garis tahapan status sewa
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Rented Item Summary (`detail_transaksi`)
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
                  'Alat yang Disewa', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                for (int i = 0; i < tx.items.length; i++) ...[ // ulang untuk semua data di daftar
                  if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // cek kondisi sebelum lanjut
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                        source: tx.items[i].imageSource, // isi nilai untuk source
                        width: 64, // atur ukuran lebar atau tinggi
                        height: 64, // atur ukuran lebar atau tinggi
                        borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
                        showBorder: true, // isi nilai untuk showBorder
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Column( // susun ke bawah (atas ke bawah)
                          crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                          children: [ // isi komponen di dalamnya
                            Text( // tulisan yang tampil di layar
                              tx.items[i].name, // jalankan perintah ini
                              style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                            ),
                            const SizedBox(height: 2), // siapkan variabel data
                            Text( // tulisan yang tampil di layar
                              '${tx.items[i].quantity} unit · ${tx.durationDays} hari (${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)})', // rapikan format tanggalnya
                              style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.onSurfaceVariant, // atur warna
                                fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        'Harga Sewa (${tx.durationDays} hari)', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // ubah angka jadi tulisan Rupiah
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Metode Bayar', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Flexible( // biar teksnya gak kepotong di layar
                      child: Text( // tulisan yang tampil di layar
                        '${tx.paymentMethod} · ${tx.status.badgeLabel}', // teks yang dikirim atau ditampilkan
                        textAlign: TextAlign.right, // isi nilai untuk textAlign
                        style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                  ],
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                    icon: Icons.receipt_long_outlined, // ikon pendukung
                    label: 'Lihat Foto Bukti Pembayaran', // tulisan pada tombol/label
                    textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Pembayaran #${tx.code}', // judul utama
                      imageSource: tx.buktiBayar!, // isi nilai untuk imageSource
                      caption: 'Metode: ${tx.paymentMethod}', // isi nilai untuk caption
                    ),
                  ),
                ],
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                    icon: Icons.receipt_long_outlined, // ikon pendukung
                    label: 'Lihat Foto Bukti Pembayaran Denda', // tulisan pada tombol/label
                    textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Pembayaran Denda #${tx.code}', // judul utama
                      imageSource: tx.buktiDenda!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          'Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        tx.status.isPaidAndVerified // jalankan perintah ini
                            ? 'Biaya Sewa (Lunas)' // jalankan perintah ini
                            : 'Total Tagihan Sewa', // isi nilai untuk 
                        style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // ubah angka jadi tulisan Rupiah
                      style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.primary, // atur warna
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
                if (tx.hasLatePenalty) ...[ // cek apakah transaksi ini kena denda
                  const SizedBox(height: 6), // siapkan variabel data
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Text( // tulisan yang tampil di layar
                          tx.dendaNominal > 0 // jalankan perintah ini
                              ? 'Biaya Denda Keterlambatan' // jalankan perintah ini
                              : 'Estimasi Denda (${tx.overdueDays} Hari)', // isi nilai untuk 
                          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.error, // atur warna
                            fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee), // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.error, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6), // siapkan variabel data
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Text( // tulisan yang tampil di layar
                          'Total Keseluruhan (Sewa + Denda)', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                        ),
                      ),
                      const SizedBox(width: 8), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah( // ubah angka jadi tulisan Rupiah
                          tx.totalAmount + tx.effectiveLateFee, // jalankan perintah ini
                        ),
                        style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Data Penyewa & Lokasi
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
                  'Data Penyewa & Lokasi', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Nama Penyewa', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Text(tx.tenantName, style: TaniSewaTextStyles.bodyMd), // tulisan yang tampil di layar
                  ],
                ),
                const SizedBox(height: 4), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Nomor HP', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Text( // tulisan yang tampil di layar
                      tx.tenantPhone, // jalankan perintah ini
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Alamat Lahan / Pengiriman', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                    fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                  ),
                ),
                const SizedBox(height: 2), // siapkan variabel data
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd), // tulisan yang tampil di layar
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Foto Kondisi Alat (`riwayat_kondisi`)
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
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        'Riwayat & Foto Kondisi Alat', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    Container( // kotak pembungkus tampilan
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: 8, // isi nilai untuk horizontal
                        vertical: 2, // isi nilai untuk vertical
                      ),
                      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                        color: TaniSewaColors.successContainer, // atur warna
                        borderRadius: // bikin sudut kotak agak melengkung
                            BorderRadius.circular(TaniSewaRadius.full), // jalankan perintah ini
                      ),
                      child: Text( // tulisan yang tampil di layar
                        'Live', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          fontSize: 10, // isi nilai untuk fontSize
                          color: TaniSewaColors.onSuccessContainer, // atur warna
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                ConditionPhotoPair(tx: tx), // isi nilai untuk ConditionPhotoPair(tx
                if (tx.riwayatKondisi.isNotEmpty) ...[ // cek kondisi sebelum lanjut
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                  for (final log in tx.riwayatKondisi) // ulang untuk semua data di daftar
                    Padding( // beri jarak di sekeliling isi
                      padding: const EdgeInsets.symmetric(vertical: 3), // atur jarak di dalam kotak
                      child: Text( // tulisan yang tampil di layar
                        '• ${log.statusKondisi}: ${log.catatan} (${log.waktu})', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          if (tx.status == TxStatus.menungguDenda) ...[ // cek apakah transaksi ini kena denda
            Container( // kotak pembungkus tampilan
              width: double.infinity, // atur ukuran lebar atau tinggi
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm), // isi nilai untuk margin
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.errorContainer, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              ),
              child: Text( // tulisan yang tampil di layar
                'Anda memiliki tagihan denda keterlambatan sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}. Silakan bayar denda dan unggah bukti agar pesanan dapat diselesaikan.', // ubah angka jadi tulisan Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onErrorContainer, // atur warna
                ),
              ),
            ),
            TaniSewaPrimaryButton( // tombol utama warna coklat bata
              icon: Icons.payments_outlined, // ikon pendukung
              label: // tulisan pada tombol/label
                  'Bayar Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // ubah angka jadi tulisan Rupiah
              onTap: () { // aksi saat tombol ditekan atau diubah
                state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // buka halaman berikutnya
              },
            ),
          ] else if (tx.status == TxStatus.verifikasiDenda) ...[ // jalankan perintah ini
            Container( // kotak pembungkus tampilan
              width: double.infinity, // atur ukuran lebar atau tinggi
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.warningContainer, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              ),
              child: Text( // tulisan yang tampil di layar
                'Bukti pembayaran denda sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} sedang menunggu verifikasi Admin sebelum pesanan selesai.', // ubah angka jadi tulisan Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onWarningContainer, // atur warna
                ),
              ),
            ),
          ] else if (tx.status == TxStatus.belumBayar || // jalankan perintah ini
              tx.status == TxStatus.ditolak) ...[ // jalankan perintah ini
            TaniSewaPrimaryButton( // tombol utama warna coklat bata
              icon: Icons.payments_outlined, // ikon pendukung
              label: 'Bayar & Upload Bukti Sekarang', // tulisan pada tombol/label
              onTap: () { // aksi saat tombol ditekan atau diubah
                state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // buka halaman berikutnya
              },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
              icon: Icons.cancel_outlined, // ikon pendukung
              label: 'Batalkan Pesanan', // tulisan pada tombol/label
              textColor: TaniSewaColors.error, // isi nilai untuk textColor
              onTap: state.isBusy // aksi saat tombol ditekan atau diubah
                  ? null // jalankan perintah ini
                  : () async { // isi nilai untuk 
                      final confirm = await showDialog<bool>( // siapkan variabel confirm
                        context: context, // isi nilai untuk context
                        builder: (ctx) => AlertDialog( // isi nilai untuk builder
                          backgroundColor: TaniSewaColors.surfaceContainerLowest, // isi nilai untuk backgroundColor
                          title: const Text('Batalkan Pesanan?'), // tulisan yang tampil di layar
                          content: Text( // tulisan yang tampil di layar
                            'Pesanan #${tx.code} akan dibatalkan dan stok alat akan dikembalikan.', // teks yang dikirim atau ditampilkan
                            style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                          ),
                          actions: [ // isi nilai untuk actions
                            TextButton( // jalankan perintah ini
                              onPressed: () => Navigator.pop(ctx, false), // tutup halaman ini dan kembali
                              child: const Text('Kembali'), // tulisan yang tampil di layar
                            ),
                            FilledButton( // jalankan perintah ini
                              style: FilledButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
                                backgroundColor: TaniSewaColors.error, // isi nilai untuk backgroundColor
                              ),
                              onPressed: () => Navigator.pop(ctx, true), // tutup halaman ini dan kembali
                              child: const Text('Ya, Batalkan'), // tulisan yang tampil di layar
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) { // cek kondisi sebelum lanjut
                        try { // coba jalankan proses berikut
                          await state.cancelTransaksi(tx.idTransaksi); // tunggu sampai prosesnya selesai
                          if (!context.mounted) return; // cek kondisi sebelum lanjut
                          Navigator.pop(context); // tutup halaman ini dan kembali
                        } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
                          if (!context.mounted) return; // cek kondisi sebelum lanjut
                          ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
                            SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
                          );
                        }
                      }
                    },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
          ],
          TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
            icon: Icons.chat_outlined, // ikon pendukung
            label: 'Tanya Admin soal Pesanan Ini', // tulisan pada tombol/label
            onTap: () => Navigator.pushNamed( // buka halaman berikutnya
              context, // jalankan perintah ini
              TaniSewaRoutes.chat, // jalankan perintah ini
              arguments: // isi nilai untuk arguments
                  'Halo Admin, saya ingin menanyakan status Pesanan #${tx.code} (${tx.summaryTitle}).', // teks yang dikirim atau ditampilkan
            ),
          ),
        ],
      ),
      bottomBar: TaniSewaPenyewaBottomNav( // isi nilai untuk bottomBar
        currentIndex: 2, // isi nilai untuk currentIndex
        cartCount: state.cartItemCount, // isi nilai untuk cartCount
        onSelect: (idx) { // isi nilai untuk onSelect
          if (idx == 0) { // cek kondisi sebelum lanjut
            Navigator.pushNamedAndRemoveUntil( // buka halaman berikutnya
              context, // jalankan perintah ini
              TaniSewaRoutes.katalog, // jalankan perintah ini
              (_) => false, // jalankan perintah ini
            );
          } else if (idx == 1) { // cek kondisi sebelum lanjut
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // pindah ke halaman baru dan tutup halaman ini
          } else if (idx == 2) { // cek kondisi sebelum lanjut
            Navigator.pop(context); // tutup halaman ini dan kembali
          }
        },
      ),
    );
  }
}

/// Real 2-Way Chat Konsultasi (`/chat`) backed by MySQL `pesan_chat`
/// with automatic 2-second real-time sync and unreplied badge per tenant!
/// Halaman chat konsultasi langsung antara Penyewa dan Admin.
