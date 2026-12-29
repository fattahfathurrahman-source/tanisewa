part of 'keranjang_checkout_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Pembayaran Sewa & Pembayaran Denda: pilih VA/QRIS & upload bukti.
// ============================================================================

class PembayaranScreen extends StatefulWidget { // Definisi class PembayaranScreen
  const PembayaranScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<PembayaranScreen> createState() => _PembayaranScreenState(); // Eksekusi pernyataan/properti program
}

class _PembayaranScreenState extends State<PembayaranScreen> { // Definisi class _PembayaranScreenState
  String _metode = 'va'; // 'va' | 'qris'
  String? _buktiDataUri; // Eksekusi pernyataan/properti program

  Future<void> _pilihBukti({required bool camera}) async { // Fungsi asynchronous yang mengembalikan Future
    final picked = await pickDevicePhotoAsDataUri(context, preferCamera: camera); // Inisialisasi nilai picked
    if (picked != null) { // Pengecekan kondisi percabangan
      setState(() => _buktiDataUri = picked); // Perbarui state lokal dan gambar ulang tampilan layar
    }
  }

  Future<void> _kirimBukti(RentalTransaction tx) async { // Fungsi asynchronous yang mengembalikan Future
    if (_buktiDataUri == null || _buktiDataUri!.isEmpty) { // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar( // Inisialisasi nilai variabel
          content: Text( // Tampilkan widget teks di layar
            'Silakan pilih / foto bukti pembayaran terlebih dahulu sebelum mengirim.', // Eksekusi pernyataan/properti program
          ),
        ),
      );
      return; // Eksekusi pernyataan/properti program
    }

    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda; // Cek apakah pembayaran ini untuk melunasi denda keterlambatan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      if (isPenaltyPayment) { // Pengecekan kondisi percabangan
        await state.uploadBuktiDenda( // Jika status menunggu_denda, unggah bukti bayar denda
          idTransaksi: tx.idTransaksi, // Eksekusi pernyataan/properti program
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account', // Eksekusi pernyataan/properti program
          buktiBase64: _buktiDataUri!, // Eksekusi pernyataan/properti program
        );
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        await state.uploadBuktiPembayaran( // Jika sewa awal, unggah bukti pembayaran sewa
          idTransaksi: tx.idTransaksi, // Eksekusi pernyataan/properti program
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account', // Eksekusi pernyataan/properti program
          buktiBase64: _buktiDataUri!, // Eksekusi pernyataan/properti program
        );
      }
      if (!mounted) return; // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed( // Buka halaman konfirmasi pembayaran berhasil diunggah
        context, // Eksekusi pernyataan/properti program
        TaniSewaRoutes.pembayaranSukses, // Eksekusi pernyataan/properti program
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
        body: Center(child: Text('Transaksi tidak ditemukan')), // Tampilkan widget teks di layar
      );
    }

    const vaNumber = '8801 0812 3456 7890'; // Inisialisasi nilai vaNumber
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda; // Inisialisasi nilai isPenaltyPayment
    final payableAmount = isPenaltyPayment ? tx.effectiveLateFee : tx.totalAmount; // Inisialisasi nilai payableAmount
    final previewSource = // Inisialisasi nilai previewSource
        _buktiDataUri ?? (isPenaltyPayment ? tx.buktiDenda : tx.buktiBayar); // Eksekusi pernyataan/properti program

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: isPenaltyPayment ? 'Pembayaran Denda' : 'Pembayaran Sewa', // Judul utama yang ditampilkan
        subtitle: 'Sewa #${tx.code} · ${tx.tenantName}', // Judul utama yang ditampilkan
        onBack: () { // Eksekusi pernyataan/properti program
          if (Navigator.canPop(context)) { // Pengecekan kondisi percabangan
            Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
          } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // Pindah halaman dan ganti halaman saat ini dari riwayat
          }
        },
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // Label badge status berwarna
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
          // Ringkasan Tagihan
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              children: [ // Daftar widget anak di dalam tata letak ini
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Item Sewa', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
                      child: Text( // Tampilkan widget teks di layar
                        '${tx.summaryTitle} (${tx.durationDays} Hari)', // Eksekusi pernyataan/properti program
                        textAlign: TextAlign.right, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Jadwal', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rentangTanggal( // Format tanggal/waktu ke format Indonesia
                        tx.startDate, // Eksekusi pernyataan/properti program
                        tx.endDate, // Eksekusi pernyataan/properti program
                      ),
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                if (isPenaltyPayment) ...[ // Pengecekan kondisi percabangan
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Text( // Tampilkan widget teks di layar
                          'Biaya Sewa Dasar (Lunas)', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(tx.totalAmount), // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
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
                          'Biaya Denda Keterlambatan', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.error, // Pengaturan warna elemen
                            fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee), // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.error, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  const Divider(height: 1), // Inisialisasi nilai variabel
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                ],
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        isPenaltyPayment ? 'Total Tagihan Denda' : 'Total Tagihan', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah(payableAmount), // Format angka nominal menjadi format mata uang Rupiah
                      style: TaniSewaTextStyles.headlineMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: isPenaltyPayment // Pengaturan warna elemen
                            ? TaniSewaColors.error // Eksekusi pernyataan/properti program
                            : TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Pilih Metode Pembayaran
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
                  'Metode Pembayaran', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _PaymentOptionCard( // Eksekusi pernyataan/properti program
                  selected: _metode == 'va', // Eksekusi pernyataan/properti program
                  title: 'Virtual Account (BRI / BCA / Mandiri)', // Judul utama yang ditampilkan
                  subtitle: 'Transfer ke rekening VA lalu unggah bukti bayar', // Judul utama yang ditampilkan
                  onTap: () => setState(() => _metode = 'va'), // Perbarui state lokal dan gambar ulang tampilan layar
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _PaymentOptionCard( // Eksekusi pernyataan/properti program
                  selected: _metode == 'qris', // Eksekusi pernyataan/properti program
                  title: 'QRIS', // Judul utama yang ditampilkan
                  subtitle: // Judul utama yang ditampilkan
                      'Scan QR via GoPay, OVO, Dana, ShopeePay, atau M-Banking', // Eksekusi pernyataan/properti program
                  onTap: () => setState(() => _metode = 'qris'), // Perbarui state lokal dan gambar ulang tampilan layar
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Detail VA / QRIS
          if (_metode == 'va') // Pengecekan kondisi percabangan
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
                          'Nomor Virtual Account', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                        ),
                      ),
                      SizedBox(width: 8), // Beri jarak/ukuran spasi tetap antar elemen
                      TaniSewaBadge(label: 'BRI VA', tone: BadgeTone.active), // Label badge status berwarna
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                      border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                    ),
                    child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                          child: Text( // Tampilkan widget teks di layar
                            vaNumber, // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              fontSize: 15, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.primary, // Pengaturan warna elemen
                            ),
                          ),
                        ),
                        Material( // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                          shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
                            borderRadius: // Pembulatan sudut kotak
                                BorderRadius.circular(TaniSewaRadius.sm), // Eksekusi pernyataan/properti program
                            side: BorderSide( // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                            ),
                          ),
                          child: InkWell( // Widget anak di dalam pembungkus ini
                            borderRadius: // Pembulatan sudut kotak
                                BorderRadius.circular(TaniSewaRadius.sm), // Eksekusi pernyataan/properti program
                            onTap: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                              await Clipboard.setData( // Tunggu proses asynchronous hingga selesai
                                const ClipboardData(text: '8801081234567890'), // Inisialisasi nilai variabel
                              );
                              if (!context.mounted) return; // Pengecekan kondisi percabangan
                              ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
                                const SnackBar( // Inisialisasi nilai variabel
                                  content: Text( // Tampilkan widget teks di layar
                                    'Nomor Virtual Account berhasil disalin.', // Eksekusi pernyataan/properti program
                                  ),
                                ),
                              );
                            },
                            child: Padding( // Beri jarak ruang di sekeliling widget anak
                              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                                horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                                vertical: 6, // Eksekusi pernyataan/properti program
                              ),
                              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                                mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                                children: [ // Daftar widget anak di dalam tata letak ini
                                  Icon( // Tampilkan ikon Material di layar
                                    Icons.content_copy_rounded, // Eksekusi pernyataan/properti program
                                    size: 15, // Eksekusi pernyataan/properti program
                                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                                  ),
                                  const SizedBox(width: 4), // Inisialisasi nilai variabel
                                  Text( // Tampilkan widget teks di layar
                                    'Salin', // Eksekusi pernyataan/properti program
                                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                      color: TaniSewaColors.primary, // Pengaturan warna elemen
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else // Eksekusi pernyataan/properti program
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              ),
              child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Text( // Tampilkan widget teks di layar
                    'Scan Kode QRIS TaniSewa', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    width: 164, // Pengaturan ukuran lebar/tinggi elemen
                    height: 164, // Pengaturan ukuran lebar/tinggi elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                      border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Icon( // Tampilkan ikon Material di layar
                          Icons.qr_code_2_rounded, // Eksekusi pernyataan/properti program
                          size: 82, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onSurface, // Pengaturan warna elemen
                        ),
                        const SizedBox(height: 4), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          'NMID: ID102600${tx.idTransaksi.toString().padLeft(4, "0")}', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            fontSize: 11, // Eksekusi pernyataan/properti program
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          // Upload Bukti Pembayaran Card (Real ERD `bukti_bayar`)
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
                  'Upload Bukti Pembayaran', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Unggah foto struk transfer atau tangkapan layar m-banking/e-wallet untuk diverifikasi Admin.', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                if (previewSource != null && previewSource.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                    source: previewSource, // Eksekusi pernyataan/properti program
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 170, // Pengaturan ukuran lebar/tinggi elemen
                    borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                    showBorder: true, // Eksekusi pernyataan/properti program
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                ],
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                        icon: Icons.upload_file_rounded, // Ikon pendukung pada komponen
                        label: previewSource != null // Teks label yang ditampilkan pada komponen
                            ? 'Ganti File Bukti' // Eksekusi pernyataan/properti program
                            : 'Pilih File Bukti', // Eksekusi pernyataan/properti program
                        textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                        onTap: () => _pilihBukti(camera: false), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                        icon: Icons.photo_camera_outlined, // Ikon pendukung pada komponen
                        label: 'Foto Struk', // Teks label yang ditampilkan pada komponen
                        textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                        onTap: () => _pilihBukti(camera: true), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
          icon: Icons.cloud_upload_outlined, // Ikon pendukung pada komponen
          label: 'Kirim Bukti Pembayaran', // Teks label yang ditampilkan pada komponen
          loading: state.isBusy, // Eksekusi pernyataan/properti program
          onTap: () => _kirimBukti(tx), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget { // Definisi class _PaymentOptionCard
  final bool selected; // Inisialisasi nilai variabel
  final String title; // Inisialisasi nilai variabel
  final String subtitle; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _PaymentOptionCard({ // Inisialisasi nilai variabel
    required this.selected, // Parameter properti yang diterima oleh class ini
    required this.title, // Parameter properti yang diterima oleh class ini
    required this.subtitle, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: selected // Pengaturan warna elemen
          ? TaniSewaColors.surfaceContainerLow // Eksekusi pernyataan/properti program
          : TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        side: BorderSide( // Eksekusi pernyataan/properti program
          color: // Pengaturan warna elemen
              selected ? TaniSewaColors.primary : TaniSewaColors.outlineVariant, // Eksekusi pernyataan/properti program
          width: selected ? 1.5 : 1.0, // Pengaturan ukuran lebar/tinggi elemen
        ),
      ),
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
          child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              Icon( // Tampilkan ikon Material di layar
                selected // Eksekusi pernyataan/properti program
                    ? Icons.radio_button_checked_rounded // Eksekusi pernyataan/properti program
                    : Icons.radio_button_off_rounded, // Eksekusi pernyataan/properti program
                size: 20, // Eksekusi pernyataan/properti program
                color: selected // Pengaturan warna elemen
                    ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
                    : TaniSewaColors.outline, // Eksekusi pernyataan/properti program
              ),
              const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                  crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text(title, style: TaniSewaTextStyles.labelLg), // Tampilkan widget teks di layar
                    const SizedBox(height: 2), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      subtitle, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Konfirmasi Bukti Pembayaran Terkirim / Berhasil (`/pembayaran-sukses`)
class PembayaranBerhasilScreen extends StatelessWidget { // Definisi class PembayaranBerhasilScreen
  const PembayaranBerhasilScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final tx = state.findTransaction(state.selectedTransactionId); // Cari data transaksi yang sedang dipilih
    if (tx == null) { // Pengecekan kondisi percabangan
      return const Scaffold( // Kembalikan struktur halaman Scaffold
        body: Center(child: Text('Transaksi tidak ditemukan')), // Tampilkan widget teks di layar
      );
    }

    final isVerified = tx.status.isPaidAndVerified; // Inisialisasi nilai isVerified

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      centerVertically: true, // Eksekusi pernyataan/properti program
      body: Column( // Susun widget anak secara vertikal (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
        children: [ // Daftar widget anak di dalam tata letak ini
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            width: 80, // Pengaturan ukuran lebar/tinggi elemen
            height: 80, // Pengaturan ukuran lebar/tinggi elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: isVerified // Pengaturan warna elemen
                  ? TaniSewaColors.successContainer // Eksekusi pernyataan/properti program
                  : TaniSewaColors.warningContainer, // Eksekusi pernyataan/properti program
              shape: BoxShape.circle, // Eksekusi pernyataan/properti program
            ),
            alignment: Alignment.center, // Eksekusi pernyataan/properti program
            child: Icon( // Tampilkan ikon Material di layar
              isVerified // Eksekusi pernyataan/properti program
                  ? Icons.check_circle_rounded // Eksekusi pernyataan/properti program
                  : Icons.hourglass_top_rounded, // Eksekusi pernyataan/properti program
              size: 42, // Eksekusi pernyataan/properti program
              color: isVerified // Pengaturan warna elemen
                  ? TaniSewaColors.onSuccessContainer // Eksekusi pernyataan/properti program
                  : TaniSewaColors.onWarningContainer, // Eksekusi pernyataan/properti program
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          Text( // Tampilkan widget teks di layar
            isVerified ? 'Pembayaran Terverifikasi' : 'Bukti Pembayaran Terkirim', // Eksekusi pernyataan/properti program
            textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.headlineLg, // Pengaturan gaya huruf, ukuran, dan warna teks
          ),
          const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Text( // Tampilkan widget teks di layar
            isVerified // Eksekusi pernyataan/properti program
                ? 'Pembayaran Anda telah diverifikasi Admin dan alat sedang disiapkan.' // Eksekusi pernyataan/properti program
                : 'Bukti pembayaran telah tersimpan di server dan sedang menunggu verifikasi Admin.', // Eksekusi pernyataan/properti program
            textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterLg), // Inisialisasi nilai variabel
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              children: [ // Daftar widget anak di dalam tata letak ini
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        'Struk Transaksi', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                _ReceiptRow( // Susun widget anak secara horizontal (kiri ke kanan)
                  label: 'No. Transaksi', // Teks label yang ditampilkan pada komponen
                  value: '#${tx.code}', // Eksekusi pernyataan/properti program
                  mono: true, // Eksekusi pernyataan/properti program
                ),
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                _ReceiptRow( // Susun widget anak secara horizontal (kiri ke kanan)
                  label: 'Item Sewa', // Teks label yang ditampilkan pada komponen
                  value: '${tx.summaryTitle} (${tx.durationDays} Hari)', // Eksekusi pernyataan/properti program
                ),
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                _ReceiptRow(label: 'Metode', value: tx.paymentMethod), // Susun widget anak secara horizontal (kiri ke kanan)
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                _ReceiptRow( // Susun widget anak secara horizontal (kiri ke kanan)
                  label: 'Waktu Unggah', // Teks label yang ditampilkan pada komponen
                  value: tx.waktuBayar ?? TaniSewaFormatters.waktuSekarangWib(), // Format tanggal/waktu ke format Indonesia
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                    icon: Icons.receipt_outlined, // Ikon pendukung pada komponen
                    label: 'Lihat Bukti Pembayaran', // Teks label yang ditampilkan pada komponen
                    textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                    onTap: () => showFullImagePreviewDialog( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      context, // Eksekusi pernyataan/properti program
                      title: 'Bukti Pembayaran #${tx.code}', // Judul utama yang ditampilkan
                      imageSource: tx.buktiBayar!, // Eksekusi pernyataan/properti program
                      caption: 'Metode: ${tx.paymentMethod}', // Eksekusi pernyataan/properti program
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
                        tx.status == TxStatus.verifikasiDenda // Eksekusi pernyataan/properti program
                            ? 'Nominal Denda Dibayar' // Eksekusi pernyataan/properti program
                            : 'Total Nominal', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah( // Format angka nominal menjadi format mata uang Rupiah
                        tx.status == TxStatus.verifikasiDenda // Eksekusi pernyataan/properti program
                            ? tx.effectiveLateFee // Eksekusi pernyataan/properti program
                            : tx.totalAmount, // Eksekusi pernyataan/properti program
                      ),
                      style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: tx.status == TxStatus.verifikasiDenda // Pengaturan warna elemen
                            ? TaniSewaColors.error // Eksekusi pernyataan/properti program
                            : TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
        child: Column( // Susun widget anak secara vertikal (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
          children: [ // Daftar widget anak di dalam tata letak ini
            TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
              label: 'Lihat Riwayat Sewa', // Teks label yang ditampilkan pada komponen
              onTap: () => Navigator.pushNamedAndRemoveUntil( // Navigasi berpindah ke halaman tujuan
                context, // Eksekusi pernyataan/properti program
                TaniSewaRoutes.riwayat, // Eksekusi pernyataan/properti program
                (_) => false, // Eksekusi pernyataan/properti program
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
              label: 'Kembali ke Katalog', // Teks label yang ditampilkan pada komponen
              onTap: () => Navigator.pushNamedAndRemoveUntil( // Navigasi berpindah ke halaman tujuan
                context, // Eksekusi pernyataan/properti program
                TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
                (_) => false, // Eksekusi pernyataan/properti program
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget { // Definisi class _ReceiptRow
  final String label; // Inisialisasi nilai variabel
  final String value; // Inisialisasi nilai variabel
  final bool mono; // Inisialisasi nilai variabel

  const _ReceiptRow({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.value, // Parameter properti yang diterima oleh class ini
    this.mono = false, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Row( // Kembalikan hasil widget/nilai dari fungsi ini
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
      children: [ // Daftar widget anak di dalam tata letak ini
        Text( // Tampilkan widget teks di layar
          label, // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
          ),
        ),
        const SizedBox(width: 8), // Inisialisasi nilai variabel
        Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
          child: Text( // Tampilkan widget teks di layar
            value, // Eksekusi pernyataan/properti program
            textAlign: TextAlign.right, // Eksekusi pernyataan/properti program
            style: mono // Pengaturan gaya huruf, ukuran, dan warna teks
                ? TaniSewaTextStyles.monoMd // Eksekusi pernyataan/properti program
                : TaniSewaTextStyles.labelLg.copyWith( // Eksekusi pernyataan/properti program
                    fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                  ),
          ),
        ),
      ],
    );
  }
}
