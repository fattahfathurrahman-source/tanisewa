part of 'admin_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Master Data & Form CRUD: tambah, ubah, dan hapus alat/paket sewa.
// ============================================================================

class MasterDataScreen extends StatefulWidget { // halaman MasterDataScreen
  const MasterDataScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<MasterDataScreen> createState() => _MasterDataScreenState(); // jalankan perintah ini
}

class _MasterDataScreenState extends State<MasterDataScreen> { // pengatur tampilan untuk MasterDataScreen
  Future<void> _confirmDelete(CatalogItem item) async { // proses yang menunggu hasil dari server atau perangkat
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final ok = await showDialog<bool>( // siapkan variabel ok
      context: context, // isi nilai untuk context
      builder: (ctx) => AlertDialog( // isi nilai untuk builder
        backgroundColor: TaniSewaColors.surfaceContainerLowest, // isi nilai untuk backgroundColor
        title: const Text('Hapus Data Master?'), // tulisan yang tampil di layar
        content: Text( // tulisan yang tampil di layar
          'Hapus "${item.name}" dari database MySQL TaniSewa?', // teks yang dikirim atau ditampilkan
          style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
        ),
        actions: [ // isi nilai untuk actions
          TextButton( // jalankan perintah ini
            onPressed: () => Navigator.pop(ctx, false), // tutup halaman ini dan kembali
            child: const Text('Batal'), // tulisan yang tampil di layar
          ),
          FilledButton( // jalankan perintah ini
            style: FilledButton.styleFrom( // atur bentuk, ukuran, dan warna tulisan
              backgroundColor: TaniSewaColors.error, // isi nilai untuk backgroundColor
            ),
            onPressed: () => Navigator.pop(ctx, true), // tutup halaman ini dan kembali
            child: const Text('Hapus'), // tulisan yang tampil di layar
          ),
        ],
      ),
    );
    if (ok == true) { // cek kondisi sebelum lanjut
      try { // coba jalankan proses berikut
        await state.deleteMasterCatalogItem(item); // tunggu sampai prosesnya selesai
      } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
        if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
        ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
          SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
        );
      }
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final adminName = state.currentUser?.name ?? 'Admin'; // siapkan variabel adminName
    final activeTab = state.selectedMasterTab; // siapkan variabel activeTab
    final alatItems = state.alatList; // siapkan variabel alatItems
    final paketItems = state.paketList; // siapkan variabel paketItems
    final visibleList = // siapkan variabel visibleList
        activeTab == ItemType.alat ? alatItems : paketItems; // jalankan perintah ini

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Master Data', // judul utama
        subtitle: '$adminName · Admin', // judul utama
        actions: _buildAdminTopActions(context, state), // isi nilai untuk actions
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: state.refreshKatalog, // isi nilai untuk onRefresh
        child: ListView( // daftar yang bisa digeser naik-turun
          physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
            vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
          ),
          children: [ // isi komponen di dalamnya
            Row( // susun ke samping (kiri ke kanan)
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Flexible( // biar teksnya gak kepotong di layar
                  child: SingleChildScrollView( // komponen tunggal di dalamnya
                    scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
                    child: Container( // kotak pembungkus tampilan
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs), // atur jarak di dalam kotak
                      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                        color: TaniSewaColors.surfaceContainerLow, // atur warna
                        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
                      ),
                      child: Row( // susun ke samping (kiri ke kanan)
                        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                        children: [ // isi komponen di dalamnya
                          _MasterTabButton( // jalankan perintah ini
                            label: 'Alat (${alatItems.length})', // tulisan pada tombol/label
                            active: activeTab == ItemType.alat, // isi nilai untuk active
                            onTap: () => setState( // perbarui tampilan layar dengan data baru
                              () => state.selectedMasterTab = ItemType.alat, // jalankan perintah ini
                            ),
                          ),
                          const SizedBox(width: 4), // siapkan variabel data
                          _MasterTabButton( // jalankan perintah ini
                            label: 'Paket (${paketItems.length})', // tulisan pada tombol/label
                            active: activeTab == ItemType.paket, // isi nilai untuk active
                            onTap: () => setState( // perbarui tampilan layar dengan data baru
                              () => state.selectedMasterTab = ItemType.paket, // jalankan perintah ini
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
                TaniSewaPrimaryButton( // tombol utama warna coklat bata
                  icon: Icons.add_rounded, // ikon pendukung
                  label: 'Tambah', // tulisan pada tombol/label
                  expand: false, // isi nilai untuk expand
                  padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                    horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                    vertical: 9, // isi nilai untuk vertical
                  ),
                  onTap: () { // aksi saat tombol ditekan atau diubah
                    state.editingCatalogItem = null; // jalankan perintah ini
                    state.initialFormItemType = activeTab; // jalankan perintah ini
                    Navigator.pushNamed( // buka halaman berikutnya
                      context, // jalankan perintah ini
                      TaniSewaRoutes.adminMasterForm, // jalankan perintah ini
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            for (int i = 0; i < visibleList.length; i++) ...[ // ulang untuk semua data di daftar
              if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // cek kondisi sebelum lanjut
              _MasterItemCard( // jalankan perintah ini
                item: visibleList[i], // isi nilai untuk item
                onEdit: () { // isi nilai untuk onEdit
                  state.editingCatalogItem = visibleList[i]; // jalankan perintah ini
                  state.initialFormItemType = visibleList[i].type; // jalankan perintah ini
                  Navigator.pushNamed(context, TaniSewaRoutes.adminMasterForm); // buka halaman berikutnya
                },
                onDelete: () => _confirmDelete(visibleList[i]), // isi nilai untuk onDelete
              ),
            ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // isi nilai untuk bottomBar
        currentIndex: 1, // isi nilai untuk currentIndex
        badgeCount: state.adminActionQueue.length, // isi nilai untuk badgeCount
        onSelect: (idx) => _handleAdminBottomNav(context, 1, idx), // isi nilai untuk onSelect
      ),
    );
  }
}

class _MasterTabButton extends StatelessWidget { // cetakan data _MasterTabButton
  final String label; // siapkan variabel data
  final bool active; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _MasterTabButton({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.active, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: active ? TaniSewaColors.primary : Colors.transparent, // atur warna
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
            vertical: 6, // isi nilai untuk vertical
          ),
          child: Text( // tulisan yang tampil di layar
            label, // jalankan perintah ini
            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
              color: active // atur warna
                  ? TaniSewaColors.onPrimary // jalankan perintah ini
                  : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
            ),
          ),
        ),
      ),
    );
  }
}

class _MasterItemCard extends StatelessWidget { // cetakan data _MasterItemCard
  final CatalogItem item; // siapkan variabel data
  final VoidCallback onEdit; // siapkan variabel data
  final VoidCallback onDelete; // siapkan variabel data

  const _MasterItemCard({ // siapkan variabel data
    required this.item, // data wajib yang diterima bagian ini
    required this.onEdit, // data wajib yang diterima bagian ini
    required this.onDelete, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final isPaket = item.type == ItemType.paket; // siapkan variabel isPaket

    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainerLowest, // atur warna
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
        border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
            source: item.imageSource, // isi nilai untuk source
            fallbackCategory: item.category, // isi nilai untuk fallbackCategory
            width: 64, // atur ukuran lebar atau tinggi
            height: 64, // atur ukuran lebar atau tinggi
            borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
          ),
          const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Row( // susun ke samping (kiri ke kanan)
                  crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        item.name, // jalankan perintah ini
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    const SizedBox(width: 6), // siapkan variabel data
                    TaniSewaBadge( // label kecil penanda status
                      label: isPaket // tulisan pada tombol/label
                          ? '${item.durasiHari} Hari' // jalankan perintah ini
                          : 'Stok: ${item.stock}', // isi nilai untuk 
                      tone: isPaket // isi nilai untuk tone
                          ? BadgeTone.success // jalankan perintah ini
                          : (item.stock > 2 // isi nilai untuk 
                              ? BadgeTone.success // jalankan perintah ini
                              : (item.stock > 0 // isi nilai untuk 
                                  ? BadgeTone.warning // jalankan perintah ini
                                  : BadgeTone.error)), // isi nilai untuk 
                    ),
                  ],
                ),
                const SizedBox(height: 2), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  item.category, // jalankan perintah ini
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                    fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                  ),
                ),
                const SizedBox(height: 2), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  isPaket && item.durasiHari > 1 // jalankan perintah ini
                      ? '${TaniSewaFormatters.rupiah(item.pricePerDay)}/${item.durasiHari} hari' // ubah angka jadi tulisan Rupiah
                      : '${TaniSewaFormatters.rupiah(item.pricePerDay)}/hari', // ubah angka jadi tulisan Rupiah
                  style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.primary, // atur warna
                  ),
                ),
                const SizedBox(height: 6), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    InkWell( // jalankan perintah ini
                      onTap: onEdit, // aksi saat tombol ditekan atau diubah
                      borderRadius: BorderRadius.circular(4), // bikin sudut kotak agak melengkung
                      child: Padding( // beri jarak di sekeliling isi
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          vertical: 2, // isi nilai untuk vertical
                          horizontal: 2, // isi nilai untuk horizontal
                        ),
                        child: Row( // susun ke samping (kiri ke kanan)
                          mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                          children: [ // isi komponen di dalamnya
                            Icon( // gambar ikon
                              Icons.edit_outlined, // jalankan perintah ini
                              size: 16, // isi nilai untuk size
                              color: TaniSewaColors.primary, // atur warna
                            ),
                            const SizedBox(width: 4), // siapkan variabel data
                            Text( // tulisan yang tampil di layar
                              'Ubah', // teks yang dikirim atau ditampilkan
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.primary, // atur warna
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                    InkWell( // jalankan perintah ini
                      onTap: onDelete, // aksi saat tombol ditekan atau diubah
                      borderRadius: BorderRadius.circular(4), // bikin sudut kotak agak melengkung
                      child: Padding( // beri jarak di sekeliling isi
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          vertical: 2, // isi nilai untuk vertical
                          horizontal: 2, // isi nilai untuk horizontal
                        ),
                        child: Row( // susun ke samping (kiri ke kanan)
                          mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                          children: [ // isi komponen di dalamnya
                            Icon( // gambar ikon
                              Icons.delete_outline_rounded, // jalankan perintah ini
                              size: 16, // isi nilai untuk size
                              color: TaniSewaColors.error, // atur warna
                            ),
                            const SizedBox(width: 4), // siapkan variabel data
                            Text( // tulisan yang tampil di layar
                              'Hapus', // teks yang dikirim atau ditampilkan
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.error, // atur warna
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
class FormMasterDataScreen extends StatefulWidget { // halaman FormMasterDataScreen
  const FormMasterDataScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<FormMasterDataScreen> createState() => _FormMasterDataScreenState(); // jalankan perintah ini
}

class _FormMasterDataScreenState extends State<FormMasterDataScreen> { // pengatur tampilan untuk FormMasterDataScreen
  bool _initialized = false; // jalankan perintah ini
  int? _existingDbId; // jalankan perintah ini
  ItemType _jenis = ItemType.alat; // jalankan perintah ini
  int? _selectedIdKategori; // jalankan perintah ini
  String _imageSource = ''; // jalankan perintah ini

  final TextEditingController _nameCtrl = TextEditingController(); // siapkan variabel _nameCtrl
  final TextEditingController _stockOrDurasiCtrl = TextEditingController(); // siapkan variabel _stockOrDurasiCtrl
  final TextEditingController _priceCtrl = TextEditingController(); // siapkan variabel _priceCtrl
  final TextEditingController _descCtrl = TextEditingController(); // siapkan variabel _descCtrl

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    if (!_initialized) { // cek kondisi sebelum lanjut
      final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
      final kats = state.kategoriList; // siapkan variabel kats
      final defaultKatId = kats.isNotEmpty ? kats.first.idKategori : 1; // siapkan variabel defaultKatId
      final editing = state.editingCatalogItem; // siapkan variabel editing

      if (editing != null) { // cek kalau datanya sudah ada
        _existingDbId = editing.dbId; // jalankan perintah ini
        _jenis = editing.type; // jalankan perintah ini
        _selectedIdKategori = editing.idKategori ?? defaultKatId; // jalankan perintah ini
        _imageSource = editing.imageSource; // jalankan perintah ini
        _nameCtrl.text = editing.name; // jalankan perintah ini
        _stockOrDurasiCtrl.text = editing.type == ItemType.paket // jalankan perintah ini
            ? '${editing.durasiHari}' // jalankan perintah ini
            : '${editing.stock}'; // jalankan perintah ini
        _priceCtrl.text = '${editing.pricePerDay}'; // jalankan perintah ini
        _descCtrl.text = editing.description; // jalankan perintah ini
      } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
        _jenis = state.initialFormItemType; // jalankan perintah ini
        _selectedIdKategori = defaultKatId; // jalankan perintah ini
        _imageSource = ''; // jalankan perintah ini
        _nameCtrl.text = ''; // jalankan perintah ini
        _stockOrDurasiCtrl.text = _jenis == ItemType.paket ? '1' : '4'; // jalankan perintah ini
        _priceCtrl.text = '150000'; // jalankan perintah ini
        _descCtrl.text = ''; // jalankan perintah ini
      }
      _initialized = true; // jalankan perintah ini
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _nameCtrl.dispose(); // hapus controller supaya memori gak penuh
    _stockOrDurasiCtrl.dispose(); // hapus controller supaya memori gak penuh
    _priceCtrl.dispose(); // hapus controller supaya memori gak penuh
    _descCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  String _selectedCategoryName(List<KategoriAlat> kats) { // jalankan perintah ini
    for (final k in kats) { // ulang untuk semua data di daftar
      if (k.idKategori == _selectedIdKategori) return k.namaKategori; // cek kondisi sebelum lanjut
    }
    return 'Olah Tanah'; // kirim hasil baliknya
  }

  Future<void> _simpan() async { // proses yang menunggu hasil dari server atau perangkat
    if (_nameCtrl.text.trim().isEmpty) { // cek kalau isiannya masih kosong
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Mohon isi Nama Alat / Paket.')), // siapkan variabel data
      );
      return; // jalankan perintah ini
    }
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0; // siapkan variabel price
    if (price <= 0) { // cek kondisi sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        const SnackBar(content: Text('Masukkan tarif sewa yang valid (> Rp 0).')), // siapkan variabel data
      );
      return; // jalankan perintah ini
    }

    final stockOrDurasi = int.tryParse(_stockOrDurasiCtrl.text.trim()) ?? 1; // siapkan variabel stockOrDurasi
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang

    // If Admin creates a new product without uploading a custom file, assign a real
    // category product photo automatically so it always has a real photograph in MySQL!
    String? gambarPayload = _imageSource.isNotEmpty ? _imageSource : null; // jalankan perintah ini
    if (gambarPayload == null && _existingDbId == null) { // cek kalau datanya belum ada
      final catName = _selectedCategoryName(state.kategoriList); // siapkan variabel catName
      final assetPath = TaniSewaSmartImage.categoryFallbackAsset(catName); // siapkan variabel assetPath
      gambarPayload = 'uploads/master/${assetPath.split('/').last}'; // jalankan perintah ini
    }

    try { // coba jalankan proses berikut
      await state.saveMasterCatalogItem( // tunggu sampai prosesnya selesai
        existingDbId: _existingDbId, // isi nilai untuk existingDbId
        type: _jenis, // isi nilai untuk type
        idKategori: _selectedIdKategori ?? 1, // isi nilai untuk idKategori
        name: _nameCtrl.text, // isi nilai untuk name
        stockOrDurasi: stockOrDurasi, // isi nilai untuk stockOrDurasi
        price: price, // isi nilai untuk price
        description: _descCtrl.text, // isi nilai untuk description
        gambarDataOrPath: gambarPayload, // isi nilai untuk gambarDataOrPath
      );
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      Navigator.pop(context); // tutup halaman ini dan kembali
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
    final kats = state.kategoriList; // siapkan variabel kats
    final catName = _selectedCategoryName(kats); // siapkan variabel catName

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: _existingDbId != null // judul utama
            ? 'Ubah Data Master' // jalankan perintah ini
            : 'Tambah Alat / Paket', // isi nilai untuk 
        subtitle: '$adminName · Admin', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
      ),
      body: ListView( // daftar yang bisa digeser naik-turun
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
        ),
        children: [ // isi komponen di dalamnya
          if (_existingDbId == null) ...[ // cek kalau datanya belum ada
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
                    'Jenis Data', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: _JenisRadioTile( // komponen tunggal di dalamnya
                          label: 'Master Alat', // tulisan pada tombol/label
                          selected: _jenis == ItemType.alat, // isi nilai untuk selected
                          onTap: () => setState(() => _jenis = ItemType.alat), // perbarui tampilan layar dengan data baru
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Expanded( // isi sisa ruang yang masih kosong
                        child: _JenisRadioTile( // komponen tunggal di dalamnya
                          label: 'Master Paket', // tulisan pada tombol/label
                          selected: _jenis == ItemType.paket, // isi nilai untuk selected
                          onTap: () => setState(() => _jenis = ItemType.paket), // perbarui tampilan layar dengan data baru
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
          ],

          // Foto Alat / Paket (`gambar`)
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                  source: _imageSource, // isi nilai untuk source
                  fallbackCategory: catName, // isi nilai untuk fallbackCategory
                  width: 80, // atur ukuran lebar atau tinggi
                  height: 80, // atur ukuran lebar atau tinggi
                  borderRadius: TaniSewaRadius.def, // bikin sudut kotak agak melengkung
                  showBorder: true, // isi nilai untuk showBorder
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Text( // tulisan yang tampil di layar
                        _jenis == ItemType.paket ? 'Foto Paket' : 'Foto Alat', // isi nilai untuk _jenis == ItemType.paket ? 'Foto Paket'
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                      const SizedBox(height: 6), // siapkan variabel data
                      TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                        icon: Icons.upload_rounded, // ikon pendukung
                        label: 'Unggah Foto dari Perangkat', // tulisan pada tombol/label
                        textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                          vertical: 8, // isi nilai untuk vertical
                        ),
                        onTap: () async { // aksi saat tombol ditekan atau diubah
                          final picked = await pickDevicePhotoAsDataUri( // siapkan variabel picked
                            context, // jalankan perintah ini
                          );
                          if (picked != null) { // cek kalau datanya sudah ada
                            setState(() => _imageSource = picked); // perbarui tampilan layar dengan data baru
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

          // Detail Input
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
                  _jenis == ItemType.paket ? 'Nama Paket Sewa' : 'Nama Alat', // isi nilai untuk _jenis == ItemType.paket ? 'Nama Paket Sewa'
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _nameCtrl, // sambungkan kotak ketik ke penampung teks
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                  decoration: InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: _jenis == ItemType.paket // isi nilai untuk hintText
                        ? 'Contoh: Paket Panen Padi' // isi nilai untuk ? 'Contoh
                        : 'Contoh: Traktor Quick G1000', // isi nilai untuk 
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Column( // susun ke bawah (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                        children: [ // isi komponen di dalamnya
                          Text( // tulisan yang tampil di layar
                            'Kategori', // teks yang dikirim atau ditampilkan
                            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              color: TaniSewaColors.onSurfaceVariant, // atur warna
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                          if (kats.isNotEmpty) // cek kondisi sebelum lanjut
                            DropdownButtonFormField<int>( // jalankan perintah ini
                              initialValue: kats.any( // isi nilai untuk initialValue
                                (k) => k.idKategori == _selectedIdKategori, // jalankan perintah ini
                              )
                                  ? _selectedIdKategori // jalankan perintah ini
                                  : kats.first.idKategori, // isi nilai untuk 
                              style: TaniSewaTextStyles.labelSm, // atur bentuk, ukuran, dan warna tulisan
                              items: kats // isi nilai untuk items
                                  .map( // jalankan perintah ini
                                    (k) => DropdownMenuItem<int>( // jalankan perintah ini
                                      value: k.idKategori, // isi nilai untuk value
                                      child: Text(k.namaKategori), // tulisan yang tampil di layar
                                    ),
                                  )
                                  .toList(), // jalankan perintah ini
                              onChanged: (v) { // aksi saat tombol ditekan atau diubah
                                if (v != null) { // cek kalau datanya sudah ada
                                  setState(() => _selectedIdKategori = v); // perbarui tampilan layar dengan data baru
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Column( // susun ke bawah (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                        children: [ // isi komponen di dalamnya
                          Text( // tulisan yang tampil di layar
                            _jenis == ItemType.paket // jalankan perintah ini
                                ? 'Durasi Paket (Hari)' // jalankan perintah ini
                                : 'Stok Tersedia', // isi nilai untuk 
                            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              color: TaniSewaColors.onSurfaceVariant, // atur warna
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                          TextField( // kotak ketik isian user
                            controller: _stockOrDurasiCtrl, // sambungkan kotak ketik ke penampung teks
                            keyboardType: TextInputType.number, // isi nilai untuk keyboardType
                            style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  _jenis == ItemType.paket // jalankan perintah ini
                      ? 'Harga Paket (Rp)' // jalankan perintah ini
                      : 'Harga Sewa per Hari (Rp)', // isi nilai untuk 
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _priceCtrl, // sambungkan kotak ketik ke penampung teks
                  keyboardType: TextInputType.number, // isi nilai untuk keyboardType
                  style: TaniSewaTextStyles.monoMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  'Spesifikasi / Isi Paket (pisahkan dengan titik koma ";")', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                TextField( // kotak ketik isian user
                  controller: _descCtrl, // sambungkan kotak ketik ke penampung teks
                  maxLines: 3, // isi nilai untuk maxLines
                  style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                  decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                    hintText: // isi nilai untuk hintText
                        'Contoh: Mesin diesel 8.5 HP; Termasuk bajak singkal; Siap operasional', // teks yang dikirim atau ditampilkan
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
          icon: Icons.save_outlined, // ikon pendukung
          label: 'Simpan Data ke MySQL', // tulisan pada tombol/label
          loading: state.isBusy, // isi nilai untuk loading
          onTap: _simpan, // aksi saat tombol ditekan atau diubah
        ),
      ),
    );
  }
}

class _JenisRadioTile extends StatelessWidget { // cetakan data _JenisRadioTile
  final String label; // siapkan variabel data
  final bool selected; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _JenisRadioTile({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.selected, // data wajib yang diterima bagian ini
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
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
            vertical: 10, // isi nilai untuk vertical
          ),
          child: Row( // susun ke samping (kiri ke kanan)
            children: [ // isi komponen di dalamnya
              Icon( // gambar ikon
                selected // jalankan perintah ini
                    ? Icons.radio_button_checked_rounded // jalankan perintah ini
                    : Icons.radio_button_off_rounded, // isi nilai untuk 
                size: 18, // isi nilai untuk size
                color: selected // atur warna
                    ? TaniSewaColors.primary // jalankan perintah ini
                    : TaniSewaColors.outline, // isi nilai untuk 
              ),
              const SizedBox(width: 6), // siapkan variabel data
              Expanded( // isi sisa ruang yang masih kosong
                child: Text(label, style: TaniSewaTextStyles.labelSm), // tulisan yang tampil di layar
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Verifikasi & Daftar Seluruh Transaksi Admin (`/admin/verifikasi`)
