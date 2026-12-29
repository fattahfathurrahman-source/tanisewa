part of 'admin_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Detail Transaksi Admin: cek bukti bayar, denda & tombol verifikasi.
// ============================================================================

class AdminDetailTransaksiScreen extends StatefulWidget { // halaman AdminDetailTransaksiScreen
  const AdminDetailTransaksiScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<AdminDetailTransaksiScreen> createState() => // jalankan perintah ini
      _AdminDetailTransaksiScreenState(); // jalankan perintah ini
}

class _AdminDetailTransaksiScreenState // pengatur tampilan untuk AdminDetailTransaksiScreen
    extends State<AdminDetailTransaksiScreen> { // jalankan perintah ini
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

  /// Memproses keputusan Admin (Setujui / Tolak) untuk pembayaran sewa atau denda.
  Future<void> _decidePayment( // proses yang menunggu hasil dari server atau perangkat
    TaniSewaState state, // jalankan perintah ini
    RentalTransaction tx, { // jalankan perintah ini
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
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar( // jalankan perintah ini
          content: Text( // tulisan yang tampil di layar
            isPenalty // jalankan perintah ini
                ? (setujui // jalankan perintah ini
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.' // jalankan perintah ini
                    : 'Bukti denda #${tx.code} ditolak.') // isi nilai untuk 
                : (setujui // isi nilai untuk 
                    ? 'Pembayaran #${tx.code} berhasil disetujui ("dipesan").' // jalankan perintah ini
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'), // isi nilai untuk 
          ),
        ),
      );
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
      );
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final tx = state.findTransaction(state.selectedTransactionId); // cari data transaksi yang dipilih
    if (tx == null) { // cek kalau datanya belum ada
      return const Scaffold( // tampilkan kerangka dasar halaman
        body: Center(child: Text('Detail transaksi tidak ditemukan')), // tulisan yang tampil di layar
      );
    }

    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi; // siapkan variabel isPaymentReview
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda; // siapkan variabel isPenaltyReview
    final isConditionStage = // siapkan variabel isConditionStage
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa; // jalankan perintah ini

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Detail Transaksi', // judul utama
        subtitle: '#${tx.code} · ${tx.tenantName}', // judul utama
        monoSubtitle: false, // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // label kecil penanda status
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
          // 1. Tahapan Status Penyewaan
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
                        'Tahapan Penyewaan', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    if (tx.createdAt != null && tx.createdAt!.isNotEmpty) // cek kalau datanya sudah ada
                      Text( // tulisan yang tampil di layar
                        tx.createdAt!, // jalankan perintah ini
                        style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          fontSize: 11, // isi nilai untuk fontSize
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TaniSewaStatusStepper(status: tx.status), // garis tahapan status sewa
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.error, // atur warna
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  GestureDetector( // jalankan perintah ini
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Denda #${tx.code}', // judul utama
                      imageSource: tx.buktiDenda!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                    child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                      source: tx.buktiDenda!, // isi nilai untuk source
                      width: double.infinity, // atur ukuran lebar atau tinggi
                      height: 180, // atur ukuran lebar atau tinggi
                      borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                      showBorder: true, // isi nilai untuk showBorder
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // 2. Data Penyewa & Lokasi Pengiriman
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
                        'Informasi Penyewa & Lahan', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      icon: Icons.chat_outlined, // ikon pendukung
                      label: 'Chat Penyewa', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                        vertical: 6, // isi nilai untuk vertical
                      ),
                      onTap: () { // aksi saat tombol ditekan atau diubah
                        state.selectedChatPartnerId = tx.idUser; // jalankan perintah ini
                        Navigator.pushNamed( // buka halaman berikutnya
                          context, // jalankan perintah ini
                          TaniSewaRoutes.chat, // jalankan perintah ini
                          arguments: tx.idUser, // isi nilai untuk arguments
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _DetailInfoRow(label: 'Nama Penyewa', value: tx.tenantName), // susun ke samping (kiri ke kanan)
                if (tx.tenantEmail.isNotEmpty) ...[ // cek kondisi sebelum lanjut
                  const SizedBox(height: 4), // siapkan variabel data
                  _DetailInfoRow(label: 'Email Akun', value: tx.tenantEmail), // susun ke samping (kiri ke kanan)
                ],
                const SizedBox(height: 4), // siapkan variabel data
                _DetailInfoRow(label: 'Nomor HP', value: tx.tenantPhone), // susun ke samping (kiri ke kanan)
                const SizedBox(height: 4), // siapkan variabel data
                _DetailInfoRow( // susun ke samping (kiri ke kanan)
                  label: 'Jadwal Sewa', // tulisan pada tombol/label
                  value: // isi nilai untuk value
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} (${tx.durationDays} Hari)', // rapikan format tanggalnya
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Alamat Pengiriman / Lokasi Lahan', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                    fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                  ),
                ),
                const SizedBox(height: 2), // siapkan variabel data
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd), // tulisan yang tampil di layar
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.error, // atur warna
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  GestureDetector( // jalankan perintah ini
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Denda #${tx.code}', // judul utama
                      imageSource: tx.buktiDenda!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                    child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                      source: tx.buktiDenda!, // isi nilai untuk source
                      width: double.infinity, // atur ukuran lebar atau tinggi
                      height: 180, // atur ukuran lebar atau tinggi
                      borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                      showBorder: true, // isi nilai untuk showBorder
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // 3. Rincian Item yang Disewa (`detail_transaksi`)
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
                  'Rincian Item Disewa (${tx.items.length})', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                for (int i = 0; i < tx.items.length; i++) ...[ // ulang untuk semua data di daftar
                  if (i > 0) ...[ // cek kondisi sebelum lanjut
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    const Divider(height: 1), // siapkan variabel data
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  ],
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                        source: tx.items[i].imageSource, // isi nilai untuk source
                        width: 60, // atur ukuran lebar atau tinggi
                        height: 60, // atur ukuran lebar atau tinggi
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
                              '${tx.items[i].quantity} unit × ${TaniSewaFormatters.rupiah(tx.items[i].pricePerDay)}/hr × ${tx.durationDays} hari', // ubah angka jadi tulisan Rupiah
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.onSurfaceVariant, // atur warna
                                fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                                fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(tx.items[i].subtotal), // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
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
                        'Total Nilai Sewa', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // ubah angka jadi tulisan Rupiah
                      style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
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
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.error, // atur warna
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  GestureDetector( // jalankan perintah ini
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Denda #${tx.code}', // judul utama
                      imageSource: tx.buktiDenda!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                    child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                      source: tx.buktiDenda!, // isi nilai untuk source
                      width: double.infinity, // atur ukuran lebar atau tinggi
                      height: 180, // atur ukuran lebar atau tinggi
                      borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                      showBorder: true, // isi nilai untuk showBorder
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // 4. Pembayaran & Bukti Transfer (`metode_bayar`, `bukti_bayar`)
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
                  'Pembayaran & Bukti Transfer', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _DetailInfoRow(label: 'Metode Bayar', value: tx.paymentMethod), // susun ke samping (kiri ke kanan)
                const SizedBox(height: 4), // siapkan variabel data
                _DetailInfoRow( // susun ke samping (kiri ke kanan)
                  label: 'Waktu Unggah Bukti', // tulisan pada tombol/label
                  value: tx.waktuBayar ?? 'Belum diunggah', // isi nilai untuk value
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) // cek kalau datanya sudah ada
                  GestureDetector( // jalankan perintah ini
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Pembayaran #${tx.code}', // judul utama
                      imageSource: tx.buktiBayar!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.stretch, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                          source: tx.buktiBayar!, // isi nilai untuk source
                          width: double.infinity, // atur ukuran lebar atau tinggi
                          height: 180, // atur ukuran lebar atau tinggi
                          borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                          showBorder: true, // isi nilai untuk showBorder
                        ),
                        const SizedBox(height: 6), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          'Ketuk foto bukti bayar untuk memperbesar', // teks yang dikirim atau ditampilkan
                          textAlign: TextAlign.center, // isi nilai untuk textAlign
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.primary, // atur warna
                          ),
                        ),
                      ],
                    ),
                  )
                else // jalankan perintah ini
                  Container( // kotak pembungkus tampilan
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.surfaceContainerLow, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                    ),
                    child: Text( // tulisan yang tampil di layar
                      'Penyewa belum mengunggah foto bukti pembayaran.', // teks yang dikirim atau ditampilkan
                      textAlign: TextAlign.center, // isi nilai untuk textAlign
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                  ),
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Text( // tulisan yang tampil di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // ubah angka jadi tulisan Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.error, // atur warna
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  GestureDetector( // jalankan perintah ini
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Denda #${tx.code}', // judul utama
                      imageSource: tx.buktiDenda!, // isi nilai untuk imageSource
                      caption: // isi nilai untuk caption
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // ubah angka jadi tulisan Rupiah
                    ),
                    child: TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                      source: tx.buktiDenda!, // isi nilai untuk source
                      width: double.infinity, // atur ukuran lebar atau tinggi
                      height: 180, // atur ukuran lebar atau tinggi
                      borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                      showBorder: true, // isi nilai untuk showBorder
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // 5. Riwayat & Foto Kondisi Alat (`riwayat_kondisi`)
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
                  'Riwayat & Foto Kondisi Alat', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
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
        ],
      ),
      bottomBar: (isPaymentReview || isPenaltyReview) // isi nilai untuk bottomBar
          ? Container( // kotak pembungkus tampilan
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
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                      icon: Icons.close_rounded, // ikon pendukung
                      label: isPenaltyReview ? 'Tolak Denda' : 'Tolak Bukti', // tulisan pada tombol/label
                      textColor: TaniSewaColors.error, // isi nilai untuk textColor
                      onTap: state.isBusy // aksi saat tombol ditekan atau diubah
                          ? null // jalankan perintah ini
                          : () => _decidePayment(state, tx, setujui: false), // isi nilai untuk 
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Expanded( // isi sisa ruang yang masih kosong
                    flex: 2, // isi nilai untuk flex
                    child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                      icon: Icons.verified_outlined, // ikon pendukung
                      label: isPenaltyReview // tulisan pada tombol/label
                          ? 'Setujui Denda & Selesaikan' // jalankan perintah ini
                          : 'Setujui Pembayaran', // isi nilai untuk 
                      loading: state.isBusy, // isi nilai untuk loading
                      onTap: () => _decidePayment(state, tx, setujui: true), // aksi saat tombol ditekan atau diubah
                    ),
                  ),
                ],
              ),
            )
          : isConditionStage // isi nilai untuk 
              ? Container( // kotak pembungkus tampilan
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
                    icon: Icons.photo_camera_outlined, // ikon pendukung
                    label: tx.status == TxStatus.dipesan // tulisan pada tombol/label
                        ? 'Ambil Foto Kondisi & Ubah ke Disewa' // jalankan perintah ini
                        : 'Ambil Foto Pengembalian & Selesaikan', // isi nilai untuk 
                    onTap: () { // aksi saat tombol ditekan atau diubah
                      state.selectedTransactionId = tx.idTransaksi; // jalankan perintah ini
                      Navigator.pushNamed(context, TaniSewaRoutes.adminKamera); // buka halaman berikutnya
                    },
                  ),
                )
              : null, // isi nilai untuk 
    );
  }
}

class _DetailInfoRow extends StatelessWidget { // cetakan data _DetailInfoRow
  final String label; // siapkan variabel data
  final String value; // siapkan variabel data

  const _DetailInfoRow({required this.label, required this.value}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Row( // kirim hasil baliknya
      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
      children: [ // isi komponen di dalamnya
        Text( // tulisan yang tampil di layar
          label, // jalankan perintah ini
          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
            color: TaniSewaColors.onSurfaceVariant, // atur warna
          ),
        ),
        const SizedBox(width: 12), // siapkan variabel data
        Flexible( // biar teksnya gak kepotong di layar
          child: Text( // tulisan yang tampil di layar
            value, // jalankan perintah ini
            textAlign: TextAlign.right, // isi nilai untuk textAlign
            style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
              fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
            ),
          ),
        ),
      ],
    );
  }
}

/// Master Data Alat & Paket (`/admin/master`) backed by MySQL `alat` & `paket_sewa`.
