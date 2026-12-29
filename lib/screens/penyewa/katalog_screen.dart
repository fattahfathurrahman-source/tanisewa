import 'package:flutter/material.dart'; // ambil modul material.dart

import '../../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // ambil modul tanisewa_widgets.dart

/// Katalog Alat & Paket (`/katalog`) backed by MySQL `kategori_alat`, `alat`, `paket_sewa`.
class KatalogScreen extends StatefulWidget { // halaman KatalogScreen
  const KatalogScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<KatalogScreen> createState() => _KatalogScreenState(); // jalankan perintah ini
}

class _KatalogScreenState extends State<KatalogScreen> { // pengatur tampilan untuk KatalogScreen
  String _selectedCategory = 'Semua'; // jalankan perintah ini
  String _searchQuery = ''; // jalankan perintah ini
  final TextEditingController _searchCtrl = TextEditingController(); // siapkan variabel _searchCtrl

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _searchCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  /// Menyaring item katalog berdasarkan chip kategori dan kata kunci pencarian.
  bool _matchesFilter(CatalogItem item) { // jalankan perintah ini
    final matchesCat = // Cek apakah kategori item cocok dengan chip yang dipilih
        _selectedCategory == 'Semua' || item.category == _selectedCategory; // jalankan perintah ini
    if (!matchesCat) return false; // cek kondisi sebelum lanjut
    final q = _searchQuery.trim().toLowerCase(); // Ubah kata kunci jadi huruf kecil agar pencarian tidak sensitif huruf besar/kecil
    if (q.isEmpty) return true; // Jika kotak pencarian kosong, tampilkan semua item kategori tersebut
    return item.name.toLowerCase().contains(q) || // Cocokkan kata kunci ke nama, kategori, atau deskripsi alat
        item.shortName.toLowerCase().contains(q) || // jalankan perintah ini
        item.category.toLowerCase().contains(q) || // jalankan perintah ini
        item.description.toLowerCase().contains(q); // jalankan perintah ini
  }

  void _openDetail(TaniSewaState state, CatalogItem item) { // jalankan perintah ini
    state.selectedCatalogItemId = item.id; // jalankan perintah ini
    Navigator.pushNamed(context, TaniSewaRoutes.detail); // buka halaman berikutnya
  }

