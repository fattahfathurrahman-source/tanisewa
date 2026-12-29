part of 'keranjang_checkout_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Pembayaran Sewa & Pembayaran Denda: pilih VA/QRIS & upload bukti.
// ============================================================================

class PembayaranScreen extends StatefulWidget { // halaman PembayaranScreen
  const PembayaranScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<PembayaranScreen> createState() => _PembayaranScreenState(); // jalankan perintah ini
}

class _PembayaranScreenState extends State<PembayaranScreen> { // pengatur tampilan untuk PembayaranScreen
  String _metode = 'va'; // 'va' | 'qris'
  String? _buktiDataUri; // jalankan perintah ini

  Future<void> _pilihBukti({required bool camera}) async { // proses yang menunggu hasil dari server atau perangkat
    final picked = await pickDevicePhotoAsDataUri(context, preferCamera: camera); // siapkan variabel picked
    if (picked != null) { // cek kalau datanya sudah ada
      setState(() => _buktiDataUri = picked); // perbarui tampilan layar dengan data baru
    }
  }

  Future<void> _kirimBukti(RentalTransaction tx) async { // proses yang menunggu hasil dari server atau perangkat
    if (_buktiDataUri == null || _buktiDataUri!.isEmpty) { // cek kalau isiannya masih kosong
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar( // siapkan variabel data
          content: Text( // tulisan yang tampil di layar
            'Silakan pilih / foto bukti pembayaran terlebih dahulu sebelum mengirim.', // teks yang dikirim atau ditampilkan
          ),
        ),
      );
      return; // jalankan perintah ini
    }

    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda; // Cek apakah pembayaran ini untuk melunasi denda keterlambatan
    try { // coba jalankan proses berikut
      if (isPenaltyPayment) { // cek apakah transaksi ini kena denda
        await state.uploadBuktiDenda( // Jika status menunggu_denda, unggah bukti bayar denda
          idTransaksi: tx.idTransaksi, // isi nilai untuk idTransaksi
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account', // isi nilai untuk metodeBayar
          buktiBase64: _buktiDataUri!, // isi nilai untuk buktiBase64
        );
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        await state.uploadBuktiPembayaran( // Jika sewa awal, unggah bukti pembayaran sewa
          idTransaksi: tx.idTransaksi, // isi nilai untuk idTransaksi
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account', // isi nilai untuk metodeBayar
          buktiBase64: _buktiDataUri!, // isi nilai untuk buktiBase64
        );
      }
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      Navigator.pushReplacementNamed( // Buka halaman konfirmasi pembayaran berhasil diunggah
        context, // jalankan perintah ini
        TaniSewaRoutes.pembayaranSukses, // jalankan perintah ini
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
        body: Center(child: Text('Transaksi tidak ditemukan')), // tulisan yang tampil di layar
      );
    }

