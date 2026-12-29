part of 'keranjang_checkout_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Ajukan Sewa: pilih tanggal sewa, alamat lahan & kirim pesanan.
// ============================================================================

class AjukanSewaScreen extends StatefulWidget { // Definisi class AjukanSewaScreen
  const AjukanSewaScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<AjukanSewaScreen> createState() => _AjukanSewaScreenState(); // Eksekusi pernyataan/properti program
}

class _AjukanSewaScreenState extends State<AjukanSewaScreen> { // Definisi class _AjukanSewaScreenState
  late DateTime _tglSewa; // Eksekusi pernyataan/properti program
  late DateTime _tglKembali; // Eksekusi pernyataan/properti program
  final TextEditingController _phoneCtrl = TextEditingController(); // Inisialisasi nilai _phoneCtrl
  final TextEditingController _addressCtrl = TextEditingController(); // Inisialisasi nilai _addressCtrl
  bool _initialized = false; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    final now = DateTime.now(); // Inisialisasi nilai now
    _tglSewa = DateTime(now.year, now.month, now.day); // Eksekusi pernyataan/properti program
    _tglKembali = _tglSewa.add(const Duration(days: 2)); // Eksekusi pernyataan/properti program
  }

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    if (!_initialized) { // Pengecekan kondisi percabangan
      final user = TaniSewaScope.of(context).currentUser; // Ambil akses state global TaniSewaState
      if (user != null) { // Pengecekan kondisi percabangan
        _phoneCtrl.text = user.phone; // Eksekusi pernyataan/properti program
        _addressCtrl.text = user.address; // Eksekusi pernyataan/properti program
      }
      _initialized = true; // Eksekusi pernyataan/properti program
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _phoneCtrl.dispose(); // Bebaskan memori controller/timer
    _addressCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  int get _durationDays { // Eksekusi pernyataan/properti program
    final diff = _tglKembali.difference(_tglSewa).inDays; // Inisialisasi nilai diff
    return diff > 0 ? diff : 1; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> _pickDate({required bool isStart}) async { // Fungsi asynchronous yang mengembalikan Future
    final initial = isStart ? _tglSewa : _tglKembali; // Inisialisasi nilai initial
    final picked = await showDatePicker( // Inisialisasi nilai picked
      context: context, // Eksekusi pernyataan/properti program
      initialDate: initial, // Eksekusi pernyataan/properti program
      firstDate: DateTime(2024), // Eksekusi pernyataan/properti program
      lastDate: DateTime(2032), // Eksekusi pernyataan/properti program
    );
    if (picked == null) return; // Pengecekan kondisi percabangan
    setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
      if (isStart) { // Pengecekan kondisi percabangan
        _tglSewa = picked; // Eksekusi pernyataan/properti program
        if (!_tglKembali.isAfter(_tglSewa)) { // Pengecekan kondisi percabangan
          _tglKembali = _tglSewa.add(const Duration(days: 1)); // Eksekusi pernyataan/properti program
        }
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        _tglKembali = picked.isAfter(_tglSewa) // Eksekusi pernyataan/properti program
            ? picked // Eksekusi pernyataan/properti program
            : _tglSewa.add(const Duration(days: 1)); // Eksekusi pernyataan/properti program
      }
    });
  }

  /// Memvalidasi form pengajuan sewa lalu menyimpan transaksi baru ke database.
  Future<void> _submitOrder() async { // Fungsi asynchronous yang mengembalikan Future
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    if (state.pendingCheckoutItems.isEmpty) { // Tolak jika belum ada item yang dipilih
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Tidak ada item yang dipilih untuk disewa.')), // Inisialisasi nilai variabel
      );
      return; // Eksekusi pernyataan/properti program
    }
    if (_phoneCtrl.text.trim().isEmpty || _addressCtrl.text.trim().isEmpty) { // Wajib isi nomor HP & alamat lahan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar( // Inisialisasi nilai variabel
          content: Text('Mohon lengkapi Nomor HP dan Alamat Lahan / Pengiriman.'), // Tampilkan widget teks di layar
        ),
      );
      return; // Eksekusi pernyataan/properti program
    }

    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.submitRentalOrder( // Kirim pengajuan sewa ke server & potong stok alat
        startDate: _tglSewa, // Eksekusi pernyataan/properti program
        endDate: _tglKembali, // Eksekusi pernyataan/properti program
        phone: _phoneCtrl.text, // Eksekusi pernyataan/properti program
        address: _addressCtrl.text, // Eksekusi pernyataan/properti program
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.pembayaran); // Lanjut ke halaman Pembayaran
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
    final tenantName = state.currentUser?.name ?? 'Penyewa'; // Inisialisasi nilai tenantName
    final items = state.pendingCheckoutItems; // Inisialisasi nilai items
    final dailyRate = items.fold<int>(0, (acc, e) => acc + e.dailySubtotal); // Inisialisasi nilai dailyRate
    final totalCost = dailyRate * _durationDays; // Inisialisasi nilai totalCost

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Ajukan Sewa', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
        actions: const [ // Eksekusi pernyataan/properti program
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'), // Eksekusi pernyataan/properti program
        ],
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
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
                Text('Item Disewa', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                for (final item in items) // Perulangan untuk memproses setiap item dalam daftar
                  Padding( // Beri jarak ruang di sekeliling widget anak
                    padding: const EdgeInsets.symmetric(vertical: 2), // Pengaturan jarak isi di dalam elemen
                    child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                          child: Text( // Tampilkan widget teks di layar
                            '${item.quantity}x ${item.name}', // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                          ),
                        ),
                        const SizedBox(width: 8), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '${TaniSewaFormatters.rupiah(item.dailySubtotal)}/hr', // Format angka nominal menjadi format mata uang Rupiah
                          style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.primary, // Pengaturan warna elemen
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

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
                  'Tanggal & Lama Pinjam', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: _DateFieldBox( // Widget anak di dalam pembungkus ini
                        label: 'Tanggal Sewa', // Teks label yang ditampilkan pada komponen
                        date: _tglSewa, // Eksekusi pernyataan/properti program
                        onTap: () => _pickDate(isStart: true), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: _DateFieldBox( // Widget anak di dalam pembungkus ini
                        label: 'Rencana Kembali', // Teks label yang ditampilkan pada komponen
                        date: _tglKembali, // Eksekusi pernyataan/properti program
                        onTap: () => _pickDate(isStart: false), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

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
                Text('Data Penyewa', style: TaniSewaTextStyles.titleMd), // Tampilkan widget teks di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Nomor HP Penyewa', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _phoneCtrl, // Hubungkan input dengan controller teks
                  keyboardType: TextInputType.phone, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                  ),
                  decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: 'Contoh: 0812-3456-7890', // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Alamat Pengiriman / Lahan', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _addressCtrl, // Hubungkan input dengan controller teks
                  maxLines: 2, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: 'Masukkan alamat lengkap atau lokasi lahan', // Eksekusi pernyataan/properti program
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              children: [ // Daftar widget anak di dalam tata letak ini
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Penyewa', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Text(tenantName, style: TaniSewaTextStyles.labelLg), // Tampilkan widget teks di layar
                  ],
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Text( // Tampilkan widget teks di layar
                      'Lama Pinjam', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    Text( // Tampilkan widget teks di layar
                      '$_durationDays Hari', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                const Divider(height: 1), // Inisialisasi nilai variabel
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        'Total Biaya', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    const SizedBox(width: 8), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.rupiah(totalCost), // Format angka nominal menjadi format mata uang Rupiah
                      style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.primary, // Pengaturan warna elemen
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
        child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
          label: 'Lanjut ke Pembayaran', // Teks label yang ditampilkan pada komponen
          loading: state.isBusy, // Eksekusi pernyataan/properti program
          onTap: _submitOrder, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget { // Definisi class _DateFieldBox
  final String label; // Inisialisasi nilai variabel
  final DateTime date; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _DateFieldBox({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.date, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Column( // Kembalikan hasil widget/nilai dari fungsi ini
      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
      children: [ // Daftar widget anak di dalam tata letak ini
        Text( // Tampilkan widget teks di layar
          label, // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
          ),
        ),
        const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
        Material( // Eksekusi pernyataan/properti program
          color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
          shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
            borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
            side: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
          ),
          child: InkWell( // Widget anak di dalam pembungkus ini
            borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
            onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            child: Padding( // Beri jarak ruang di sekeliling widget anak
              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                vertical: 10, // Eksekusi pernyataan/properti program
              ),
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: Text( // Tampilkan widget teks di layar
                      TaniSewaFormatters.tanggalPendek(date), // Format tanggal/waktu ke format Indonesia
                      maxLines: 1, // Eksekusi pernyataan/properti program
                      overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ),
                  const SizedBox(width: 4), // Inisialisasi nilai variabel
                  Icon( // Tampilkan ikon Material di layar
                    Icons.calendar_today_outlined, // Eksekusi pernyataan/properti program
                    size: 15, // Eksekusi pernyataan/properti program
                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Pembayaran & Upload Bukti Pembayaran (`/pembayaran`)
/// Sesuai Use Case ("Upload Bukti Pembayaran") & ERD (`transaksi_sewa.bukti_bayar`).
