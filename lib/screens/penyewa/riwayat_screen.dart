part of 'riwayat_chat_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Riwayat Sewa: pantau status pesanan & foto kondisi secara real-time.
// ============================================================================

class RiwayatScreen extends StatefulWidget { // Definisi class RiwayatScreen
  const RiwayatScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<RiwayatScreen> createState() => _RiwayatScreenState(); // Eksekusi pernyataan/properti program
}

class _RiwayatScreenState extends State<RiwayatScreen> { // Definisi class _RiwayatScreenState
  Timer? _liveTimer; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
      if (!mounted) return; // Pengecekan kondisi percabangan
      final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
      unawaited(state.refreshTransaksi()); // Eksekusi pernyataan/properti program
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

  void _onBottomNav(BuildContext context, int index) { // Eksekusi pernyataan/properti program
    if (index == 2) return; // Pengecekan kondisi percabangan
    if (index == 0) { // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // Pindah halaman dan ganti halaman saat ini dari riwayat
    } else if (index == 1) { // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // Pindah halaman dan ganti halaman saat ini dari riwayat
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final tenantName = state.currentUser?.name ?? 'Penyewa'; // Inisialisasi nilai tenantName
    final txs = state.transactions; // Inisialisasi nilai txs

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Riwayat Sewa', // Judul utama yang ditampilkan
        subtitle: 'Transaksi milik $tenantName · Live', // Judul utama yang ditampilkan
        actions: const [ // Eksekusi pernyataan/properti program
          TaniSewaChatIconButton(tooltip: 'Chat Admin'), // Eksekusi pernyataan/properti program
          TaniSewaProfileIconButton(), // Eksekusi pernyataan/properti program
        ],
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: state.refreshTransaksi, // Eksekusi pernyataan/properti program
        child: txs.isEmpty // Widget anak di dalam pembungkus ini
            ? ListView( // Daftar konten yang dapat digulir (scroll)
                physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // Pengaturan jarak isi di dalam elemen
                children: [ // Daftar widget anak di dalam tata letak ini
                  const SizedBox(height: 80), // Inisialisasi nilai variabel
                  Icon( // Tampilkan ikon Material di layar
                    Icons.receipt_long_outlined, // Eksekusi pernyataan/properti program
                    size: 48, // Eksekusi pernyataan/properti program
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Belum ada transaksi penyewaan', // Eksekusi pernyataan/properti program
                    textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.titleLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Pengajuan sewa dan foto kondisi alat dari Admin akan muncul secara real-time di halaman ini.', // Eksekusi pernyataan/properti program
                    textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                  ),
                ],
              )
            : ListView.separated( // Daftar konten yang dapat digulir (scroll)
                physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
                padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                  horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                  vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                ),
                itemCount: txs.length, // Eksekusi pernyataan/properti program
                separatorBuilder: (_, _) => // Eksekusi pernyataan/properti program
                    const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                itemBuilder: (_, idx) => _RiwayatTransactionCard(tx: txs[idx]), // Eksekusi pernyataan/properti program
              ),
      ),
      bottomBar: TaniSewaPenyewaBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 2, // Eksekusi pernyataan/properti program
        cartCount: state.cartItemCount, // Eksekusi pernyataan/properti program
        onSelect: (idx) => _onBottomNav(context, idx), // Eksekusi pernyataan/properti program
      ),
    );
  }
}

class _RiwayatTransactionCard extends StatelessWidget { // Definisi class _RiwayatTransactionCard
  final RentalTransaction tx; // Inisialisasi nilai variabel