  void _onBottomNav(int index) { // jalankan perintah ini
    if (index == 0) return; // cek kondisi sebelum lanjut
    if (index == 1) { // cek kondisi sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // pindah ke halaman baru dan tutup halaman ini
    } else if (index == 2) { // cek kondisi sebelum lanjut
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // pindah ke halaman baru dan tutup halaman ini
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final userName = state.currentUser?.name ?? 'Penyewa'; // siapkan variabel userName
    final categories = [ // siapkan variabel categories
      'Semua', // teks yang dikirim atau ditampilkan
      ...state.kategoriList.map((k) => k.namaKategori), // jalankan perintah ini
    ];
    final paketItems = state.paketList.where(_matchesFilter).toList(); // siapkan variabel paketItems
    final alatItems = state.alatList.where(_matchesFilter).toList(); // siapkan variabel alatItems

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Katalog Alat', // judul utama
        subtitle: '$userName · Penyewa', // judul utama
        actions: [ // isi nilai untuk actions
          const TaniSewaChatIconButton(tooltip: 'Chat Admin'), // siapkan variabel data
          const TaniSewaProfileIconButton(), // siapkan variabel data
        ],
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: state.refreshAllData, // isi nilai untuk onRefresh
        child: ListView( // daftar yang bisa digeser naik-turun
          physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
            vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
          ),
          children: [ // isi komponen di dalamnya
            // Searchbar
            Container( // kotak pembungkus tampilan
              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                vertical: 2, // isi nilai untuk vertical
              ),
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surfaceContainerLowest, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.full), // bikin sudut kotak agak melengkung
                border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
              ),
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  Icon( // gambar ikon
                    Icons.search_rounded, // jalankan perintah ini
                    size: 20, // isi nilai untuk size
                    color: TaniSewaColors.primary, // atur warna
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Expanded( // isi sisa ruang yang masih kosong
                    child: TextField( // kotak ketik isian user
                      controller: _searchCtrl, // sambungkan kotak ketik ke penampung teks
                      onChanged: (v) => setState(() => _searchQuery = v), // perbarui tampilan layar dengan data baru
                      style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                      decoration: const InputDecoration( // atur hiasan dan garis pinggir kotak
                        hintText: 'Cari alat atau kategori...', // isi nilai untuk hintText
                        filled: false, // isi nilai untuk filled
                        border: InputBorder.none, // garis pinggir kotak
                        enabledBorder: InputBorder.none, // isi nilai untuk enabledBorder
                        focusedBorder: InputBorder.none, // isi nilai untuk focusedBorder
                        contentPadding: EdgeInsets.symmetric(vertical: 8), // isi nilai untuk contentPadding
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty) // cek kondisi sebelum lanjut
                    IconButton( // jalankan perintah ini
                      icon: const Icon(Icons.close_rounded, size: 18), // gambar ikon
                      visualDensity: VisualDensity.compact, // isi nilai untuk visualDensity
                      onPressed: () { // aksi saat tombol ditekan atau diubah
                        _searchCtrl.clear(); // jalankan perintah ini
                        setState(() => _searchQuery = ''); // perbarui tampilan layar dengan data baru
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Category filter chips from MySQL `kategori_alat`
            SizedBox( // kasih jarak spasi antar elemen
              height: 32, // atur ukuran lebar atau tinggi
              child: ListView.separated( // daftar yang bisa digeser naik-turun
                scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
                itemCount: categories.length, // isi nilai untuk itemCount
                separatorBuilder: (_, _) => // isi nilai untuk separatorBuilder
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                itemBuilder: (_, idx) { // isi nilai untuk itemBuilder
                  final cat = categories[idx]; // siapkan variabel cat
                  final active = cat == _selectedCategory; // siapkan variabel active
                  return Material( // kirim hasil baliknya
                    color: active // atur warna
                        ? TaniSewaColors.primary // jalankan perintah ini
                        : TaniSewaColors.surfaceContainerLow, // isi nilai untuk 
                    shape: StadiumBorder( // isi nilai untuk shape
                      side: active // isi nilai untuk side
                          ? BorderSide.none // jalankan perintah ini
                          : BorderSide( // isi nilai untuk 
                              color: TaniSewaColors.outlineVariant, // atur warna
                            ),
                    ),
                    child: InkWell( // komponen tunggal di dalamnya
                      customBorder: const StadiumBorder(), // isi nilai untuk customBorder
                      onTap: () => setState(() => _selectedCategory = cat), // perbarui tampilan layar dengan data baru
                      child: Padding( // beri jarak di sekeliling isi
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                          vertical: 6, // isi nilai untuk vertical
                        ),
                        child: Center( // komponen tunggal di dalamnya
                          child: Text( // tulisan yang tampil di layar
                            cat, // jalankan perintah ini
                            style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                              color: active // atur warna
                                  ? TaniSewaColors.onPrimary // jalankan perintah ini
                                  : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Paket Sewa horizontal cards (`paket_sewa`)
            if (paketItems.isNotEmpty) ...[ // cek kondisi sebelum lanjut
              Row( // susun ke samping (kiri ke kanan)
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
                crossAxisAlignment: CrossAxisAlignment.baseline, // atur posisi rata kiri/tengah/kanan
                textBaseline: TextBaseline.alphabetic, // isi nilai untuk textBaseline
                children: [ // isi komponen di dalamnya
                  Text('Paket Sewa', style: TaniSewaTextStyles.titleLg), // tulisan yang tampil di layar
                  Text( // tulisan yang tampil di layar
                    'Durasi Fleksibel', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.primary, // atur warna
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              SizedBox( // kasih jarak spasi antar elemen
                height: 102, // atur ukuran lebar atau tinggi
                child: ListView.separated( // daftar yang bisa digeser naik-turun
                  scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
                  itemCount: paketItems.length, // isi nilai untuk itemCount
                  separatorBuilder: (_, _) => // isi nilai untuk separatorBuilder
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  itemBuilder: (_, idx) { // isi nilai untuk itemBuilder
                    final paket = paketItems[idx]; // siapkan variabel paket
                    final durasiText = paket.durasiHari > 1 // siapkan variabel durasiText
                        ? '/${paket.durasiHari} hari' // jalankan perintah ini
                        : '/hari'; // jalankan perintah ini
                    return SizedBox( // kirim hasil baliknya
                      width: 288, // atur ukuran lebar atau tinggi
                      child: Material( // komponen tunggal di dalamnya
                        color: TaniSewaColors.surfaceContainerLowest, // atur warna
                        shape: RoundedRectangleBorder( // isi nilai untuk shape
                          borderRadius: // bikin sudut kotak agak melengkung
                              BorderRadius.circular(TaniSewaRadius.md), // jalankan perintah ini
                          side: BorderSide( // isi nilai untuk side
                            color: TaniSewaColors.outlineVariant, // atur warna
                          ),
                        ),
                        child: InkWell( // komponen tunggal di dalamnya
                          borderRadius: // bikin sudut kotak agak melengkung
                              BorderRadius.circular(TaniSewaRadius.md), // jalankan perintah ini
                          onTap: () => _openDetail(state, paket), // aksi saat tombol ditekan atau diubah
                          child: Padding( // beri jarak di sekeliling isi
                            padding: const EdgeInsets.all( // atur jarak di dalam kotak
                              TaniSewaSpacing.gutterSm, // jalankan perintah ini
                            ),
                            child: Row( // susun ke samping (kiri ke kanan)
                              children: [ // isi komponen di dalamnya
                                TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                                  source: paket.imageSource, // isi nilai untuk source
                                  fallbackCategory: paket.category, // isi nilai untuk fallbackCategory
                                  width: 80, // atur ukuran lebar atau tinggi
                                  height: 80, // atur ukuran lebar atau tinggi
                                  borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
                                ),
                                const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                                Expanded( // isi sisa ruang yang masih kosong
                                  child: Column( // susun ke bawah (atas ke bawah)
                                    crossAxisAlignment: // atur posisi rata kiri/tengah/kanan
                                        CrossAxisAlignment.start, // jalankan perintah ini
                                    mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
                                    children: [ // isi komponen di dalamnya
                                      Text( // tulisan yang tampil di layar
                                        paket.name, // jalankan perintah ini
                                        maxLines: 1, // isi nilai untuk maxLines
                                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                                      ),
                                      const SizedBox(height: 2), // siapkan variabel data
                                      Text( // tulisan yang tampil di layar
                                        paket.description, // jalankan perintah ini
                                        maxLines: 1, // isi nilai untuk maxLines
                                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                                        style: // atur bentuk, ukuran, dan warna tulisan
                                            TaniSewaTextStyles.labelSm.copyWith( // jalankan perintah ini
                                          color: // atur warna
                                              TaniSewaColors.onSurfaceVariant, // jalankan perintah ini
                                          fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                                        ),
                                      ),
                                      const SizedBox(height: 4), // siapkan variabel data
                                      Text( // tulisan yang tampil di layar
                                        '${TaniSewaFormatters.rupiah(paket.pricePerDay)}$durasiText', // ubah angka jadi tulisan Rupiah
                                        style: // atur bentuk, ukuran, dan warna tulisan
                                            TaniSewaTextStyles.labelLg.copyWith( // jalankan perintah ini
                                          color: TaniSewaColors.primary, // atur warna
                                          fontFeatures: // isi nilai untuk fontFeatures
                                              TaniSewaTextStyles.tabular, // jalankan perintah ini
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
            ],

            // Alat Tersedia 2-column grid (`alat`)
            Row( // susun ke samping (kiri ke kanan)
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // atur posisi rata kiri/tengah/kanan
              crossAxisAlignment: CrossAxisAlignment.baseline, // atur posisi rata kiri/tengah/kanan
              textBaseline: TextBaseline.alphabetic, // isi nilai untuk textBaseline
              children: [ // isi komponen di dalamnya
                Text('Alat Tersedia', style: TaniSewaTextStyles.titleLg), // tulisan yang tampil di layar
                Text( // tulisan yang tampil di layar
                  '${alatItems.length} unit', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

            if (alatItems.isEmpty) // cek kalau isiannya masih kosong
              Container( // kotak pembungkus tampilan
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // atur jarak di dalam kotak
                decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                  color: TaniSewaColors.surfaceContainerLowest, // atur warna
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                  border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                ),
                child: Column( // susun ke bawah (atas ke bawah)
                  children: [ // isi komponen di dalamnya
                    Icon( // gambar ikon
                      Icons.search_off_rounded, // jalankan perintah ini
                      size: 36, // isi nilai untuk size
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      'Tidak ada alat yang cocok dengan filter saat ini.', // teks yang dikirim atau ditampilkan
                      textAlign: TextAlign.center, // isi nilai untuk textAlign
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                  ],
                ),
              )
            else // jalankan perintah ini
              GridView.builder( // tampilan kotak-kotak berjajar
                shrinkWrap: true, // isi nilai untuk shrinkWrap
                physics: const NeverScrollableScrollPhysics(), // isi nilai untuk physics
                itemCount: alatItems.length, // isi nilai untuk itemCount
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount( // isi nilai untuk gridDelegate
                  crossAxisCount: 2, // isi nilai untuk crossAxisCount
                  crossAxisSpacing: TaniSewaSpacing.gutterMd, // isi nilai untuk crossAxisSpacing
                  mainAxisSpacing: TaniSewaSpacing.gutterMd, // isi nilai untuk mainAxisSpacing
                  mainAxisExtent: 194, // isi nilai untuk mainAxisExtent
                ),
                itemBuilder: (_, idx) { // isi nilai untuk itemBuilder
                  final alat = alatItems[idx]; // siapkan variabel alat
                  return Material( // kirim hasil baliknya
                    color: TaniSewaColors.surfaceContainerLowest, // atur warna
                    shape: RoundedRectangleBorder( // isi nilai untuk shape
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                      side: BorderSide( // isi nilai untuk side
                        color: TaniSewaColors.outlineVariant, // atur warna
                      ),
                    ),
                    clipBehavior: Clip.antiAlias, // isi nilai untuk clipBehavior
                    child: InkWell( // komponen tunggal di dalamnya
                      onTap: () => _openDetail(state, alat), // aksi saat tombol ditekan atau diubah
                      child: Column( // susun ke bawah (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                        children: [ // isi komponen di dalamnya
                          TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                            source: alat.imageSource, // isi nilai untuk source
                            fallbackCategory: alat.category, // isi nilai untuk fallbackCategory
                            width: double.infinity, // atur ukuran lebar atau tinggi
                            height: 96, // atur ukuran lebar atau tinggi
                          ),
                          Expanded( // isi sisa ruang yang masih kosong
                            child: Padding( // beri jarak di sekeliling isi
                              padding: const EdgeInsets.all( // atur jarak di dalam kotak
                                TaniSewaSpacing.gutterSm, // jalankan perintah ini
                              ),
                              child: Column( // susun ke bawah (atas ke bawah)
                                crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                                mainAxisAlignment: // atur posisi rata kiri/tengah/kanan
                                    MainAxisAlignment.spaceBetween, // jalankan perintah ini
                                children: [ // isi komponen di dalamnya
                                  Column( // susun ke bawah (atas ke bawah)
                                    crossAxisAlignment: // atur posisi rata kiri/tengah/kanan
                                        CrossAxisAlignment.start, // jalankan perintah ini
                                    children: [ // isi komponen di dalamnya
                                      Text( // tulisan yang tampil di layar
                                        alat.shortName, // jalankan perintah ini
                                        maxLines: 1, // isi nilai untuk maxLines
                                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                                      ),
                                      const SizedBox(height: 2), // siapkan variabel data
                                      Text( // tulisan yang tampil di layar
                                        alat.stock > 0 // jalankan perintah ini
                                            ? 'Stok: ${alat.stock}' // isi nilai untuk ? 'Stok
                                            : 'Stok Habis', // isi nilai untuk 
                                        style: // atur bentuk, ukuran, dan warna tulisan
                                            TaniSewaTextStyles.labelSm.copyWith( // jalankan perintah ini
                                          color: alat.stock > 0 // atur warna
                                              ? TaniSewaColors.onSurfaceVariant // jalankan perintah ini
                                              : TaniSewaColors.error, // isi nilai untuk 
                                          fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                                          fontFeatures: // isi nilai untuk fontFeatures
                                              TaniSewaTextStyles.tabular, // jalankan perintah ini
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text( // tulisan yang tampil di layar
                                    '${TaniSewaFormatters.rupiah(alat.pricePerDay)}/hr', // ubah angka jadi tulisan Rupiah
                                    style: TaniSewaTextStyles.labelLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                      color: TaniSewaColors.primary, // atur warna
                                      fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      bottomBar: TaniSewaPenyewaBottomNav( // isi nilai untuk bottomBar
        currentIndex: 0, // isi nilai untuk currentIndex
        cartCount: state.cartItemCount, // isi nilai untuk cartCount
        onSelect: _onBottomNav, // isi nilai untuk onSelect
      ),
    );
  }
}

/// Detail Alat & Paket (`/detail`)
class DetailAlatScreen extends StatelessWidget { // halaman DetailAlatScreen
  const DetailAlatScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final item = state.findCatalogItem(state.selectedCatalogItemId); // cari data alat atau paket yang dipilih
    if (item == null) { // cek kalau datanya belum ada
      return const Scaffold(body: Center(child: Text('Alat tidak ditemukan'))); // tampilkan kerangka dasar halaman
    }

    final isAvailable = item.type == ItemType.paket || item.stock > 0; // siapkan variabel isAvailable
    final specs = item.specs.isNotEmpty // siapkan variabel specs
        ? item.specs // jalankan perintah ini
        : [ // isi nilai untuk 
            if (item.description.isNotEmpty) item.description, // cek kondisi sebelum lanjut
            'Kondisi unit terawat dan siap operasional di lahan', // teks yang dikirim atau ditampilkan
          ];

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: item.type == ItemType.paket ? 'Detail Paket' : 'Detail Alat', // judul utama
        onBack: () => Navigator.pop(context), // tutup halaman ini dan kembali
        actions: const [ // isi nilai untuk actions
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'), // isi nilai untuk TaniSewaChatIconButton(tooltip
        ],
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
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                  source: item.imageSource, // isi nilai untuk source
                  fallbackCategory: item.category, // isi nilai untuk fallbackCategory
                  width: double.infinity, // atur ukuran lebar atau tinggi
                  height: 208, // atur ukuran lebar atau tinggi
                ),
                Padding( // beri jarak di sekeliling isi
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Row( // susun ke samping (kiri ke kanan)
                        crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                        children: [ // isi komponen di dalamnya
                          Expanded( // isi sisa ruang yang masih kosong
                            child: Text( // tulisan yang tampil di layar
                              item.name, // jalankan perintah ini
                              style: TaniSewaTextStyles.headlineMd, // atur bentuk, ukuran, dan warna tulisan
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                          TaniSewaBadge( // label kecil penanda status
                            label: item.type == ItemType.paket // tulisan pada tombol/label
                                ? 'Paket ${item.durasiHari} Hari' // jalankan perintah ini
                                : (item.stock > 0 // isi nilai untuk 
                                    ? 'Stok: ${item.stock}' // isi nilai untuk ? 'Stok
                                    : 'Stok Habis'), // isi nilai untuk 
                            tone: isAvailable // isi nilai untuk tone
                                ? BadgeTone.success // jalankan perintah ini
                                : BadgeTone.error, // isi nilai untuk 
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        'Kategori: ${item.category}', // teks yang dikirim atau ditampilkan
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Text( // tulisan yang tampil di layar
                        item.type == ItemType.paket && item.durasiHari > 1 // jalankan perintah ini
                            ? '${TaniSewaFormatters.rupiah(item.pricePerDay)} / ${item.durasiHari} hari' // ubah angka jadi tulisan Rupiah
                            : '${TaniSewaFormatters.rupiah(item.pricePerDay)} / hari', // ubah angka jadi tulisan Rupiah
                        style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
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
                  'Spesifikasi & Kelengkapan', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                for (int i = 0; i < specs.length; i++) ...[ // ulang untuk semua data di daftar
                  if (i > 0) const SizedBox(height: 6), // cek kondisi sebelum lanjut
                  Row( // susun ke samping (kiri ke kanan)
                    crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Padding( // beri jarak di sekeliling isi
                        padding: EdgeInsets.only(top: 2), // atur jarak di dalam kotak
                        child: Icon( // gambar ikon
                          Icons.check_circle_outline_rounded, // jalankan perintah ini
                          size: 18, // isi nilai untuk size
                          color: TaniSewaColors.primary, // atur warna
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Text( // tulisan yang tampil di layar
                          specs[i], // jalankan perintah ini
                          style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLow, // atur warna
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
              border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
            ),
            child: Row( // susun ke samping (kiri ke kanan)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Icon( // gambar ikon
                  Icons.verified_user_outlined, // jalankan perintah ini
                  size: 20, // isi nilai untuk size
                  color: TaniSewaColors.primary, // atur warna
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: Text( // tulisan yang tampil di layar
                    'Kondisi alat difoto oleh admin saat serah terima dan pengembalian serta dicatat dalam riwayat kondisi database.', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                      fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                    ),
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
        child: Row( // susun ke samping (kiri ke kanan)
          children: [ // isi komponen di dalamnya
            Expanded( // isi sisa ruang yang masih kosong
              child: TaniSewaSecondaryButton( // tombol kedua dengan garis tepi
                icon: Icons.add_shopping_cart_rounded, // ikon pendukung
                label: isAvailable ? '+ Keranjang' : 'Stok Habis', // tulisan pada tombol/label
                textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                  horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                  vertical: 12, // isi nilai untuk vertical
                ),
                onTap: isAvailable // aksi saat tombol ditekan atau diubah
                    ? () { // jalankan perintah ini
                        state.addToCart(item.id); // jalankan perintah ini
                        Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                          context, // jalankan perintah ini
                          TaniSewaRoutes.keranjang, // jalankan perintah ini
                        );
                      }
                    : null, // isi nilai untuk 
              ),
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Expanded( // isi sisa ruang yang masih kosong
              child: TaniSewaPrimaryButton( // tombol utama warna coklat bata
                label: isAvailable ? 'Sewa Sekarang' : 'Tidak Tersedia', // tulisan pada tombol/label
                textStyle: TaniSewaTextStyles.labelSm, // isi nilai untuk textStyle
                padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                  horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                  vertical: 12, // isi nilai untuk vertical
                ),
                onTap: isAvailable // aksi saat tombol ditekan atau diubah
                    ? () { // jalankan perintah ini
                        state.prepareDirectCheckout(item); // jalankan perintah ini
                        Navigator.pushNamed(context, TaniSewaRoutes.ajukanSewa); // buka halaman berikutnya
                      }
                    : null, // isi nilai untuk 
              ),
            ),
          ],
        ),
      ),
    );
  }
}
