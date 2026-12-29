part of 'riwayat_chat_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Riwayat Sewa: pantau status pesanan & foto kondisi secara real-time.
// ============================================================================

class RiwayatScreen extends StatefulWidget { // halaman RiwayatScreen
  const RiwayatScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<RiwayatScreen> createState() => _RiwayatScreenState(); // jalankan perintah ini
}

class _RiwayatScreenState extends State<RiwayatScreen> { // pengatur tampilan untuk RiwayatScreen
  Timer? _liveTimer; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
      unawaited(state.refreshTransaksi()); // jalankan perintah ini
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

  void _onBottomNav(BuildContext context, int index) { // jalankan perintah ini
    if (index == 2) return; // cek kondisi sebelum lanjut
    if (index == 0) { // cek kondisi sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // pindah ke halaman baru dan tutup halaman ini
    } else if (index == 1) { // cek kondisi sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // pindah ke halaman baru dan tutup halaman ini
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final tenantName = state.currentUser?.name ?? 'Penyewa'; // siapkan variabel tenantName
    final txs = state.transactions; // siapkan variabel txs

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Riwayat Sewa', // judul utama
        subtitle: 'Transaksi milik $tenantName · Live', // judul utama
        actions: const [ // isi nilai untuk actions
          TaniSewaChatIconButton(tooltip: 'Chat Admin'), // isi nilai untuk TaniSewaChatIconButton(tooltip
          TaniSewaProfileIconButton(), // jalankan perintah ini
        ],
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: state.refreshTransaksi, // isi nilai untuk onRefresh
        child: txs.isEmpty // komponen tunggal di dalamnya
            ? ListView( // daftar yang bisa digeser naik-turun
                physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // atur jarak di dalam kotak
                children: [ // isi komponen di dalamnya
                  const SizedBox(height: 80), // siapkan variabel data
                  Icon( // gambar ikon
                    Icons.receipt_long_outlined, // jalankan perintah ini
                    size: 48, // isi nilai untuk size
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Belum ada transaksi penyewaan', // teks yang dikirim atau ditampilkan
                    textAlign: TextAlign.center, // isi nilai untuk textAlign
                    style: TaniSewaTextStyles.titleLg, // atur bentuk, ukuran, dan warna tulisan
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Pengajuan sewa dan foto kondisi alat dari Admin akan muncul secara real-time di halaman ini.', // teks yang dikirim atau ditampilkan
                    textAlign: TextAlign.center, // isi nilai untuk textAlign
                    style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                  ),
                ],
              )
            : ListView.separated( // daftar yang bisa digeser naik-turun
                physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
                padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                  horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                  vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
                ),
                itemCount: txs.length, // isi nilai untuk itemCount
                separatorBuilder: (_, _) => // isi nilai untuk separatorBuilder
                    const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                itemBuilder: (_, idx) => _RiwayatTransactionCard(tx: txs[idx]), // isi nilai untuk itemBuilder
              ),
      ),
      bottomBar: TaniSewaPenyewaBottomNav( // isi nilai untuk bottomBar
        currentIndex: 2, // isi nilai untuk currentIndex
        cartCount: state.cartItemCount, // isi nilai untuk cartCount
        onSelect: (idx) => _onBottomNav(context, idx), // isi nilai untuk onSelect
      ),
    );
  }
}

class _RiwayatTransactionCard extends StatelessWidget { // cetakan data _RiwayatTransactionCard
  final RentalTransaction tx; // siapkan variabel data