  const _RiwayatTransactionCard({required this.tx}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState

    // 1. Belum Bayar / Ditolak -> CTA Bayar / Unggah Bukti
    if (tx.status == TxStatus.belumBayar || tx.status == TxStatus.ditolak) { // Pengecekan kondisi percabangan
      return Container( // Kembalikan hasil widget/nilai dari fungsi ini
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
          borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
          border: Border.all( // Garis tepi pembungkus
            color: tx.status == TxStatus.ditolak // Pengaturan warna elemen
                ? TaniSewaColors.error // Eksekusi pernyataan/properti program
                : TaniSewaColors.primary, // Eksekusi pernyataan/properti program
          ),
        ),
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
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // Format tanggal/waktu ke format Indonesia
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            const Divider(height: 1), // Inisialisasi nilai variabel
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Text( // Tampilkan widget teks di layar
                        'Total Tagihan', // Eksekusi pernyataan/properti program
                        maxLines: 1, // Eksekusi pernyataan/properti program
                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                        ),
                      ),
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(tx.totalAmount), // Format angka nominal menjadi format mata uang Rupiah
                        maxLines: 1, // Eksekusi pernyataan/properti program
                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                  children: [ // Daftar widget anak di dalam tata letak ini
                    TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      label: 'Detail', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      textColor: TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                        vertical: 8, // Eksekusi pernyataan/properti program
                      ),
                      onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                        Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                          context, // Eksekusi pernyataan/properti program
                          TaniSewaRoutes.riwayatDetail, // Eksekusi pernyataan/properti program
                        );
                      },
                    ),
                    const SizedBox(width: 6), // Inisialisasi nilai variabel
                    TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                      icon: Icons.payments_outlined, // Ikon pendukung pada komponen
                      label: tx.status == TxStatus.ditolak // Teks label yang ditampilkan pada komponen
                          ? 'Unggah Ulang' // Eksekusi pernyataan/properti program
                          : 'Bayar', // Eksekusi pernyataan/properti program
                      expand: false, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                        vertical: 8, // Eksekusi pernyataan/properti program
                      ),
                      onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                        Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                          context, // Eksekusi pernyataan/properti program
                          TaniSewaRoutes.pembayaran, // Eksekusi pernyataan/properti program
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
    if (tx.status == TxStatus.menungguVerifikasi || // Pengecekan kondisi percabangan
        tx.status == TxStatus.verifikasiDenda) { // Eksekusi pernyataan/properti program
      final isDenda = tx.status == TxStatus.verifikasiDenda; // Inisialisasi nilai isDenda
      return Container( // Kembalikan hasil widget/nilai dari fungsi ini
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
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // Format tanggal/waktu ke format Indonesia
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Text( // Tampilkan widget teks di layar
              isDenda // Eksekusi pernyataan/properti program
                  ? 'Bukti pembayaran denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} via ${tx.paymentMethod}) sedang diperiksa oleh Admin sebelum pesanan selesai.' // Format angka nominal menjadi format mata uang Rupiah
                  : 'Bukti pembayaran (${tx.paymentMethod}) sedang diperiksa oleh Admin. Halaman ini akan terbarui otomatis saat disetujui.', // Eksekusi pernyataan/properti program
              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
              label: 'Lihat Detail Pesanan', // Teks label yang ditampilkan pada komponen
              trailingIcon: Icons.chevron_right_rounded, // Eksekusi pernyataan/properti program
              onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // Navigasi berpindah ke halaman tujuan
              },
            ),
          ],
        ),
      );
    }

    // 2b. Menunggu Pembayaran Denda Keterlambatan
    if (tx.status == TxStatus.menungguDenda) { // Pengecekan kondisi percabangan
      return Container( // Kembalikan hasil widget/nilai dari fungsi ini
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
          borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
          border: Border.all(color: TaniSewaColors.error), // Pengaturan warna elemen
        ),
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
                      Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                      const SizedBox(height: 2), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // Format tanggal/waktu ke format Indonesia
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
              ),
              child: Text( // Tampilkan widget teks di layar
                'Pengembalian terlambat. Selesaikan biaya denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} agar status pesanan dapat menjadi Selesai.', // Format angka nominal menjadi format mata uang Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                ),
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                  label: 'Detail', // Teks label yang ditampilkan pada komponen
                  expand: false, // Eksekusi pernyataan/properti program
                  textColor: TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                  padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                    horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                    vertical: 8, // Eksekusi pernyataan/properti program
                  ),
                  onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                    Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // Navigasi berpindah ke halaman tujuan
                  },
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                    icon: Icons.payments_outlined, // Ikon pendukung pada komponen
                    label: // Teks label yang ditampilkan pada komponen
                        'Bayar Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}', // Format angka nominal menjadi format mata uang Rupiah
                    padding: const EdgeInsets.symmetric(vertical: 8), // Pengaturan jarak isi di dalam elemen
                    onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                      Navigator.pushNamed(context, TaniSewaRoutes.pembayaran); // Navigasi berpindah ke halaman tujuan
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
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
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
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                  crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                    const SizedBox(height: 2), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}', // Format tanggal/waktu ke format Indonesia
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
              ),
              TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
            ],
          ),
          if (tx.isOverdue || tx.dendaNominal > 0) ...[ // Pengecekan kondisi percabangan
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.errorContainer, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
              ),
              child: Text( // Tampilkan widget teks di layar
                tx.isOverdue // Eksekusi pernyataan/properti program
                    ? 'Terlambat ${tx.overdueDays} hari · Estimasi denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}' // Format angka nominal menjadi format mata uang Rupiah
                    : 'Biaya Denda Keterlambatan: ${TaniSewaFormatters.rupiah(tx.dendaNominal)} (Lunas)', // Format angka nominal menjadi format mata uang Rupiah
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: TaniSewaColors.onErrorContainer, // Pengaturan warna elemen
                ),
              ),
            ),
          ],
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
          TaniSewaStatusStepper(status: tx.status), // Indikator langkah progres status sewa (dipesan -> disewa -> dikembalikan)
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
          ConditionPhotoPair(tx: tx), // Eksekusi pernyataan/properti program
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
          TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
            label: 'Lihat Detail Pesanan', // Teks label yang ditampilkan pada komponen
            trailingIcon: Icons.chevron_right_rounded, // Eksekusi pernyataan/properti program
            onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
              state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
              Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail); // Navigasi berpindah ke halaman tujuan
            },
          ),
        ],
      ),
    );
  }
}

