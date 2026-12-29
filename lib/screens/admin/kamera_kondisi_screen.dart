part of 'admin_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Kamera Kondisi Alat: foto serah terima/pengembalian & hitung denda.
// ============================================================================

class KameraUbahStatusScreen extends StatefulWidget { // halaman KameraUbahStatusScreen
  const KameraUbahStatusScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<KameraUbahStatusScreen> createState() => _KameraUbahStatusScreenState(); // jalankan perintah ini
}

class _KameraUbahStatusScreenState extends State<KameraUbahStatusScreen> { // pengatur tampilan untuk KameraUbahStatusScreen
  String? _capturedDataUri; // jalankan perintah ini
  String _kondisi = 'Baik'; // jalankan perintah ini
  final TextEditingController _catatanCtrl = TextEditingController(); // siapkan variabel _catatanCtrl

  static const List<String> _kondisiOptions = [ // jalankan perintah ini
    'Baik', // teks yang dikirim atau ditampilkan
    'Normal', // teks yang dikirim atau ditampilkan
    'Perlu Bersih', // teks yang dikirim atau ditampilkan
  ];

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _catatanCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  Future<void> _pickPhoto({required bool preferCamera}) async { // proses yang menunggu hasil dari server atau perangkat
    final picked = await pickDevicePhotoAsDataUri( // siapkan variabel picked
      context, // jalankan perintah ini
      preferCamera: preferCamera, // isi nilai untuk preferCamera
    );
    if (picked != null) { // cek kalau datanya sudah ada
      setState(() => _capturedDataUri = picked); // perbarui tampilan layar dengan data baru
    }
  }

  /// Mengirim foto kondisi alat dari kamera dan memajukan status transaksi.
  Future<void> _submitKondisi(RentalTransaction tx) async { // proses yang menunggu hasil dari server atau perangkat
    if (_capturedDataUri == null || _capturedDataUri!.isEmpty) { // Wajib ambil foto kondisi sebelum simpan
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar( // siapkan variabel data
          content: Text( // tulisan yang tampil di layar
            'Silakan ambil foto kamera atau pilih foto kondisi alat dari perangkat terlebih dahulu.', // teks yang dikirim atau ditampilkan
          ),
        ),
      );
      return; // jalankan perintah ini
    }

    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final nextStage = tx.status.nextRentalStage; // Tentukan tahap status berikutnya (disewa / dikembalikan)
    if (nextStage == null) return; // cek kalau datanya belum ada

