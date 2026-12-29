part of 'admin_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Master Data & Form CRUD: tambah, ubah, dan hapus alat/paket sewa.
// ============================================================================

class MasterDataScreen extends StatefulWidget { // Definisi class MasterDataScreen
  const MasterDataScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<MasterDataScreen> createState() => _MasterDataScreenState(); // Eksekusi pernyataan/properti program
}

class _MasterDataScreenState extends State<MasterDataScreen> { // Definisi class _MasterDataScreenState
  Future<void> _confirmDelete(CatalogItem item) async { // Fungsi asynchronous yang mengembalikan Future
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final ok = await showDialog<bool>( // Inisialisasi nilai ok
      context: context, // Eksekusi pernyataan/properti program
      builder: (ctx) => AlertDialog( // Eksekusi pernyataan/properti program
        backgroundColor: TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
        title: const Text('Hapus Data Master?'), // Tampilkan widget teks di layar
        content: Text( // Tampilkan widget teks di layar
          'Hapus "${item.name}" dari database MySQL TaniSewa?', // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
        ),
        actions: [ // Eksekusi pernyataan/properti program
          TextButton( // Eksekusi pernyataan/properti program
            onPressed: () => Navigator.pop(ctx, false), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
            child: const Text('Batal'), // Tampilkan widget teks di layar
          ),
          FilledButton( // Eksekusi pernyataan/properti program
            style: FilledButton.styleFrom( // Pengaturan gaya huruf, ukuran, dan warna teks
              backgroundColor: TaniSewaColors.error, // Eksekusi pernyataan/properti program
            ),
            onPressed: () => Navigator.pop(ctx, true), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
            child: const Text('Hapus'), // Tampilkan widget teks di layar
          ),
        ],
      ),
    );
    if (ok == true) { // Pengecekan kondisi percabangan
      try { // Blok eksekusi yang dijaga agar error bisa ditangani
        await state.deleteMasterCatalogItem(item); // Tunggu proses asynchronous hingga selesai
      } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
        if (!mounted) return; // Pengecekan kondisi percabangan
        ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
          SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
        );
      }
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final adminName = state.currentUser?.name ?? 'Admin'; // Inisialisasi nilai adminName
    final activeTab = state.selectedMasterTab; // Inisialisasi nilai activeTab
    final alatItems = state.alatList; // Inisialisasi nilai alatItems
    final paketItems = state.paketList; // Inisialisasi nilai paketItems
    final visibleList = // Inisialisasi nilai visibleList
        activeTab == ItemType.alat ? alatItems : paketItems; // Eksekusi pernyataan/properti program

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Master Data', // Judul utama yang ditampilkan
        subtitle: '$adminName · Admin', // Judul utama yang ditampilkan
        actions: _buildAdminTopActions(context, state), // Eksekusi pernyataan/properti program
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: state.refreshKatalog, // Eksekusi pernyataan/properti program
        child: ListView( // Daftar konten yang dapat digulir (scroll)
          physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
            vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          ),
          children: [ // Daftar widget anak di dalam tata letak ini
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
                  child: SingleChildScrollView( // Widget anak di dalam pembungkus ini
                    scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
                    child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs), // Pengaturan jarak isi di dalam elemen
                      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                        color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
                      ),
                      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                        children: [ // Daftar widget anak di dalam tata letak ini
                          _MasterTabButton( // Eksekusi pernyataan/properti program
                            label: 'Alat (${alatItems.length})', // Teks label yang ditampilkan pada komponen
                            active: activeTab == ItemType.alat, // Eksekusi pernyataan/properti program
                            onTap: () => setState( // Perbarui state lokal dan gambar ulang tampilan layar
                              () => state.selectedMasterTab = ItemType.alat, // Eksekusi pernyataan/properti program
                            ),
                          ),
                          const SizedBox(width: 4), // Inisialisasi nilai variabel
                          _MasterTabButton( // Eksekusi pernyataan/properti program
                            label: 'Paket (${paketItems.length})', // Teks label yang ditampilkan pada komponen
                            active: activeTab == ItemType.paket, // Eksekusi pernyataan/properti program
                            onTap: () => setState( // Perbarui state lokal dan gambar ulang tampilan layar
                              () => state.selectedMasterTab = ItemType.paket, // Eksekusi pernyataan/properti program
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
                TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                  icon: Icons.add_rounded, // Ikon pendukung pada komponen
                  label: 'Tambah', // Teks label yang ditampilkan pada komponen
                  expand: false, // Eksekusi pernyataan/properti program
                  padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                    horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                    vertical: 9, // Eksekusi pernyataan/properti program
                  ),
                  onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    state.editingCatalogItem = null; // Eksekusi pernyataan/properti program
                    state.initialFormItemType = activeTab; // Eksekusi pernyataan/properti program
                    Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                      context, // Eksekusi pernyataan/properti program
                      TaniSewaRoutes.adminMasterForm, // Eksekusi pernyataan/properti program
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            for (int i = 0; i < visibleList.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
              if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // Pengecekan kondisi percabangan
              _MasterItemCard( // Eksekusi pernyataan/properti program
                item: visibleList[i], // Eksekusi pernyataan/properti program
                onEdit: () { // Eksekusi pernyataan/properti program
                  state.editingCatalogItem = visibleList[i]; // Eksekusi pernyataan/properti program
                  state.initialFormItemType = visibleList[i].type; // Eksekusi pernyataan/properti program
                  Navigator.pushNamed(context, TaniSewaRoutes.adminMasterForm); // Navigasi berpindah ke halaman tujuan
                },
                onDelete: () => _confirmDelete(visibleList[i]), // Eksekusi pernyataan/properti program
              ),
            ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 1, // Eksekusi pernyataan/properti program
        badgeCount: state.adminActionQueue.length, // Eksekusi pernyataan/properti program
        onSelect: (idx) => _handleAdminBottomNav(context, 1, idx), // Eksekusi pernyataan/properti program
      ),
    );
  }
}