  const _RiwayatTransactionCard({required this.tx}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang

    // 1. Belum Bayar / Ditolak -> CTA Bayar / Unggah Bukti
    if (tx.status == TxStatus.belumBayar || tx.status == TxStatus.ditolak) { // cek kondisi sebelum lanjut
      return Container( // kirim hasil baliknya
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          color: TaniSewaColors.surfaceContainerLowest, // atur warna
          borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
          border: Border.all( // garis pinggir kotak
            color: tx.status == TxStatus.ditolak // atur warna
                ? TaniSewaColors.error // jalankan perintah ini
                : TaniSewaColors.primary, // isi nilai untuk 
          ),
        ),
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
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // rapikan format tanggalnya
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
                TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            const Divider(height: 1), // siapkan variabel data
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Text( // tulisan yang tampil di layar
                        'Total Tagihan', // teks yang dikirim atau ditampilkan
                        maxLines: 1, // isi nilai untuk maxLines
                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                        ),
                      ),
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(tx.totalAmount), // ubah angka jadi tulisan Rupiah
                        maxLines: 1, // isi nilai untuk maxLines
                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                        style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                  children: [ // isi komponen di dalamnya
                    TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      label: 'Detail', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      textColor: TaniSewaColors.onSurface, // isi nilai untuk textColor
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                        vertical: 8, // isi nilai untuk vertical
                      ),
                      onTap: () { // aksi saat tombol ditekan atau diubah
                        state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                        Navigator.pushNamed( // buka halaman berikutnya
                          context, // jalankan perintah ini
                          TaniSewaRoutes.riwayatDetail, // jalankan perintah ini
                        );
                      },
                    ),
                    const SizedBox(width: 6), // siapkan variabel data
                    TaniSewaPrimaryButton( // tombol utama warna coklat bata
                      icon: Icons.payments_outlined, // ikon pendukung
                      label: tx.status == TxStatus.ditolak // tulisan pada tombol/label
                          ? 'Unggah Ulang' // jalankan perintah ini
                          : 'Bayar', // isi nilai untuk 
                      expand: false, // isi nilai untuk expand
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                        vertical: 8, // isi nilai untuk vertical
                      ),
                      onTap: () { // aksi saat tombol ditekan atau diubah
                        state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                        Navigator.pushNamed( // buka halaman berikutnya
                          context, // jalankan perintah ini
                          TaniSewaRoutes.pembayaran, // jalankan perintah ini
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. Menunggu Verifikasi Admin (Sewa Awal atau Denda)
    if (tx.status == TxStatus.menungguVerifikasi || // cek kondisi sebelum lanjut
        tx.status == TxStatus.verifikasiDenda) { // jalankan perintah ini
      final isDenda = tx.status == TxStatus.verifikasiDenda; // siapkan variabel isDenda
      return Container( // kirim hasil baliknya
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
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // rapikan format tanggalnya
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
                TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Text( // tulisan yang tampil di layar
              isDenda // jalankan perintah ini
                  ? 'Bukti pembayaran denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} via ${tx.paymentMethod}) sedang diperiksa oleh Admin sebelum pesanan selesai.' // ubah angka jadi tulisan Rupiah
                  : 'Bukti pembayaran (${tx.paymentMethod}) sedang diperiksa oleh Admin. Halaman ini akan terbarui otomatis saat disetujui.', // isi nilai untuk 
              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                color: TaniSewaColors.onSurfaceVariant, // atur warna
                fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
              label: 'Lihat Detail Pesanan', // tulisan pada tombol/label
              trailingIcon: Icons.chevron_right_rounded, // isi nilai untuk trailingIcon
              onTap: () { // aksi saat tombol ditekan atau diubah
                state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // buka halaman berikutnya
              },
            ),
          ],
        ),
      );
    }

    // 2b. Menunggu Pembayaran Denda Keterlambatan
    if (tx.status == TxStatus.menungguDenda) { // cek apakah transaksi ini kena denda
      return Container( // kirim hasil baliknya
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          color: TaniSewaColors.surfaceContainerLowest, // atur warna
          borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
          border: Border.all(color: TaniSewaColors.error), // atur warna
        ),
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
                      Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                      const SizedBox(height: 2), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // rapikan format tanggalnya
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
                TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Container( // kotak pembungkus tampilan
              width: double.infinity, // atur ukuran lebar atau tinggi
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.errorContainer, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
              ),
              child: Text( // tulisan yang tampil di layar
                'Pengembalian terlambat. Selesaikan biaya denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} agar status pesanan dapat menjadi Selesai.', // ubah angka jadi tulisan Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onErrorContainer, // atur warna
                ),
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                  label: 'Detail', // tulisan pada tombol/label
                  expand: false, // isi nilai untuk expand
                  textColor: TaniSewaColors.onSurface, // isi nilai untuk textColor
                  padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                    horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                    vertical: 8, // isi nilai untuk vertical
                  ),
                  onTap: () { // aksi saat tombol ditekan atau diubah
                    state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                    Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // buka halaman berikutnya
                  },
                ),
                const SizedBox(width: 8), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                    icon: Icons.payments_outlined, // ikon pendukung
                    label: // tulisan pada tombol/label
                        'Bayar Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}', // ubah angka jadi tulisan Rupiah
                    padding: const EdgeInsets.symmetric(vertical: 8), // atur jarak di dalam kotak
                    onTap: () { // aksi saat tombol ditekan atau diubah
                      state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                      Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // buka halaman berikutnya
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 3. Active or Completed (`dipesan`, `disewa`, `dikembalikan`)
    return Container( // kirim hasil baliknya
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
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              Expanded( // isi sisa ruang yang masih kosong
                child: Column( // susun ke bawah (atas ke bawah)
                  crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                    const SizedBox(height: 2), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // rapikan format tanggalnya
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
              ),
              TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
            ],
          ),
          if (tx.isOverdue || tx.dendaNominal > 0) ...[ // cek apakah transaksi ini kena denda
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Container( // kotak pembungkus tampilan
              width: double.infinity, // atur ukuran lebar atau tinggi
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.errorContainer, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
              ),
              child: Text( // tulisan yang tampil di layar
                tx.isOverdue // jalankan perintah ini
                    ? 'Terlambat ${tx.overdueDays} hari · Estimasi denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}' // ubah angka jadi tulisan Rupiah
                    : 'Biaya Denda Keterlambatan: ${TaniSewaFormatters.rupiah(tx.dendaNominal)} (Lunas)', // ubah angka jadi tulisan Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: TaniSewaColors.onErrorContainer, // atur warna
                ),
              ),
            ),
          ],
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
          TaniSewaStatusStepper(status: tx.status), // garis tahapan status sewa
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
          ConditionPhotoPair(tx: tx), // isi nilai untuk ConditionPhotoPair(tx
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
          TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
            label: 'Lihat Detail Pesanan', // tulisan pada tombol/label
            trailingIcon: Icons.chevron_right_rounded, // isi nilai untuk trailingIcon
            onTap: () { // aksi saat tombol ditekan atau diubah
              state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
              Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // buka halaman berikutnya
            },
          ),
        ],
      ),
    );
  }
}