    try { // coba jalankan proses berikut
      await state.advanceTransactionWithPhoto( // Simpan foto ke riwayat_kondisi & majukan status (atau tagih denda jika telat)
        idTransaksi: tx.idTransaksi, // isi nilai untuk idTransaksi
        fotoBase64: _capturedDataUri!, // isi nilai untuk fotoBase64
        conditionLabel: _kondisi, // isi nilai untuk conditionLabel
        catatan: _catatanCtrl.text, // isi nilai untuk catatan
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar( // jalankan perintah ini
          content: Text( // tulisan yang tampil di layar
            'Riwayat kondisi #${tx.code} tersimpan & otomatis tampil real-time di akun Penyewa!', // teks yang dikirim atau ditampilkan
          ),
        ),
      );
      Navigator.pop(context); // Kembali ke halaman sebelumnya setelah tersimpan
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
    final adminName = state.currentUser?.name ?? 'Admin'; // siapkan variabel adminName
    final tx = state.findTransaction(state.selectedTransactionId) ?? // cari data transaksi yang dipilih
        (state.conditionPhotoQueue.isNotEmpty // jalankan perintah ini
            ? state.conditionPhotoQueue.first // jalankan perintah ini
            : null); // jalankan perintah ini

    if (tx == null) { // cek kalau datanya belum ada
      return Scaffold( // tampilkan kerangka dasar halaman
        body: Center( // isi nilai untuk body
          child: TextButton( // komponen tunggal di dalamnya
            onPressed: () => Navigator.pop(context), // tutup halaman ini dan kembali
            child: const Text('Kembali ke Admin'), // tulisan yang tampil di layar
          ),
        ),
      );
    }

    final nextStage = tx.status.nextRentalStage; // siapkan variabel nextStage
    final submitLabel = tx.status == TxStatus.dipesan // siapkan variabel submitLabel
        ? 'Simpan Foto & Ubah ke Disewa' // jalankan perintah ini
        : nextStage == TxStatus.dikembalikan // isi nilai untuk 
            ? (tx.isOverdue // jalankan perintah ini
                ? 'Simpan Foto & Tagih Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})' // ubah angka jadi tulisan Rupiah
                : 'Simpan Foto & Ubah ke Dikembalikan') // isi nilai untuk 
            : 'Status Sudah Selesai'; // jalankan perintah ini

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Foto Kondisi Alat', // judul utama
        subtitle: 'Sewa #${tx.code} · $adminName', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
          Container( // kotak pembungkus tampilan
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            clipBehavior: Clip.antiAlias, // isi nilai untuk clipBehavior
            child: Column( // susun ke bawah (atas ke bawah)
              children: [ // isi komponen di dalamnya
                if (_capturedDataUri != null) // cek kalau datanya sudah ada
                  TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                    source: _capturedDataUri!, // isi nilai untuk source
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 224, // atur ukuran lebar atau tinggi
                  )
                else // jalankan perintah ini
                  Container( // kotak pembungkus tampilan
                    width: double.infinity, // atur ukuran lebar atau tinggi
                    height: 200, // atur ukuran lebar atau tinggi
                    color: TaniSewaColors.surfaceContainerLow, // atur warna
                    child: Column( // susun ke bawah (atas ke bawah)
                      mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Icon( // gambar ikon
                          Icons.add_a_photo_outlined, // jalankan perintah ini
                          size: 42, // isi nilai untuk size
                          color: TaniSewaColors.primary, // atur warna
                        ),
                        const SizedBox(height: 8), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          'Ambil foto kondisi ${tx.summaryTitle}', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding( // beri jarak di sekeliling isi
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Row( // susun ke samping (kiri ke kanan)
                        children: [ // isi komponen di dalamnya
                          Expanded( // isi sisa ruang yang masih kosong
                            child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                              icon: Icons.photo_camera_outlined, // ikon pendukung
                              label: 'Kamera', // tulisan pada tombol/label
                              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                                horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                                vertical: 10, // isi nilai untuk vertical
                              ),
                              onTap: () => _pickPhoto(preferCamera: true), // aksi saat tombol ditekan atau diubah
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                          Expanded( // isi sisa ruang yang masih kosong
                            child: TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                              icon: Icons.photo_library_outlined, // ikon pendukung
                              label: 'Galeri / File', // tulisan pada tombol/label
                              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                                horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                                vertical: 10, // isi nilai untuk vertical
                              ),
                              onTap: () => _pickPhoto(preferCamera: false), // aksi saat tombol ditekan atau diubah
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        'Status Kondisi:', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                      Wrap( // jalankan perintah ini
                        spacing: 6, // isi nilai untuk spacing
                        children: _kondisiOptions.map((opt) { // isi komponen di dalamnya
                          final selected = _kondisi == opt; // siapkan variabel selected
                          return ChoiceChip( // kirim hasil baliknya
                            label: Text(opt), // tulisan yang tampil di layar
                            selected: selected, // isi nilai untuk selected
                            labelStyle: TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk labelStyle
                              color: selected // atur warna
                                  ? TaniSewaColors.onPrimary // jalankan perintah ini
                                  : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                            ),
                            selectedColor: TaniSewaColors.primary, // isi nilai untuk selectedColor
                            backgroundColor: // isi nilai untuk backgroundColor
                                TaniSewaColors.surfaceContainerLow, // jalankan perintah ini
                            visualDensity: VisualDensity.compact, // isi nilai untuk visualDensity
                            onSelected: (_) => setState(() => _kondisi = opt), // perbarui tampilan layar dengan data baru
                          );
                        }).toList(), // jalankan perintah ini
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        'Catatan Pemeriksaan (tersimpan di tabel riwayat_kondisi):', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                      TextField( // kotak ketik isian user
                        controller: _catatanCtrl, // sambungkan kotak ketik ke penampung teks
                        maxLines: 2, // isi nilai untuk maxLines
                        style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                        decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                          hintText: // isi nilai untuk hintText
                              'Contoh: Mesin menyala normal, oli penuh, pisau lengkap', // teks yang dikirim atau ditampilkan
                        ),
                      ),
                    ],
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
                  'Ubah Status Bertahap', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Container( // kotak pembungkus tampilan
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                  decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                    color: TaniSewaColors.surfaceContainerLow, // atur warna
                    borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                  ),
                  child: Row( // susun ke samping (kiri ke kanan)
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      TaniSewaBadge.forTxStatus(tx.status), // label kecil penanda status
                      Icon( // gambar ikon
                        Icons.arrow_forward_rounded, // jalankan perintah ini
                        size: 20, // isi nilai untuk size
                        color: TaniSewaColors.primary, // atur warna
                      ),
                      TaniSewaBadge.forTxStatus( // label kecil penanda status
                        nextStage ?? TxStatus.dikembalikan, // jalankan perintah ini
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Foto dan status terbaru akan langsung tampil secara real-time di halaman Riwayat milik Penyewa tanpa perlu refresh.', // teks yang dikirim atau ditampilkan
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
          label: submitLabel, // tulisan pada tombol/label
          loading: state.isBusy, // isi nilai untuk loading
          onTap: nextStage == null ? null : () => _submitKondisi(tx), // aksi saat tombol ditekan atau diubah
        ),
      ),
    );
  }
}
