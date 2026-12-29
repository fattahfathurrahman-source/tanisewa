part of 'admin_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Kamera Kondisi Alat: foto serah terima/pengembalian & hitung denda.
// ============================================================================

class KameraUbahStatusScreen extends StatefulWidget { // Definisi class KameraUbahStatusScreen
  const KameraUbahStatusScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<KameraUbahStatusScreen> createState() => _KameraUbahStatusScreenState(); // Eksekusi pernyataan/properti program
}

class _KameraUbahStatusScreenState extends State<KameraUbahStatusScreen> { // Definisi class _KameraUbahStatusScreenState
  String? _capturedDataUri; // Eksekusi pernyataan/properti program
  String _kondisi = 'Baik'; // Eksekusi pernyataan/properti program
  final TextEditingController _catatanCtrl = TextEditingController(); // Inisialisasi nilai _catatanCtrl

  static const List<String> _kondisiOptions = [ // Eksekusi pernyataan/properti program
    'Baik', // Eksekusi pernyataan/properti program
    'Normal', // Eksekusi pernyataan/properti program
    'Perlu Bersih', // Eksekusi pernyataan/properti program
  ];

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _catatanCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  Future<void> _pickPhoto({required bool preferCamera}) async { // Fungsi asynchronous yang mengembalikan Future
    final picked = await pickDevicePhotoAsDataUri( // Inisialisasi nilai picked
      context, // Eksekusi pernyataan/properti program
      preferCamera: preferCamera, // Eksekusi pernyataan/properti program
    );
    if (picked != null) { // Pengecekan kondisi percabangan
      setState(() => _capturedDataUri = picked); // Perbarui state lokal dan gambar ulang tampilan layar
    }
  }

