part of 'keranjang_checkout_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Ajukan Sewa: pilih tanggal sewa, alamat lahan & kirim pesanan.
// ============================================================================

class AjukanSewaScreen extends StatefulWidget { // halaman AjukanSewaScreen
  const AjukanSewaScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<AjukanSewaScreen> createState() => _AjukanSewaScreenState(); // jalankan perintah ini
}

class _AjukanSewaScreenState extends State<AjukanSewaScreen> { // pengatur tampilan untuk AjukanSewaScreen
  late DateTime _tglSewa; // jalankan perintah ini
  late DateTime _tglKembali; // jalankan perintah ini
  final TextEditingController _phoneCtrl = TextEditingController(); // siapkan variabel _phoneCtrl
  final TextEditingController _addressCtrl = TextEditingController(); // siapkan variabel _addressCtrl
  bool _initialized = false; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    final now = DateTime.now(); // siapkan variabel now
    _tglSewa = DateTime(now.year, now.month, now.day); // jalankan perintah ini
    _tglKembali = _tglSewa.add(const Duration(days: 2)); // jalankan perintah ini
  }

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    if (!_initialized) { // cek kondisi sebelum lanjut
      final user = TaniSewaScope.of(context).currentUser; // ambil data aplikasi yang aktif sekarang
      if (user != null) { // cek kalau datanya sudah ada
        _phoneCtrl.text = user.phone; // jalankan perintah ini
        _addressCtrl.text = user.address; // jalankan perintah ini
      }
      _initialized = true; // jalankan perintah ini
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _phoneCtrl.dispose(); // hapus controller supaya memori gak penuh
    _addressCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  int get _durationDays { // jalankan perintah ini
    final diff = _tglKembali.difference(_tglSewa).inDays; // siapkan variabel diff
    return diff > 0 ? diff : 1; // kirim hasil baliknya
  }

  Future<void> _pickDate({required bool isStart}) async { // proses yang menunggu hasil dari server atau perangkat
    final initial = isStart ? _tglSewa : _tglKembali; // siapkan variabel initial
    final picked = await showDatePicker( // siapkan variabel picked
      context: context, // isi nilai untuk context
      initialDate: initial, // isi nilai untuk initialDate
      firstDate: DateTime(2024), // isi nilai untuk firstDate
      lastDate: DateTime(2032), // isi nilai untuk lastDate
    );
    if (picked == null) return; // cek kalau datanya belum ada
    setState(() { // perbarui tampilan layar dengan data baru
      if (isStart) { // cek kondisi sebelum lanjut
        _tglSewa = picked; // jalankan perintah ini
        if (!_tglKembali.isAfter(_tglSewa)) { // cek kondisi sebelum lanjut
          _tglKembali = _tglSewa.add(const Duration(days: 1)); // jalankan perintah ini
        }
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        _tglKembali = picked.isAfter(_tglSewa) // jalankan perintah ini
            ? picked // jalankan perintah ini
            : _tglSewa.add(const Duration(days: 1)); // jalankan perintah ini
      }
    });
  }

  /// Memvalidasi form pengajuan sewa lalu menyimpan transaksi baru ke database.
  Future<void> _submitOrder() async { // proses yang menunggu hasil dari server atau perangkat
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    if (state.pendingCheckoutItems.isEmpty) { // Tolak jika belum ada item yang dipilih
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Tidak ada item yang dipilih untuk disewa.')), // siapkan variabel data
      );
      return; // jalankan perintah ini
    }
    if (_phoneCtrl.text.trim().isEmpty || _addressCtrl.text.trim().isEmpty) { // Wajib isi nomor HP & alamat lahan
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar( // siapkan variabel data
          content: Text('Mohon lengkapi Nomor HP dan Alamat Lahan / Pengiriman.'), // tulisan yang tampil di layar
        ),
      );
      return; // jalankan perintah ini
    }

    try { // coba jalankan proses berikut
      await state.submitRentalOrder( // Kirim pengajuan sewa ke server & potong stok alat
        startDate: _tglSewa, // isi nilai untuk startDate
        endDate: _tglKembali, // isi nilai untuk endDate
        phone: _phoneCtrl.text, // isi nilai untuk phone
        address: _addressCtrl.text, // isi nilai untuk address
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.pembayaran); // Lanjut ke halaman Pembayaran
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
    final tenantName = state.currentUser?.name ?? 'Penyewa'; // siapkan variabel tenantName
    final items = state.pendingCheckoutItems; // siapkan variabel items
    final dailyRate = items.fold<int>(0, (acc, e) => acc + e.dailySubtotal); // siapkan variabel dailyRate
    final totalCost = dailyRate * _durationDays; // siapkan variabel totalCost

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Ajukan Sewa', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
        actions: const [ // isi nilai untuk actions
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'), // isi nilai untuk TaniSewaChatIconButton(tooltip
        ],
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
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
                Text('Item Disewa', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                const SizedBox(height: 6), // siapkan variabel data
                for (final item in items) // ulang untuk semua data di daftar
                  Padding( // beri jarak di sekeliling isi
                    padding: const EdgeInsets.symmetric(vertical: 2), // atur jarak di dalam kotak
                    child: Row( // susun ke samping (kiri ke kanan)
                      children: [ // isi komponen di dalamnya
                        Expanded( // isi sisa ruang yang masih kosong
                          child: Text( // tulisan yang tampil di layar
                            '${item.quantity}x ${item.name}', // teks yang dikirim atau ditampilkan
                            style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                          ),
                        ),
                        const SizedBox(width: 8), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '${TaniSewaFormatters.rupiah(item.dailySubtotal)}/hr', // ubah angka jadi tulisan Rupiah
                          style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.primary, // atur warna
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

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
                  'Tanggal & Lama Pinjam', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: _DateFieldBox( // komponen tunggal di dalamnya
                        label: 'Tanggal Sewa', // tulisan pada tombol/label
                        date: _tglSewa, // isi nilai untuk date
                        onTap: () => _pickDate(isStart: true), // aksi saat tombol ditekan atau diubah
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    Expanded( // isi sisa ruang yang masih kosong
                      child: _DateFieldBox( // komponen tunggal di dalamnya
                        label: 'Rencana Kembali', // tulisan pada tombol/label
                        date: _tglKembali, // isi nilai untuk date
                        onTap: () => _pickDate(isStart: false), // aksi saat tombol ditekan atau diubah
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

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
                Text('Data Penyewa', style: TaniSewaTextStyles.titleMd), // tulisan yang tampil di layar
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Nomor HP Penyewa', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _phoneCtrl, // sambungkan kotak ketik ke penampung teks
                  keyboardType: TextInputType.phone, // isi nilai untuk keyboardType
                  style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                  ),
                  decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: 'Contoh: 0812-3456-7890', // isi nilai untuk hintText
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Alamat Pengiriman / Lahan', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _addressCtrl, // sambungkan kotak ketik ke penampung teks
                  maxLines: 2, // isi nilai untuk maxLines
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                  decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: 'Masukkan alamat lengkap atau lokasi lahan', // isi nilai untuk hintText
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLow, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Column( // susun ke bawah (atas ke bawah)
              children: [ // isi komponen di dalamnya
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Penyewa', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Text(tenantName, style: TaniSewaTextStyles.labelLg), // tulisan yang tampil di layar
                  ],
                ),
                const SizedBox(height: 4), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Text( // tulisan yang tampil di layar
                      'Lama Pinjam', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    Text( // tulisan yang tampil di layar
                      '$_durationDays Hari', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                const Divider(height: 1), // siapkan variabel data
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        'Total Biaya', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    const SizedBox(width: 8), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.rupiah(totalCost), // ubah angka jadi tulisan Rupiah
                      style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.primary, // atur warna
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
        child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
          label: 'Lanjut ke Pembayaran', // tulisan pada tombol/label
          loading: state.isBusy, // isi nilai untuk loading
          onTap: _submitOrder, // aksi saat tombol ditekan atau diubah
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget { // cetakan data _DateFieldBox
  final String label; // siapkan variabel data
  final DateTime date; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _DateFieldBox({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.date, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Column( // kirim hasil baliknya
      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
      children: [ // isi komponen di dalamnya
        Text( // tulisan yang tampil di layar
          label, // jalankan perintah ini
          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
            color: TaniSewaColors.onSurfaceVariant, // atur warna
          ),
        ),
        const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
        Material( // jalankan perintah ini
          color: TaniSewaColors.surfaceContainerLow, // atur warna
          shape: RoundedRectangleBorder( // isi nilai untuk shape
            borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
            side: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
          ),
          child: InkWell( // komponen tunggal di dalamnya
            borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
            onTap: onTap, // aksi saat tombol ditekan atau diubah
            child: Padding( // beri jarak di sekeliling isi
              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                vertical: 10, // isi nilai untuk vertical
              ),
              child: Row( // susun ke samping (kiri ke kanan)
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: Text( // tulisan yang tampil di layar
                      TaniSewaFormatters.tanggalPendek(date), // rapikan format tanggalnya
                      maxLines: 1, // isi nilai untuk maxLines
                      overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                      ),
                    ),
                  ),
                  const SizedBox(width: 4), // siapkan variabel data
                  Icon( // gambar ikon
                    Icons.calendar_today_outlined, // jalankan perintah ini
                    size: 15, // isi nilai untuk size
                    color: TaniSewaColors.primary, // atur warna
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