    const vaNumber = '8801 0812 3456 7890'; // siapkan variabel vaNumber
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda; // siapkan variabel isPenaltyPayment
    final payableAmount = isPenaltyPayment ? tx.effectiveLateFee : tx.totalAmount; // siapkan variabel payableAmount
    final previewSource = // siapkan variabel previewSource
        _buktiDataUri ?? (isPenaltyPayment ? tx.buktiDenda : tx.buktiBayar); // jalankan perintah ini

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: isPenaltyPayment ? 'Pembayaran Denda' : 'Pembayaran Sewa', // judul utama
        subtitle: 'Sewa #${tx.code} · ${tx.tenantName}', // judul utama
        onBack: () { // isi nilai untuk onBack
          if (Navigator.canPop(context)) { // cek kondisi sebelum lanjut
            Navigator.pop(context); // tutup halaman ini dan kembali
          } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // pindah ke halaman baru dan tutup halaman ini
          }
        },
        actions: [TaniSewaBadge.forTxStatus(tx.status)], // label kecil penanda status
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
          // Ringkasan Tagihan
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              children: [ // isi komponen di dalamnya
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Item Sewa', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Flexible( // biar teksnya gak kepotong di layar
                      child: Text( // tulisan yang tampil di layar
                        '${tx.summaryTitle} (${tx.durationDays} Hari)', // teks yang dikirim atau ditampilkan
                        textAlign: TextAlign.right, // isi nilai untuk textAlign
                        style: TaniSewaTextStyles.labelLg, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Jadwal', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rentangTanggal( // rapikan format tanggalnya
                        tx.startDate, // jalankan perintah ini
                        tx.endDate, // jalankan perintah ini
                      ),
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                if (isPenaltyPayment) ...[ // cek apakah transaksi ini kena denda
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Text( // tulisan yang tampil di layar
                          'Biaya Sewa Dasar (Lunas)', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(tx.totalAmount), // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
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
                          'Biaya Denda Keterlambatan', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.error, // atur warna
                            fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee), // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.error, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  const Divider(height: 1), // siapkan variabel data
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                ],
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        isPenaltyPayment ? 'Total Tagihan Denda' : 'Total Tagihan', // isi nilai untuk isPenaltyPayment ? 'Total Tagihan Denda'
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah(payableAmount), // ubah angka jadi tulisan Rupiah
                      style: TaniSewaTextStyles.headlineMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: isPenaltyPayment // atur warna
                            ? TaniSewaColors.error // jalankan perintah ini
                            : TaniSewaColors.primary, // isi nilai untuk 
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Pilih Metode Pembayaran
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
                  'Metode Pembayaran', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _PaymentOptionCard( // jalankan perintah ini
                  selected: _metode == 'va', // isi nilai untuk selected
                  title: 'Virtual Account (BRI / BCA / Mandiri)', // judul utama
                  subtitle: 'Transfer ke rekening VA lalu unggah bukti bayar', // judul utama
                  onTap: () => setState(() => _metode = 'va'), // perbarui tampilan layar dengan data baru
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _PaymentOptionCard( // jalankan perintah ini
                  selected: _metode == 'qris', // isi nilai untuk selected
                  title: 'QRIS', // judul utama
                  subtitle: // judul utama
                      'Scan QR via GoPay, OVO, Dana, ShopeePay, atau M-Banking', // teks yang dikirim atau ditampilkan
                  onTap: () => setState(() => _metode = 'qris'), // perbarui tampilan layar dengan data baru
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Detail VA / QRIS
          if (_metode == 'va') // cek kondisi sebelum lanjut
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
                          'Nomor Virtual Account', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                        ),
                      ),
                      SizedBox(width: 8), // kasih jarak spasi antar elemen
                      TaniSewaBadge(label: 'BRI VA', tone: BadgeTone.active), // label kecil penanda status
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.surfaceContainerLow, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                      border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                    ),
                    child: Row( // susun ke samping (kiri ke kanan)
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Expanded( // isi sisa ruang yang masih kosong
                          child: Text( // tulisan yang tampil di layar
                            vaNumber, // jalankan perintah ini
                            style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              fontSize: 15, // isi nilai untuk fontSize
                              color: TaniSewaColors.primary, // atur warna
                            ),
                          ),
                        ),
                        Material( // jalankan perintah ini
                          color: TaniSewaColors.surfaceContainerLowest, // atur warna
                          shape: RoundedRectangleBorder( // isi nilai untuk shape
                            borderRadius: // bikin sudut kotak agak melengkung
                                BorderRadius.circular(TaniSewaRadius.sm), // jalankan perintah ini
                            side: BorderSide( // isi nilai untuk side
                              color: TaniSewaColors.outlineVariant, // atur warna
                            ),
                          ),
                          child: InkWell( // komponen tunggal di dalamnya
                            borderRadius: // bikin sudut kotak agak melengkung
                                BorderRadius.circular(TaniSewaRadius.sm), // jalankan perintah ini
                            onTap: () async { // aksi saat tombol ditekan atau diubah
                              await Clipboard.setData( // tunggu sampai prosesnya selesai
                                const ClipboardData(text: '8801081234567890'), // siapkan variabel data
                              );
                              if (!context.mounted) return; // cek kondisi sebelum lanjut
                              ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
                                const SnackBar( // siapkan variabel data
                                  content: Text( // tulisan yang tampil di layar
                                    'Nomor Virtual Account berhasil disalin.', // teks yang dikirim atau ditampilkan
                                  ),
                                ),
                              );
                            },
                            child: Padding( // beri jarak di sekeliling isi
                              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                                horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                                vertical: 6, // isi nilai untuk vertical
                              ),
                              child: Row( // susun ke samping (kiri ke kanan)
                                mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                                children: [ // isi komponen di dalamnya
                                  Icon( // gambar ikon
                                    Icons.content_copy_rounded, // jalankan perintah ini
                                    size: 15, // isi nilai untuk size
                                    color: TaniSewaColors.primary, // atur warna
                                  ),
                                  const SizedBox(width: 4), // siapkan variabel data
                                  Text( // tulisan yang tampil di layar
                                    'Salin', // teks yang dikirim atau ditampilkan
                                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                      color: TaniSewaColors.primary, // atur warna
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
          else // jalankan perintah ini
            Container( // kotak pembungkus tampilan
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surfaceContainerLowest, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
              ),
              child: Column( // susun ke bawah (atas ke bawah)
                children: [ // isi komponen di dalamnya
                  Text( // tulisan yang tampil di layar
                    'Scan Kode QRIS TaniSewa', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Container( // kotak pembungkus tampilan
                    width: 164, // atur ukuran lebar atau tinggi
                    height: 164, // atur ukuran lebar atau tinggi
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.surfaceContainerLow, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                      border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Icon( // gambar ikon
                          Icons.qr_code_2_rounded, // jalankan perintah ini
                          size: 82, // isi nilai untuk size
                          color: TaniSewaColors.onSurface, // atur warna
                        ),
                        const SizedBox(height: 4), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          'NMID: ID102600${tx.idTransaksi.toString().padLeft(4, "0")}', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            fontSize: 11, // isi nilai untuk fontSize
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          // Upload Bukti Pembayaran Card (Real ERD `bukti_bayar`)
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
                  'Upload Bukti Pembayaran', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: 4), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Unggah foto struk transfer atau tangkapan layar m-banking/e-wallet untuk diverifikasi Admin.', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                    fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                if (previewSource != null && previewSource.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                    source: previewSource, // isi nilai untuk source
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 170, // atur ukuran lebar atau tinggi
                    borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                    showBorder: true, // isi nilai untuk showBorder
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                ],
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                        icon: Icons.upload_file_rounded, // ikon pendukung
                        label: previewSource != null // tulisan pada tombol/label
                            ? 'Ganti File Bukti' // jalankan perintah ini
                            : 'Pilih File Bukti', // isi nilai untuk 
                        textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                        onTap: () => _pilihBukti(camera: false), // aksi saat tombol ditekan atau diubah
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    Expanded( // isi sisa ruang yang masih kosong
                      child: TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                        icon: Icons.photo_camera_outlined, // ikon pendukung
                        label: 'Foto Struk', // tulisan pada tombol/label
                        textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                        onTap: () => _pilihBukti(camera: true), // aksi saat tombol ditekan atau diubah
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
          icon: Icons.cloud_upload_outlined, // ikon pendukung
          label: 'Kirim Bukti Pembayaran', // tulisan pada tombol/label
          loading: state.isBusy, // isi nilai untuk loading
          onTap: () => _kirimBukti(tx), // aksi saat tombol ditekan atau diubah
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget { // cetakan data _PaymentOptionCard
  final bool selected; // siapkan variabel data
  final String title; // siapkan variabel data
  final String subtitle; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _PaymentOptionCard({ // siapkan variabel data
    required this.selected, // data wajib yang diterima bagian ini
    required this.title, // data wajib yang diterima bagian ini
    required this.subtitle, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: selected // atur warna
          ? TaniSewaColors.surfaceContainerLow // jalankan perintah ini
          : TaniSewaColors.surfaceContainerLowest, // isi nilai untuk 
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        side: BorderSide( // isi nilai untuk side
          color: // atur warna
              selected ? TaniSewaColors.primary : TaniSewaColors.outlineVariant, // isi nilai untuk selected ? TaniSewaColors.primary
          width: selected ? 1.5 : 1.0, // atur ukuran lebar atau tinggi
        ),
      ),
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
          child: Row( // susun ke samping (kiri ke kanan)
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              Icon( // gambar ikon
                selected // jalankan perintah ini
                    ? Icons.radio_button_checked_rounded // jalankan perintah ini
                    : Icons.radio_button_off_rounded, // isi nilai untuk 
                size: 20, // isi nilai untuk size
                color: selected // atur warna
                    ? TaniSewaColors.primary // jalankan perintah ini
                    : TaniSewaColors.outline, // isi nilai untuk 
              ),
              const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
              Expanded( // isi sisa ruang yang masih kosong
                child: Column( // susun ke bawah (atas ke bawah)
                  crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text(title, style: TaniSewaTextStyles.labelLg), // tulisan yang tampil di layar
                    const SizedBox(height: 2), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      subtitle, // jalankan perintah ini
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                        fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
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
class PembayaranBerhasilScreen extends StatelessWidget { // halaman PembayaranBerhasilScreen
  const PembayaranBerhasilScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final tx = state.findTransaction(state.selectedTransactionId); // cari data transaksi yang dipilih
    if (tx == null) { // cek kalau datanya belum ada
      return const Scaffold( // tampilkan kerangka dasar halaman
        body: Center(child: Text('Transaksi tidak ditemukan')), // tulisan yang tampil di layar
      );
    }

    final isVerified = tx.status.isPaidAndVerified; // siapkan variabel isVerified

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      centerVertically: true, // isi nilai untuk centerVertically
      body: Column( // susun ke bawah (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
        children: [ // isi komponen di dalamnya
          Container( // kotak pembungkus tampilan
            width: 80, // atur ukuran lebar atau tinggi
            height: 80, // atur ukuran lebar atau tinggi
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: isVerified // atur warna
                  ? TaniSewaColors.successContainer // jalankan perintah ini
                  : TaniSewaColors.warningContainer, // isi nilai untuk 
              shape: BoxShape.circle, // isi nilai untuk shape
            ),
            alignment: Alignment.center, // isi nilai untuk alignment
            child: Icon( // gambar ikon
              isVerified // jalankan perintah ini
                  ? Icons.check_circle_rounded // jalankan perintah ini
                  : Icons.hourglass_top_rounded, // isi nilai untuk 
              size: 42, // isi nilai untuk size
              color: isVerified // atur warna
                  ? TaniSewaColors.onSuccessContainer // jalankan perintah ini
                  : TaniSewaColors.onWarningContainer, // isi nilai untuk 
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
          Text( // tulisan yang tampil di layar
            isVerified ? 'Pembayaran Terverifikasi' : 'Bukti Pembayaran Terkirim', // isi nilai untuk isVerified ? 'Pembayaran Terverifikasi'
            textAlign: TextAlign.center, // isi nilai untuk textAlign
            style: TaniSewaTextStyles.headlineLg, // atur bentuk, ukuran, dan warna tulisan
          ),
          const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Text( // tulisan yang tampil di layar
            isVerified // jalankan perintah ini
                ? 'Pembayaran Anda telah diverifikasi Admin dan alat sedang disiapkan.' // jalankan perintah ini
                : 'Bukti pembayaran telah tersimpan di server dan sedang menunggu verifikasi Admin.', // isi nilai untuk 
            textAlign: TextAlign.center, // isi nilai untuk textAlign
            style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
              color: TaniSewaColors.onSurfaceVariant, // atur warna
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterLg), // siapkan variabel data
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              children: [ // isi komponen di dalamnya
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        'Struk Transaksi', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                _ReceiptRow( // susun ke samping (kiri ke kanan)
                  label: 'No. Transaksi', // tulisan pada tombol/label
                  value: '#${tx.code}', // isi nilai untuk value
                  mono: true, // isi nilai untuk mono
                ),
                const SizedBox(height: 6), // siapkan variabel data
                _ReceiptRow( // susun ke samping (kiri ke kanan)
                  label: 'Item Sewa', // tulisan pada tombol/label
                  value: '${tx.summaryTitle} (${tx.durationDays} Hari)', // isi nilai untuk value
                ),
                const SizedBox(height: 6), // siapkan variabel data
                _ReceiptRow(label: 'Metode', value: tx.paymentMethod), // susun ke samping (kiri ke kanan)
                const SizedBox(height: 6), // siapkan variabel data
                _ReceiptRow( // susun ke samping (kiri ke kanan)
                  label: 'Waktu Unggah', // tulisan pada tombol/label
                  value: tx.waktuBayar ?? TaniSewaFormatters.waktuSekarangWib(), // rapikan format tanggalnya
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[ // cek kalau datanya sudah ada
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                    icon: Icons.receipt_outlined, // ikon pendukung
                    label: 'Lihat Bukti Pembayaran', // tulisan pada tombol/label
                    textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                    onTap: () => showFullImagePreviewDialog( // aksi saat tombol ditekan atau diubah
                      context, // jalankan perintah ini
                      title: 'Bukti Pembayaran #${tx.code}', // judul utama
                      imageSource: tx.buktiBayar!, // isi nilai untuk imageSource
                      caption: 'Metode: ${tx.paymentMethod}', // isi nilai untuk caption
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
                        tx.status == TxStatus.verifikasiDenda // jalankan perintah ini
                            ? 'Nominal Denda Dibayar' // jalankan perintah ini
                            : 'Total Nominal', // isi nilai untuk 
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah( // ubah angka jadi tulisan Rupiah
                        tx.status == TxStatus.verifikasiDenda // jalankan perintah ini
                            ? tx.effectiveLateFee // jalankan perintah ini
                            : tx.totalAmount, // isi nilai untuk 
                      ),
                      style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: tx.status == TxStatus.verifikasiDenda // atur warna
                            ? TaniSewaColors.error // jalankan perintah ini
                            : TaniSewaColors.primary, // isi nilai untuk 
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
        child: Column( // susun ke bawah (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
          children: [ // isi komponen di dalamnya
            TaniSewaPrimaryButton( // tombol utama warna coklat bata
              label: 'Lihat Riwayat Sewa', // tulisan pada tombol/label
              onTap: () => Navigator.pushNamedAndRemoveUntil( // buka halaman berikutnya
                context, // jalankan perintah ini
                TaniSewaRoutes.riwayat, // jalankan perintah ini
                (_) => false, // jalankan perintah ini
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
              label: 'Kembali ke Katalog', // tulisan pada tombol/label
              onTap: () => Navigator.pushNamedAndRemoveUntil( // buka halaman berikutnya
                context, // jalankan perintah ini
                TaniSewaRoutes.katalog, // jalankan perintah ini
                (_) => false, // jalankan perintah ini
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget { // cetakan data _ReceiptRow
  final String label; // siapkan variabel data
  final String value; // siapkan variabel data
  final bool mono; // siapkan variabel data

  const _ReceiptRow({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.value, // data wajib yang diterima bagian ini
    this.mono = false, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Row( // kirim hasil baliknya
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
      children: [ // isi komponen di dalamnya
        Text( // tulisan yang tampil di layar
          label, // jalankan perintah ini
          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
            color: TaniSewaColors.onSurfaceVariant, // atur warna
          ),
        ),
        const SizedBox(width: 8), // siapkan variabel data
        Flexible( // biar teksnya gak kepotong di layar
          child: Text( // tulisan yang tampil di layar
            value, // jalankan perintah ini
            textAlign: TextAlign.right, // isi nilai untuk textAlign
            style: mono // atur bentuk, ukuran, dan warna tulisan
                ? TaniSewaTextStyles.monoMd // jalankan perintah ini
                : TaniSewaTextStyles.labelLg.copyWith( // isi nilai untuk 
                    fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                  ),
          ),
        ),
      ],
    );
  }
}
