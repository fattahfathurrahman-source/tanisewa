part of 'admin_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Detail Transaksi Admin: cek bukti bayar, denda & tombol verifikasi.
// ============================================================================

class AdminDetailTransaksiScreen extends StatefulWidget { // Definisi class AdminDetailTransaksiScreen
  const AdminDetailTransaksiScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<AdminDetailTransaksiScreen> createState() => // Eksekusi pernyataan/properti program
      _AdminDetailTransaksiScreenState(); // Eksekusi pernyataan/properti program
}

class _AdminDetailTransaksiScreenState // Definisi class _AdminDetailTransaksiScreenState
    extends State<AdminDetailTransaksiScreen> { // Eksekusi pernyataan/properti program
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

  /// Memproses keputusan Admin (Setujui / Tolak) untuk pembayaran sewa atau denda.
  Future<void> _decidePayment( // Fungsi asynchronous yang mengembalikan Future
    TaniSewaState state, // Eksekusi pernyataan/properti program
    RentalTransaction tx, { // Eksekusi pernyataan/properti program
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
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar( // Eksekusi pernyataan/properti program
          content: Text( // Tampilkan widget teks di layar
            isPenalty // Eksekusi pernyataan/properti program
                ? (setujui // Eksekusi pernyataan/properti program
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.' // Eksekusi pernyataan/properti program
                    : 'Bukti denda #${tx.code} ditolak.') // Eksekusi pernyataan/properti program
                : (setujui // Eksekusi pernyataan/properti program
                    ? 'Pembayaran #${tx.code} berhasil disetujui ("dipesan").' // Eksekusi pernyataan/properti program
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'), // Eksekusi pernyataan/properti program
          ),
        ),
      );
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
      );
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final tx = state.findTransaction(state.selectedTransactionId); // Cari data transaksi yang sedang dipilih
    if (tx == null) { // Pengecekan kondisi percabangan
      return const Scaffold( // Kembalikan struktur halaman Scaffold
        body: Center(child: Text('Detail transaksi tidak ditemukan')), // Tampilkan widget teks di layar
      );
    }

    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi; // Inisialisasi nilai isPaymentReview
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda; // Inisialisasi nilai isPenaltyReview
    final isConditionStage = // Inisialisasi nilai isConditionStage
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa; // Eksekusi pernyataan/properti program

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Detail Transaksi', // Judul utama yang ditampilkan
        subtitle: '#${tx.code} · ${tx.tenantName}', // Judul utama yang ditampilkan
        monoSubtitle: false, // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // Label badge status berwarna
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
          // 1. Tahapan Status Penyewaan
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
                        'Tahapan Penyewaan', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    if (tx.createdAt != null && tx.createdAt!.isNotEmpty) // Pengecekan kondisi percabangan
                      Text( // Tampilkan widget teks di layar
                        tx.createdAt!, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          fontSize: 11, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TaniSewaStatusStepper(status: tx.status), // Indikator langkah progres status sewa (dipesan -> disewa -> dikembalikan)
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.error, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  GestureDetector( // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Denda #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                    child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                      source: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                      height: 180, // Pengaturan ukuran lebar/tinggi elemen
                      borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                      showBorder: true, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // 2. Data Penyewa & Lokasi Pengiriman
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
                        'Informasi Penyewa & Lahan', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      icon: Icons.chat_outlined, // Ikon pendukung pada komponen
                      label: 'Chat Penyewa', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                        vertical: 6, // Eksekusi pernyataan/properti program
                      ),
                      onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        state.selectedChatPartnerId = tx.idUser; // Eksekusi pernyataan/properti program
                        Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                          context, // Eksekusi pernyataan/properti program
                          TaniSewaRoutes.chat, // Eksekusi pernyataan/properti program
                          arguments: tx.idUser, // Eksekusi pernyataan/properti program
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _DetailInfoRow(label: 'Nama Penyewa', value: tx.tenantName), // Susun widget anak secara horizontal (kiri ke kanan)
                if (tx.tenantEmail.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: 4), // Inisialisasi nilai variabel
                  _DetailInfoRow(label: 'Email Akun', value: tx.tenantEmail), // Susun widget anak secara horizontal (kiri ke kanan)
                ],
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                _DetailInfoRow(label: 'Nomor HP', value: tx.tenantPhone), // Susun widget anak secara horizontal (kiri ke kanan)
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                _DetailInfoRow( // Susun widget anak secara horizontal (kiri ke kanan)
                  label: 'Jadwal Sewa', // Teks label yang ditampilkan pada komponen
                  value: // Eksekusi pernyataan/properti program
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} (${tx.durationDays} Hari)', // Format tanggal/waktu ke format Indonesia
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Alamat Pengiriman / Lokasi Lahan', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: 2), // Inisialisasi nilai variabel
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd), // Tampilkan widget teks di layar
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.error, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  GestureDetector( // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Denda #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                    child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                      source: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                      height: 180, // Pengaturan ukuran lebar/tinggi elemen
                      borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                      showBorder: true, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // 3. Rincian Item yang Disewa (`detail_transaksi`)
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
                  'Rincian Item Disewa (${tx.items.length})', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                for (int i = 0; i < tx.items.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                  if (i > 0) ...[ // Pengecekan kondisi percabangan
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    const Divider(height: 1), // Inisialisasi nilai variabel
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  ],
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                        source: tx.items[i].imageSource, // Eksekusi pernyataan/properti program
                        width: 60, // Pengaturan ukuran lebar/tinggi elemen
                        height: 60, // Pengaturan ukuran lebar/tinggi elemen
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
                              '${tx.items[i].quantity} unit × ${TaniSewaFormatters.rupiah(tx.items[i].pricePerDay)}/hr × ${tx.durationDays} hari', // Format angka nominal menjadi format mata uang Rupiah
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                                fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                                fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(tx.items[i].subtotal), // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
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
                        'Total Nilai Sewa', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah(tx.totalAmount), // Format angka nominal menjadi format mata uang Rupiah
                      style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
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
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.error, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  GestureDetector( // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Denda #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                    child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                      source: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                      height: 180, // Pengaturan ukuran lebar/tinggi elemen
                      borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                      showBorder: true, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // 4. Pembayaran & Bukti Transfer (`metode_bayar`, `bukti_bayar`)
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
                  'Pembayaran & Bukti Transfer', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _DetailInfoRow(label: 'Metode Bayar', value: tx.paymentMethod), // Susun widget anak secara horizontal (kiri ke kanan)
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                _DetailInfoRow( // Susun widget anak secara horizontal (kiri ke kanan)
                  label: 'Waktu Unggah Bukti', // Teks label yang ditampilkan pada komponen
                  value: tx.waktuBayar ?? 'Belum diunggah', // Eksekusi pernyataan/properti program
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) // Pengecekan kondisi percabangan
                  GestureDetector( // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Pembayaran #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiBayar!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.stretch, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                          source: tx.buktiBayar!, // Eksekusi pernyataan/properti program
                          width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                          height: 180, // Pengaturan ukuran lebar/tinggi elemen
                          borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                          showBorder: true, // Eksekusi pernyataan/properti program
                        ),
                        const SizedBox(height: 6), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          'Ketuk foto bukti bayar untuk memperbesar', // Eksekusi pernyataan/properti program
                          textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.primary, // Pengaturan warna elemen
                          ),
                        ),
                      ],
                    ),
                  )
                else // Eksekusi pernyataan/properti program
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                    ),
                    child: Text( // Tampilkan widget teks di layar
                      'Penyewa belum mengunggah foto bukti pembayaran.', // Eksekusi pernyataan/properti program
                      textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                  ),
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Text( // Tampilkan widget teks di layar
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})', // Format angka nominal menjadi format mata uang Rupiah
                    style: TaniSewaTextStyles.titleMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.error, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  GestureDetector( // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Denda #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      caption: // Eksekusi pernyataan/properti program
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})', // Format angka nominal menjadi format mata uang Rupiah
                    ),
                    child: TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                      source: tx.buktiDenda!, // Eksekusi pernyataan/properti program
                      width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                      height: 180, // Pengaturan ukuran lebar/tinggi elemen
                      borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                      showBorder: true, // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // 5. Riwayat & Foto Kondisi Alat (`riwayat_kondisi`)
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
                  'Riwayat & Foto Kondisi Alat', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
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
        ],
      ),
      bottomBar: (isPaymentReview || isPenaltyReview) // Eksekusi pernyataan/properti program
          ? Container( // Wadah pembungkus dengan padding, warna latar, atau border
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
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                      icon: Icons.close_rounded, // Ikon pendukung pada komponen
                      label: isPenaltyReview ? 'Tolak Denda' : 'Tolak Bukti', // Teks label yang ditampilkan pada komponen
                      textColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
                      onTap: state.isBusy // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          ? null // Eksekusi pernyataan/properti program
                          : () => _decidePayment(state, tx, setujui: false), // Eksekusi pernyataan/properti program
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    flex: 2, // Eksekusi pernyataan/properti program
                    child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                      icon: Icons.verified_outlined, // Ikon pendukung pada komponen
                      label: isPenaltyReview // Teks label yang ditampilkan pada komponen
                          ? 'Setujui Denda & Selesaikan' // Eksekusi pernyataan/properti program
                          : 'Setujui Pembayaran', // Eksekusi pernyataan/properti program
                      loading: state.isBusy, // Eksekusi pernyataan/properti program
                      onTap: () => _decidePayment(state, tx, setujui: true), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    ),
                  ),
                ],
              ),
            )
          : isConditionStage // Eksekusi pernyataan/properti program
              ? Container( // Wadah pembungkus dengan padding, warna latar, atau border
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
                    icon: Icons.photo_camera_outlined, // Ikon pendukung pada komponen
                    label: tx.status == TxStatus.dipesan // Teks label yang ditampilkan pada komponen
                        ? 'Ambil Foto Kondisi & Ubah ke Disewa' // Eksekusi pernyataan/properti program
                        : 'Ambil Foto Pengembalian & Selesaikan', // Eksekusi pernyataan/properti program
                    onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      state.selectedTransactionId = tx.idTransaksi; // Eksekusi pernyataan/properti program
                      Navigator.pushNamed(context, TaniSewaRoutes.adminKamera); // Navigasi berpindah ke halaman tujuan
                    },
                  ),
                )
              : null, // Eksekusi pernyataan/properti program
    );
  }
}

class _DetailInfoRow extends StatelessWidget { // Definisi class _DetailInfoRow
  final String label; // Inisialisasi nilai variabel
  final String value; // Inisialisasi nilai variabel

  const _DetailInfoRow({required this.label, required this.value}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Row( // Kembalikan hasil widget/nilai dari fungsi ini
      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
      children: [ // Daftar widget anak di dalam tata letak ini
        Text( // Tampilkan widget teks di layar
          label, // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
          ),
        ),
        const SizedBox(width: 12), // Inisialisasi nilai variabel
        Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
          child: Text( // Tampilkan widget teks di layar
            value, // Eksekusi pernyataan/properti program
            textAlign: TextAlign.right, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
            ),
          ),
        ),
      ],
    );
  }
}

/// Master Data Alat & Paket (`/admin/master`) backed by MySQL `alat` & `paket_sewa`.