  /// Mengirim foto kondisi alat dari kamera dan memajukan status transaksi.
  Future<void> _submitKondisi(RentalTransaction tx) async { // Fungsi asynchronous yang mengembalikan Future
    if (_capturedDataUri == null || _capturedDataUri!.isEmpty) { // Wajib ambil foto kondisi sebelum simpan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar( // Inisialisasi nilai variabel
          content: Text( // Tampilkan widget teks di layar
            'Silakan ambil foto kamera atau pilih foto kondisi alat dari perangkat terlebih dahulu.', // Eksekusi pernyataan/properti program
          ),
        ),
      );
      return; // Eksekusi pernyataan/properti program
    }

    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final nextStage = tx.status.nextRentalStage; // Tentukan tahap status berikutnya (disewa / dikembalikan)
    if (nextStage == null) return; // Pengecekan kondisi percabangan

    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.advanceTransactionWithPhoto( // Simpan foto ke riwayat_kondisi & majukan status (atau tagih denda jika telat)
        idTransaksi: tx.idTransaksi, // Eksekusi pernyataan/properti program
        fotoBase64: _capturedDataUri!, // Eksekusi pernyataan/properti program
        conditionLabel: _kondisi, // Eksekusi pernyataan/properti program
        catatan: _catatanCtrl.text, // Eksekusi pernyataan/properti program
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar( // Eksekusi pernyataan/properti program
          content: Text( // Tampilkan widget teks di layar
            'Riwayat kondisi #${tx.code} tersimpan & otomatis tampil real-time di akun Penyewa!', // Eksekusi pernyataan/properti program
          ),
        ),
      );
      Navigator.pop(context); // Kembali ke halaman sebelumnya setelah tersimpan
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
    final adminName = state.currentUser?.name ?? 'Admin'; // Inisialisasi nilai adminName
    final tx = state.findTransaction(state.selectedTransactionId) ?? // Cari data transaksi yang sedang dipilih
        (state.conditionPhotoQueue.isNotEmpty // Eksekusi pernyataan/properti program
            ? state.conditionPhotoQueue.first // Eksekusi pernyataan/properti program
            : null); // Eksekusi pernyataan/properti program

    if (tx == null) { // Pengecekan kondisi percabangan
      return Scaffold( // Kembalikan struktur halaman Scaffold
        body: Center( // Eksekusi pernyataan/properti program
          child: TextButton( // Widget anak di dalam pembungkus ini
            onPressed: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
            child: const Text('Kembali ke Admin'), // Tampilkan widget teks di layar
          ),
        ),
      );
    }

    final nextStage = tx.status.nextRentalStage; // Inisialisasi nilai nextStage
    final submitLabel = tx.status == TxStatus.dipesan // Inisialisasi nilai submitLabel
        ? 'Simpan Foto & Ubah ke Disewa' // Eksekusi pernyataan/properti program
        : nextStage == TxStatus.dikembalikan // Eksekusi pernyataan/properti program
            ? (tx.isOverdue // Eksekusi pernyataan/properti program
                ? 'Simpan Foto & Tagih Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})' // Format angka nominal menjadi format mata uang Rupiah
                : 'Simpan Foto & Ubah ke Dikembalikan') // Eksekusi pernyataan/properti program
            : 'Status Sudah Selesai'; // Eksekusi pernyataan/properti program

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Foto Kondisi Alat', // Judul utama yang ditampilkan
        subtitle: 'Sewa #${tx.code} · $adminName', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            clipBehavior: Clip.antiAlias, // Eksekusi pernyataan/properti program
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              children: [ // Daftar widget anak di dalam tata letak ini
                if (_capturedDataUri != null) // Pengecekan kondisi percabangan
                  TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                    source: _capturedDataUri!, // Eksekusi pernyataan/properti program
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 224, // Pengaturan ukuran lebar/tinggi elemen
                  )
                else // Eksekusi pernyataan/properti program
                  Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                    height: 200, // Pengaturan ukuran lebar/tinggi elemen
                    color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Icon( // Tampilkan ikon Material di layar
                          Icons.add_a_photo_outlined, // Eksekusi pernyataan/properti program
                          size: 42, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                        ),
                        const SizedBox(height: 8), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          'Ambil foto kondisi ${tx.summaryTitle}', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding( // Beri jarak ruang di sekeliling widget anak
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                              icon: Icons.photo_camera_outlined, // Ikon pendukung pada komponen
                              label: 'Kamera', // Teks label yang ditampilkan pada komponen
                              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                                horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                                vertical: 10, // Eksekusi pernyataan/properti program
                              ),
                              onTap: () => _pickPhoto(preferCamera: true), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                              icon: Icons.photo_library_outlined, // Ikon pendukung pada komponen
                              label: 'Galeri / File', // Teks label yang ditampilkan pada komponen
                              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                                horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                                vertical: 10, // Eksekusi pernyataan/properti program
                              ),
                              onTap: () => _pickPhoto(preferCamera: false), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        'Status Kondisi:', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                      Wrap( // Eksekusi pernyataan/properti program
                        spacing: 6, // Eksekusi pernyataan/properti program
                        children: _kondisiOptions.map((opt) { // Daftar widget anak di dalam tata letak ini
                          final selected = _kondisi == opt; // Inisialisasi nilai selected
                          return ChoiceChip( // Kembalikan hasil widget/nilai dari fungsi ini
                            label: Text(opt), // Tampilkan widget teks di layar
                            selected: selected, // Eksekusi pernyataan/properti program
                            labelStyle: TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                              color: selected // Pengaturan warna elemen
                                  ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                                  : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                            ),
                            selectedColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                            backgroundColor: // Eksekusi pernyataan/properti program
                                TaniSewaColors.surfaceContainerLow, // Eksekusi pernyataan/properti program
                            visualDensity: VisualDensity.compact, // Eksekusi pernyataan/properti program
                            onSelected: (_) => setState(() => _kondisi = opt), // Perbarui state lokal dan gambar ulang tampilan layar
                          );
                        }).toList(), // Eksekusi pernyataan/properti program
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        'Catatan Pemeriksaan (tersimpan di tabel riwayat_kondisi):', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                      TextField( // Kolom input teks yang dapat diketik pengguna
                        controller: _catatanCtrl, // Hubungkan input dengan controller teks
                        maxLines: 2, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                        decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                          hintText: // Eksekusi pernyataan/properti program
                              'Contoh: Mesin menyala normal, oli penuh, pisau lengkap', // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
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
                  'Ubah Status Bertahap', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Container( // Wadah pembungkus dengan padding, warna latar, atau border
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                  decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                    color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                    borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                  ),
                  child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      TaniSewaBadge.forTxStatus(tx.status), // Label badge status berwarna
                      Icon( // Tampilkan ikon Material di layar
                        Icons.arrow_forward_rounded, // Eksekusi pernyataan/properti program
                        size: 20, // Eksekusi pernyataan/properti program
                        color: TaniSewaColors.primary, // Pengaturan warna elemen
                      ),
                      TaniSewaBadge.forTxStatus( // Label badge status berwarna
                        nextStage ?? TxStatus.dikembalikan, // Eksekusi pernyataan/properti program
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Foto dan status terbaru akan langsung tampil secara real-time di halaman Riwayat milik Penyewa tanpa perlu refresh.', // Eksekusi pernyataan/properti program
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
          label: submitLabel, // Teks label yang ditampilkan pada komponen
          loading: state.isBusy, // Eksekusi pernyataan/properti program
          onTap: nextStage == null ? null : () => _submitKondisi(tx), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        ),
      ),
    );
  }
}