class _MasterTabButton extends StatelessWidget { // Definisi class _MasterTabButton
  final String label; // Inisialisasi nilai variabel
  final bool active; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _MasterTabButton({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.active, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: active ? TaniSewaColors.primary : Colors.transparent, // Pengaturan warna elemen
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
            vertical: 6, // Eksekusi pernyataan/properti program
          ),
          child: Text( // Tampilkan widget teks di layar
            label, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              color: active // Pengaturan warna elemen
                  ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                  : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
            ),
          ),
        ),
      ),
    );
  }
}

class _MasterItemCard extends StatelessWidget { // Definisi class _MasterItemCard
  final CatalogItem item; // Inisialisasi nilai variabel
  final VoidCallback onEdit; // Inisialisasi nilai variabel
  final VoidCallback onDelete; // Inisialisasi nilai variabel

  const _MasterItemCard({ // Inisialisasi nilai variabel
    required this.item, // Parameter properti yang diterima oleh class ini
    required this.onEdit, // Parameter properti yang diterima oleh class ini
    required this.onDelete, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final isPaket = item.type == ItemType.paket; // Inisialisasi nilai isPaket

    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
        border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
            source: item.imageSource, // Eksekusi pernyataan/properti program
            fallbackCategory: item.category, // Eksekusi pernyataan/properti program
            width: 64, // Pengaturan ukuran lebar/tinggi elemen
            height: 64, // Pengaturan ukuran lebar/tinggi elemen
            borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
          ),
          const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        item.name, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    const SizedBox(width: 6), // Inisialisasi nilai variabel
                    TaniSewaBadge( // Label badge status berwarna
                      label: isPaket // Teks label yang ditampilkan pada komponen
                          ? '${item.durasiHari} Hari' // Eksekusi pernyataan/properti program
                          : 'Stok: ${item.stock}', // Eksekusi pernyataan/properti program
                      tone: isPaket // Eksekusi pernyataan/properti program
                          ? BadgeTone.success // Eksekusi pernyataan/properti program
                          : (item.stock > 2 // Eksekusi pernyataan/properti program
                              ? BadgeTone.success // Eksekusi pernyataan/properti program
                              : (item.stock > 0 // Eksekusi pernyataan/properti program
                                  ? BadgeTone.warning // Eksekusi pernyataan/properti program
                                  : BadgeTone.error)), // Eksekusi pernyataan/properti program
                    ),
                  ],
                ),
                const SizedBox(height: 2), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  item.category, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: 2), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  isPaket && item.durasiHari > 1 // Eksekusi pernyataan/properti program
                      ? '${TaniSewaFormatters.rupiah(item.pricePerDay)}/${item.durasiHari} hari' // Format angka nominal menjadi format mata uang Rupiah
                      : '${TaniSewaFormatters.rupiah(item.pricePerDay)}/hari', // Format angka nominal menjadi format mata uang Rupiah
                  style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: 6), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    InkWell( // Eksekusi pernyataan/properti program
                      onTap: onEdit, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      borderRadius: BorderRadius.circular(4), // Pembulatan sudut kotak
                      child: Padding( // Beri jarak ruang di sekeliling widget anak
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          vertical: 2, // Eksekusi pernyataan/properti program
                          horizontal: 2, // Eksekusi pernyataan/properti program
                        ),
                        child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                          mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                          children: [ // Daftar widget anak di dalam tata letak ini
                            Icon( // Tampilkan ikon Material di layar
                              Icons.edit_outlined, // Eksekusi pernyataan/properti program
                              size: 16, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.primary, // Pengaturan warna elemen
                            ),
                            const SizedBox(width: 4), // Inisialisasi nilai variabel
                            Text( // Tampilkan widget teks di layar
                              'Ubah', // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.primary, // Pengaturan warna elemen
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                    InkWell( // Eksekusi pernyataan/properti program
                      onTap: onDelete, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      borderRadius: BorderRadius.circular(4), // Pembulatan sudut kotak
                      child: Padding( // Beri jarak ruang di sekeliling widget anak
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          vertical: 2, // Eksekusi pernyataan/properti program
                          horizontal: 2, // Eksekusi pernyataan/properti program
                        ),
                        child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                          mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                          children: [ // Daftar widget anak di dalam tata letak ini
                            Icon( // Tampilkan ikon Material di layar
                              Icons.delete_outline_rounded, // Eksekusi pernyataan/properti program
                              size: 16, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.error, // Pengaturan warna elemen
                            ),
                            const SizedBox(width: 4), // Inisialisasi nilai variabel
                            Text( // Tampilkan widget teks di layar
                              'Hapus', // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.error, // Pengaturan warna elemen
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Form Tambah / Ubah Master Alat & Paket (`/admin/master/form`)
class FormMasterDataScreen extends StatefulWidget { // Definisi class FormMasterDataScreen
  const FormMasterDataScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<FormMasterDataScreen> createState() => _FormMasterDataScreenState(); // Eksekusi pernyataan/properti program
}

class _FormMasterDataScreenState extends State<FormMasterDataScreen> { // Definisi class _FormMasterDataScreenState
  bool _initialized = false; // Eksekusi pernyataan/properti program
  int? _existingDbId; // Eksekusi pernyataan/properti program
  ItemType _jenis = ItemType.alat; // Eksekusi pernyataan/properti program
  int? _selectedIdKategori; // Eksekusi pernyataan/properti program
  String _imageSource = ''; // Eksekusi pernyataan/properti program

  final TextEditingController _nameCtrl = TextEditingController(); // Inisialisasi nilai _nameCtrl
  final TextEditingController _stockOrDurasiCtrl = TextEditingController(); // Inisialisasi nilai _stockOrDurasiCtrl
  final TextEditingController _priceCtrl = TextEditingController(); // Inisialisasi nilai _priceCtrl
  final TextEditingController _descCtrl = TextEditingController(); // Inisialisasi nilai _descCtrl

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    if (!_initialized) { // Pengecekan kondisi percabangan
      final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
      final kats = state.kategoriList; // Inisialisasi nilai kats
      final defaultKatId = kats.isNotEmpty ? kats.first.idKategori : 1; // Inisialisasi nilai defaultKatId
      final editing = state.editingCatalogItem; // Inisialisasi nilai editing

      if (editing != null) { // Pengecekan kondisi percabangan
        _existingDbId = editing.dbId; // Eksekusi pernyataan/properti program
        _jenis = editing.type; // Eksekusi pernyataan/properti program
        _selectedIdKategori = editing.idKategori ?? defaultKatId; // Eksekusi pernyataan/properti program
        _imageSource = editing.imageSource; // Eksekusi pernyataan/properti program
        _nameCtrl.text = editing.name; // Eksekusi pernyataan/properti program
        _stockOrDurasiCtrl.text = editing.type == ItemType.paket // Eksekusi pernyataan/properti program
            ? '${editing.durasiHari}' // Eksekusi pernyataan/properti program
            : '${editing.stock}'; // Eksekusi pernyataan/properti program
        _priceCtrl.text = '${editing.pricePerDay}'; // Eksekusi pernyataan/properti program
        _descCtrl.text = editing.description; // Eksekusi pernyataan/properti program
      } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
        _jenis = state.initialFormItemType; // Eksekusi pernyataan/properti program
        _selectedIdKategori = defaultKatId; // Eksekusi pernyataan/properti program
        _imageSource = ''; // Eksekusi pernyataan/properti program
        _nameCtrl.text = ''; // Eksekusi pernyataan/properti program
        _stockOrDurasiCtrl.text = _jenis == ItemType.paket ? '1' : '4'; // Eksekusi pernyataan/properti program
        _priceCtrl.text = '150000'; // Eksekusi pernyataan/properti program
        _descCtrl.text = ''; // Eksekusi pernyataan/properti program
      }
      _initialized = true; // Eksekusi pernyataan/properti program
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _nameCtrl.dispose(); // Bebaskan memori controller/timer
    _stockOrDurasiCtrl.dispose(); // Bebaskan memori controller/timer
    _priceCtrl.dispose(); // Bebaskan memori controller/timer
    _descCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  String _selectedCategoryName(List<KategoriAlat> kats) { // Eksekusi pernyataan/properti program
    for (final k in kats) { // Perulangan untuk memproses setiap item dalam daftar
      if (k.idKategori == _selectedIdKategori) return k.namaKategori; // Pengecekan kondisi percabangan
    }
    return 'Olah Tanah'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  Future<void> _simpan() async { // Fungsi asynchronous yang mengembalikan Future
    if (_nameCtrl.text.trim().isEmpty) { // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Mohon isi Nama Alat / Paket.')), // Inisialisasi nilai variabel
      );
      return; // Eksekusi pernyataan/properti program
    }
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0; // Inisialisasi nilai price
    if (price <= 0) { // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        const SnackBar(content: Text('Masukkan tarif sewa yang valid (> Rp 0).')), // Inisialisasi nilai variabel
      );
      return; // Eksekusi pernyataan/properti program
    }

    final stockOrDurasi = int.tryParse(_stockOrDurasiCtrl.text.trim()) ?? 1; // Inisialisasi nilai stockOrDurasi
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState

    // If Admin creates a new product without uploading a custom file, assign a real
    // category product photo automatically so it always has a real photograph in MySQL!
    String? gambarPayload = _imageSource.isNotEmpty ? _imageSource : null; // Eksekusi pernyataan/properti program
    if (gambarPayload == null && _existingDbId == null) { // Pengecekan kondisi percabangan
      final catName = _selectedCategoryName(state.kategoriList); // Inisialisasi nilai catName
      final assetPath = TaniSewaSmartImage.categoryFallbackAsset(catName); // Inisialisasi nilai assetPath
      gambarPayload = 'uploads/master/${assetPath.split('/').last}'; // Eksekusi pernyataan/properti program
    }

    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await state.saveMasterCatalogItem( // Tunggu proses asynchronous hingga selesai
        existingDbId: _existingDbId, // Eksekusi pernyataan/properti program
        type: _jenis, // Eksekusi pernyataan/properti program
        idKategori: _selectedIdKategori ?? 1, // Eksekusi pernyataan/properti program
        name: _nameCtrl.text, // Eksekusi pernyataan/properti program
        stockOrDurasi: stockOrDurasi, // Eksekusi pernyataan/properti program
        price: price, // Eksekusi pernyataan/properti program
        description: _descCtrl.text, // Eksekusi pernyataan/properti program
        gambarDataOrPath: gambarPayload, // Eksekusi pernyataan/properti program
      );
      if (!mounted) return; // Pengecekan kondisi percabangan
      Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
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
    final kats = state.kategoriList; // Inisialisasi nilai kats
    final catName = _selectedCategoryName(kats); // Inisialisasi nilai catName

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: _existingDbId != null // Judul utama yang ditampilkan
            ? 'Ubah Data Master' // Eksekusi pernyataan/properti program
            : 'Tambah Alat / Paket', // Eksekusi pernyataan/properti program
        subtitle: '$adminName · Admin', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
      ),
      body: ListView( // Daftar konten yang dapat digulir (scroll)
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
        ),
        children: [ // Daftar widget anak di dalam tata letak ini
          if (_existingDbId == null) ...[ // Pengecekan kondisi percabangan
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
                    'Jenis Data', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: _JenisRadioTile( // Widget anak di dalam pembungkus ini
                          label: 'Master Alat', // Teks label yang ditampilkan pada komponen
                          selected: _jenis == ItemType.alat, // Eksekusi pernyataan/properti program
                          onTap: () => setState(() => _jenis = ItemType.alat), // Perbarui state lokal dan gambar ulang tampilan layar
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: _JenisRadioTile( // Widget anak di dalam pembungkus ini
                          label: 'Master Paket', // Teks label yang ditampilkan pada komponen
                          selected: _jenis == ItemType.paket, // Eksekusi pernyataan/properti program
                          onTap: () => setState(() => _jenis = ItemType.paket), // Perbarui state lokal dan gambar ulang tampilan layar
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          ],

          // Foto Alat / Paket (`gambar`)
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                  source: _imageSource, // Eksekusi pernyataan/properti program
                  fallbackCategory: catName, // Eksekusi pernyataan/properti program
                  width: 80, // Pengaturan ukuran lebar/tinggi elemen
                  height: 80, // Pengaturan ukuran lebar/tinggi elemen
                  borderRadius: TaniSewaRadius.def, // Pembulatan sudut kotak
                  showBorder: true, // Eksekusi pernyataan/properti program
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Text( // Tampilkan widget teks di layar
                        _jenis == ItemType.paket ? 'Foto Paket' : 'Foto Alat', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                      const SizedBox(height: 6), // Inisialisasi nilai variabel
                      TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                        icon: Icons.upload_rounded, // Ikon pendukung pada komponen
                        label: 'Unggah Foto dari Perangkat', // Teks label yang ditampilkan pada komponen
                        textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                          vertical: 8, // Eksekusi pernyataan/properti program
                        ),
                        onTap: () async { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          final picked = await pickDevicePhotoAsDataUri( // Inisialisasi nilai picked
                            context, // Eksekusi pernyataan/properti program
                          );
                          if (picked != null) { // Pengecekan kondisi percabangan
                            setState(() => _imageSource = picked); // Perbarui state lokal dan gambar ulang tampilan layar
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

          // Detail Input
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
                  _jenis == ItemType.paket ? 'Nama Paket Sewa' : 'Nama Alat', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _nameCtrl, // Hubungkan input dengan controller teks
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  decoration: InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: _jenis == ItemType.paket // Eksekusi pernyataan/properti program
                        ? 'Contoh: Paket Panen Padi' // Eksekusi pernyataan/properti program
                        : 'Contoh: Traktor Quick G1000', // Eksekusi pernyataan/properti program
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Text( // Tampilkan widget teks di layar
                            'Kategori', // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                          if (kats.isNotEmpty) // Pengecekan kondisi percabangan
                            DropdownButtonFormField<int>( // Eksekusi pernyataan/properti program
                              initialValue: kats.any( // Eksekusi pernyataan/properti program
                                (k) => k.idKategori == _selectedIdKategori, // Eksekusi pernyataan/properti program
                              )
                                  ? _selectedIdKategori // Eksekusi pernyataan/properti program
                                  : kats.first.idKategori, // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm, // Pengaturan gaya huruf, ukuran, dan warna teks
                              items: kats // Eksekusi pernyataan/properti program
                                  .map( // Eksekusi pernyataan/properti program
                                    (k) => DropdownMenuItem<int>( // Eksekusi pernyataan/properti program
                                      value: k.idKategori, // Eksekusi pernyataan/properti program
                                      child: Text(k.namaKategori), // Tampilkan widget teks di layar
                                    ),
                                  )
                                  .toList(), // Eksekusi pernyataan/properti program
                              onChanged: (v) { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                                if (v != null) { // Pengecekan kondisi percabangan
                                  setState(() => _selectedIdKategori = v); // Perbarui state lokal dan gambar ulang tampilan layar
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Text( // Tampilkan widget teks di layar
                            _jenis == ItemType.paket // Eksekusi pernyataan/properti program
                                ? 'Durasi Paket (Hari)' // Eksekusi pernyataan/properti program
                                : 'Stok Tersedia', // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                          TextField( // Kolom input teks yang dapat diketik pengguna
                            controller: _stockOrDurasiCtrl, // Hubungkan input dengan controller teks
                            keyboardType: TextInputType.number, // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  _jenis == ItemType.paket // Eksekusi pernyataan/properti program
                      ? 'Harga Paket (Rp)' // Eksekusi pernyataan/properti program
                      : 'Harga Sewa per Hari (Rp)', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _priceCtrl, // Hubungkan input dengan controller teks
                  keyboardType: TextInputType.number, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.monoMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  'Spesifikasi / Isi Paket (pisahkan dengan titik koma ";")', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                TextField( // Kolom input teks yang dapat diketik pengguna
                  controller: _descCtrl, // Hubungkan input dengan controller teks
                  maxLines: 3, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                  decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                    hintText: // Eksekusi pernyataan/properti program
                        'Contoh: Mesin diesel 8.5 HP; Termasuk bajak singkal; Siap operasional', // Eksekusi pernyataan/properti program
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
          icon: Icons.save_outlined, // Ikon pendukung pada komponen
          label: 'Simpan Data ke MySQL', // Teks label yang ditampilkan pada komponen
          loading: state.isBusy, // Eksekusi pernyataan/properti program
          onTap: _simpan, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        ),
      ),
    );
  }
}

class _JenisRadioTile extends StatelessWidget { // Definisi class _JenisRadioTile
  final String label; // Inisialisasi nilai variabel
  final bool selected; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _JenisRadioTile({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.selected, // Parameter properti yang diterima oleh class ini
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
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
            vertical: 10, // Eksekusi pernyataan/properti program
          ),
          child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
            children: [ // Daftar widget anak di dalam tata letak ini
              Icon( // Tampilkan ikon Material di layar
                selected // Eksekusi pernyataan/properti program
                    ? Icons.radio_button_checked_rounded // Eksekusi pernyataan/properti program
                    : Icons.radio_button_off_rounded, // Eksekusi pernyataan/properti program
                size: 18, // Eksekusi pernyataan/properti program
                color: selected // Pengaturan warna elemen
                    ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
                    : TaniSewaColors.outline, // Eksekusi pernyataan/properti program
              ),
              const SizedBox(width: 6), // Inisialisasi nilai variabel
              Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                child: Text(label, style: TaniSewaTextStyles.labelSm), // Tampilkan widget teks di layar
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Verifikasi & Daftar Seluruh Transaksi Admin (`/admin/verifikasi`)
