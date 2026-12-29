import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart

import '../../models/tanisewa_models.dart'; // Import pustaka/modul ../../models/tanisewa_models.dart
import '../../routes/tanisewa_routes.dart'; // Import pustaka/modul ../../routes/tanisewa_routes.dart
import '../../state/tanisewa_state.dart'; // Import pustaka/modul ../../state/tanisewa_state.dart
import '../../theme/tanisewa_theme.dart'; // Import pustaka/modul ../../theme/tanisewa_theme.dart
import '../../widgets/tanisewa_widgets.dart'; // Import pustaka/modul ../../widgets/tanisewa_widgets.dart

/// Katalog Alat & Paket (`/katalog`) backed by MySQL `kategori_alat`, `alat`, `paket_sewa`.
class KatalogScreen extends StatefulWidget { // Definisi class KatalogScreen
  const KatalogScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<KatalogScreen> createState() => _KatalogScreenState(); // Eksekusi pernyataan/properti program
}

class _KatalogScreenState extends State<KatalogScreen> { // Definisi class _KatalogScreenState
  String _selectedCategory = 'Semua'; // Eksekusi pernyataan/properti program
  String _searchQuery = ''; // Eksekusi pernyataan/properti program
  final TextEditingController _searchCtrl = TextEditingController(); // Inisialisasi nilai _searchCtrl

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _searchCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  /// Menyaring item katalog berdasarkan chip kategori dan kata kunci pencarian.
  bool _matchesFilter(CatalogItem item) { // Eksekusi pernyataan/properti program
    final matchesCat = // Cek apakah kategori item cocok dengan chip yang dipilih
        _selectedCategory == 'Semua' || item.category == _selectedCategory; // Eksekusi pernyataan/properti program
    if (!matchesCat) return false; // Pengecekan kondisi percabangan
    final q = _searchQuery.trim().toLowerCase(); // Ubah kata kunci jadi huruf kecil agar pencarian tidak sensitif huruf besar/kecil
    if (q.isEmpty) return true; // Jika kotak pencarian kosong, tampilkan semua item kategori tersebut
    return item.name.toLowerCase().contains(q) || // Cocokkan kata kunci ke nama, kategori, atau deskripsi alat
        item.shortName.toLowerCase().contains(q) || // Eksekusi pernyataan/properti program
        item.category.toLowerCase().contains(q) || // Eksekusi pernyataan/properti program
        item.description.toLowerCase().contains(q); // Eksekusi pernyataan/properti program
  }

  void _openDetail(TaniSewaState state, CatalogItem item) { // Eksekusi pernyataan/properti program
    state.selectedCatalogItemId = item.id; // Eksekusi pernyataan/properti program
    Navigator.pushNamed(context, TaniSewaRoutes.detail); // Navigasi berpindah ke halaman tujuan
  }

  void _onBottomNav(int index) { // Eksekusi pernyataan/properti program
    if (index == 0) return; // Pengecekan kondisi percabangan
    if (index == 1) { // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang); // Pindah halaman dan ganti halaman saat ini dari riwayat
    } else if (index == 2) { // Pengecekan kondisi percabangan
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // Pindah halaman dan ganti halaman saat ini dari riwayat
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final userName = state.currentUser?.name ?? 'Penyewa'; // Inisialisasi nilai userName
    final categories = [ // Inisialisasi nilai categories
      'Semua', // Eksekusi pernyataan/properti program
      ...state.kategoriList.map((k) => k.namaKategori), // Eksekusi pernyataan/properti program
    ];
    final paketItems = state.paketList.where(_matchesFilter).toList(); // Inisialisasi nilai paketItems
    final alatItems = state.alatList.where(_matchesFilter).toList(); // Inisialisasi nilai alatItems

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Katalog Alat', // Judul utama yang ditampilkan
        subtitle: '$userName · Penyewa', // Judul utama yang ditampilkan
        actions: [ // Eksekusi pernyataan/properti program
          const TaniSewaChatIconButton(tooltip: 'Chat Admin'), // Inisialisasi nilai variabel
          const TaniSewaProfileIconButton(), // Inisialisasi nilai variabel
        ],
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: state.refreshAllData, // Eksekusi pernyataan/properti program
        child: ListView( // Daftar konten yang dapat digulir (scroll)
          physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
            vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          ),
          children: [ // Daftar widget anak di dalam tata letak ini
            // Searchbar
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                vertical: 2, // Eksekusi pernyataan/properti program
              ),
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.full), // Pembulatan sudut kotak
                border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              ),
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Icon( // Tampilkan ikon Material di layar
                    Icons.search_rounded, // Eksekusi pernyataan/properti program
                    size: 20, // Eksekusi pernyataan/properti program
                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: TextField( // Kolom input teks yang dapat diketik pengguna
                      controller: _searchCtrl, // Hubungkan input dengan controller teks
                      onChanged: (v) => setState(() => _searchQuery = v), // Perbarui state lokal dan gambar ulang tampilan layar
                      style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      decoration: const InputDecoration( // Pengaturan tampilan dekorasi/border
                        hintText: 'Cari alat atau kategori...', // Eksekusi pernyataan/properti program
                        filled: false, // Eksekusi pernyataan/properti program
                        border: InputBorder.none, // Garis tepi pembungkus
                        enabledBorder: InputBorder.none, // Eksekusi pernyataan/properti program
                        focusedBorder: InputBorder.none, // Eksekusi pernyataan/properti program
                        contentPadding: EdgeInsets.symmetric(vertical: 8), // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty) // Pengecekan kondisi percabangan
                    IconButton( // Eksekusi pernyataan/properti program
                      icon: const Icon(Icons.close_rounded, size: 18), // Tampilkan ikon Material di layar
                      visualDensity: VisualDensity.compact, // Eksekusi pernyataan/properti program
                      onPressed: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        _searchCtrl.clear(); // Eksekusi pernyataan/properti program
                        setState(() => _searchQuery = ''); // Perbarui state lokal dan gambar ulang tampilan layar
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Category filter chips from MySQL `kategori_alat`
            SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
              height: 32, // Pengaturan ukuran lebar/tinggi elemen
              child: ListView.separated( // Daftar konten yang dapat digulir (scroll)
                scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
                itemCount: categories.length, // Eksekusi pernyataan/properti program
                separatorBuilder: (_, _) => // Eksekusi pernyataan/properti program
                    const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                itemBuilder: (_, idx) { // Eksekusi pernyataan/properti program
                  final cat = categories[idx]; // Inisialisasi nilai cat
                  final active = cat == _selectedCategory; // Inisialisasi nilai active
                  return Material( // Kembalikan hasil widget/nilai dari fungsi ini
                    color: active // Pengaturan warna elemen
                        ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
                        : TaniSewaColors.surfaceContainerLow, // Eksekusi pernyataan/properti program
                    shape: StadiumBorder( // Eksekusi pernyataan/properti program
                      side: active // Eksekusi pernyataan/properti program
                          ? BorderSide.none // Eksekusi pernyataan/properti program
                          : BorderSide( // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                            ),
                    ),
                    child: InkWell( // Widget anak di dalam pembungkus ini
                      customBorder: const StadiumBorder(), // Eksekusi pernyataan/properti program
                      onTap: () => setState(() => _selectedCategory = cat), // Perbarui state lokal dan gambar ulang tampilan layar
                      child: Padding( // Beri jarak ruang di sekeliling widget anak
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                          vertical: 6, // Eksekusi pernyataan/properti program
                        ),
                        child: Center( // Widget anak di dalam pembungkus ini
                          child: Text( // Tampilkan widget teks di layar
                            cat, // Eksekusi pernyataan/properti program
                            style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                              color: active // Pengaturan warna elemen
                                  ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                                  : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Paket Sewa horizontal cards (`paket_sewa`)
            if (paketItems.isNotEmpty) ...[ // Pengecekan kondisi percabangan
              Row( // Susun widget anak secara horizontal (kiri ke kanan)
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
                crossAxisAlignment: CrossAxisAlignment.baseline, // Pengaturan perataan posisi elemen anak
                textBaseline: TextBaseline.alphabetic, // Eksekusi pernyataan/properti program
                children: [ // Daftar widget anak di dalam tata letak ini
                  Text('Paket Sewa', style: TaniSewaTextStyles.titleLg), // Tampilkan widget teks di layar
                  Text( // Tampilkan widget teks di layar
                    'Durasi Fleksibel', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.primary, // Pengaturan warna elemen
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                height: 102, // Pengaturan ukuran lebar/tinggi elemen
                child: ListView.separated( // Daftar konten yang dapat digulir (scroll)
                  scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
                  itemCount: paketItems.length, // Eksekusi pernyataan/properti program
                  separatorBuilder: (_, _) => // Eksekusi pernyataan/properti program
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  itemBuilder: (_, idx) { // Eksekusi pernyataan/properti program
                    final paket = paketItems[idx]; // Inisialisasi nilai paket
                    final durasiText = paket.durasiHari > 1 // Inisialisasi nilai durasiText
                        ? '/${paket.durasiHari} hari' // Eksekusi pernyataan/properti program
                        : '/hari'; // Eksekusi pernyataan/properti program
                    return SizedBox( // Kembalikan hasil widget/nilai dari fungsi ini
                      width: 288, // Pengaturan ukuran lebar/tinggi elemen
                      child: Material( // Widget anak di dalam pembungkus ini
                        color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                        shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
                          borderRadius: // Pembulatan sudut kotak
                              BorderRadius.circular(TaniSewaRadius.md), // Eksekusi pernyataan/properti program
                          side: BorderSide( // Eksekusi pernyataan/properti program
                            color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                          ),
                        ),
                        child: InkWell( // Widget anak di dalam pembungkus ini
                          borderRadius: // Pembulatan sudut kotak
                              BorderRadius.circular(TaniSewaRadius.md), // Eksekusi pernyataan/properti program
                          onTap: () => _openDetail(state, paket), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          child: Padding( // Beri jarak ruang di sekeliling widget anak
                            padding: const EdgeInsets.all( // Pengaturan jarak isi di dalam elemen
                              TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                            ),
                            child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                              children: [ // Daftar widget anak di dalam tata letak ini
                                TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                                  source: paket.imageSource, // Eksekusi pernyataan/properti program
                                  fallbackCategory: paket.category, // Eksekusi pernyataan/properti program
                                  width: 80, // Pengaturan ukuran lebar/tinggi elemen
                                  height: 80, // Pengaturan ukuran lebar/tinggi elemen
                                  borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
                                ),
                                const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                                    crossAxisAlignment: // Pengaturan perataan posisi elemen anak
                                        CrossAxisAlignment.start, // Eksekusi pernyataan/properti program
                                    mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
                                    children: [ // Daftar widget anak di dalam tata letak ini
                                      Text( // Tampilkan widget teks di layar
                                        paket.name, // Eksekusi pernyataan/properti program
                                        maxLines: 1, // Eksekusi pernyataan/properti program
                                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                                      ),
                                      const SizedBox(height: 2), // Inisialisasi nilai variabel
                                      Text( // Tampilkan widget teks di layar
                                        paket.description, // Eksekusi pernyataan/properti program
                                        maxLines: 1, // Eksekusi pernyataan/properti program
                                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                                        style: // Pengaturan gaya huruf, ukuran, dan warna teks
                                            TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                                          color: // Pengaturan warna elemen
                                              TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                                          fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                                        ),
                                      ),
                                      const SizedBox(height: 4), // Inisialisasi nilai variabel
                                      Text( // Tampilkan widget teks di layar
                                        '${TaniSewaFormatters.rupiah(paket.pricePerDay)}$durasiText', // Format angka nominal menjadi format mata uang Rupiah
                                        style: // Pengaturan gaya huruf, ukuran, dan warna teks
                                            TaniSewaTextStyles.labelLg.copyWith( // Eksekusi pernyataan/properti program
                                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                                          fontFeatures: // Eksekusi pernyataan/properti program
                                              TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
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
              const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
            ],

            // Alat Tersedia 2-column grid (`alat`)
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pengaturan perataan posisi elemen anak
              crossAxisAlignment: CrossAxisAlignment.baseline, // Pengaturan perataan posisi elemen anak
              textBaseline: TextBaseline.alphabetic, // Eksekusi pernyataan/properti program
              children: [ // Daftar widget anak di dalam tata letak ini
                Text('Alat Tersedia', style: TaniSewaTextStyles.titleLg), // Tampilkan widget teks di layar
                Text( // Tampilkan widget teks di layar
                  '${alatItems.length} unit', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

            if (alatItems.isEmpty) // Pengecekan kondisi percabangan
              Container( // Wadah pembungkus dengan padding, warna latar, atau border
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // Pengaturan jarak isi di dalam elemen
                decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                  color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                  border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                ),
                child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Icon( // Tampilkan ikon Material di layar
                      Icons.search_off_rounded, // Eksekusi pernyataan/properti program
                      size: 36, // Eksekusi pernyataan/properti program
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      'Tidak ada alat yang cocok dengan filter saat ini.', // Eksekusi pernyataan/properti program
                      textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                  ],
                ),
              )
            else // Eksekusi pernyataan/properti program
              GridView.builder( // Tampilan tata letak kotak-kotak (grid)
                shrinkWrap: true, // Eksekusi pernyataan/properti program
                physics: const NeverScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
                itemCount: alatItems.length, // Eksekusi pernyataan/properti program
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount( // Eksekusi pernyataan/properti program
                  crossAxisCount: 2, // Eksekusi pernyataan/properti program
                  crossAxisSpacing: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                  mainAxisSpacing: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                  mainAxisExtent: 194, // Eksekusi pernyataan/properti program
                ),
                itemBuilder: (_, idx) { // Eksekusi pernyataan/properti program
                  final alat = alatItems[idx]; // Inisialisasi nilai alat
                  return Material( // Kembalikan hasil widget/nilai dari fungsi ini
                    color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                    shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                      side: BorderSide( // Eksekusi pernyataan/properti program
                        color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                      ),
                    ),
                    clipBehavior: Clip.antiAlias, // Eksekusi pernyataan/properti program
                    child: InkWell( // Widget anak di dalam pembungkus ini
                      onTap: () => _openDetail(state, alat), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                        crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                        children: [ // Daftar widget anak di dalam tata letak ini
                          TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                            source: alat.imageSource, // Eksekusi pernyataan/properti program
                            fallbackCategory: alat.category, // Eksekusi pernyataan/properti program
                            width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                            height: 96, // Pengaturan ukuran lebar/tinggi elemen
                          ),
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: Padding( // Beri jarak ruang di sekeliling widget anak
                              padding: const EdgeInsets.all( // Pengaturan jarak isi di dalam elemen
                                TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                              ),
                              child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                                crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                                mainAxisAlignment: // Pengaturan perataan posisi elemen anak
                                    MainAxisAlignment.spaceBetween, // Eksekusi pernyataan/properti program
                                children: [ // Daftar widget anak di dalam tata letak ini
                                  Column( // Susun widget anak secara vertikal (atas ke bawah)
                                    crossAxisAlignment: // Pengaturan perataan posisi elemen anak
                                        CrossAxisAlignment.start, // Eksekusi pernyataan/properti program
                                    children: [ // Daftar widget anak di dalam tata letak ini
                                      Text( // Tampilkan widget teks di layar
                                        alat.shortName, // Eksekusi pernyataan/properti program
                                        maxLines: 1, // Eksekusi pernyataan/properti program
                                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                                      ),
                                      const SizedBox(height: 2), // Inisialisasi nilai variabel
                                      Text( // Tampilkan widget teks di layar
                                        alat.stock > 0 // Eksekusi pernyataan/properti program
                                            ? 'Stok: ${alat.stock}' // Eksekusi pernyataan/properti program
                                            : 'Stok Habis', // Eksekusi pernyataan/properti program
                                        style: // Pengaturan gaya huruf, ukuran, dan warna teks
                                            TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                                          color: alat.stock > 0 // Pengaturan warna elemen
                                              ? TaniSewaColors.onSurfaceVariant // Eksekusi pernyataan/properti program
                                              : TaniSewaColors.error, // Eksekusi pernyataan/properti program
                                          fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                                          fontFeatures: // Eksekusi pernyataan/properti program
                                              TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text( // Tampilkan widget teks di layar
                                    '${TaniSewaFormatters.rupiah(alat.pricePerDay)}/hr', // Format angka nominal menjadi format mata uang Rupiah
                                    style: TaniSewaTextStyles.labelLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                      color: TaniSewaColors.primary, // Pengaturan warna elemen
                                      fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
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
      bottomBar: TaniSewaPenyewaBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 0, // Eksekusi pernyataan/properti program
        cartCount: state.cartItemCount, // Eksekusi pernyataan/properti program
        onSelect: _onBottomNav, // Eksekusi pernyataan/properti program
      ),
    );
  }
}

/// Detail Alat & Paket (`/detail`)
class DetailAlatScreen extends StatelessWidget { // Definisi class DetailAlatScreen
  const DetailAlatScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final item = state.findCatalogItem(state.selectedCatalogItemId); // Cari data alat/paket yang sedang dipilih
    if (item == null) { // Pengecekan kondisi percabangan
      return const Scaffold(body: Center(child: Text('Alat tidak ditemukan'))); // Kembalikan struktur halaman Scaffold
    }

    final isAvailable = item.type == ItemType.paket || item.stock > 0; // Inisialisasi nilai isAvailable
    final specs = item.specs.isNotEmpty // Inisialisasi nilai specs
        ? item.specs // Eksekusi pernyataan/properti program
        : [ // Eksekusi pernyataan/properti program
            if (item.description.isNotEmpty) item.description, // Pengecekan kondisi percabangan
            'Kondisi unit terawat dan siap operasional di lahan', // Eksekusi pernyataan/properti program
          ];

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: item.type == ItemType.paket ? 'Detail Paket' : 'Detail Alat', // Judul utama yang ditampilkan
        onBack: () => Navigator.pop(context), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
        actions: const [ // Eksekusi pernyataan/properti program
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'), // Eksekusi pernyataan/properti program
        ],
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
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                  source: item.imageSource, // Eksekusi pernyataan/properti program
                  fallbackCategory: item.category, // Eksekusi pernyataan/properti program
                  width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                  height: 208, // Pengaturan ukuran lebar/tinggi elemen
                ),
                Padding( // Beri jarak ruang di sekeliling widget anak
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: Text( // Tampilkan widget teks di layar
                              item.name, // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.headlineMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                          TaniSewaBadge( // Label badge status berwarna
                            label: item.type == ItemType.paket // Teks label yang ditampilkan pada komponen
                                ? 'Paket ${item.durasiHari} Hari' // Eksekusi pernyataan/properti program
                                : (item.stock > 0 // Eksekusi pernyataan/properti program
                                    ? 'Stok: ${item.stock}' // Eksekusi pernyataan/properti program
                                    : 'Stok Habis'), // Eksekusi pernyataan/properti program
                            tone: isAvailable // Eksekusi pernyataan/properti program
                                ? BadgeTone.success // Eksekusi pernyataan/properti program
                                : BadgeTone.error, // Eksekusi pernyataan/properti program
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        'Kategori: ${item.category}', // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Text( // Tampilkan widget teks di layar
                        item.type == ItemType.paket && item.durasiHari > 1 // Eksekusi pernyataan/properti program
                            ? '${TaniSewaFormatters.rupiah(item.pricePerDay)} / ${item.durasiHari} hari' // Format angka nominal menjadi format mata uang Rupiah
                            : '${TaniSewaFormatters.rupiah(item.pricePerDay)} / hari', // Format angka nominal menjadi format mata uang Rupiah
                        style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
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
                  'Spesifikasi & Kelengkapan', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                for (int i = 0; i < specs.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                  if (i > 0) const SizedBox(height: 6), // Pengecekan kondisi percabangan
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Padding( // Beri jarak ruang di sekeliling widget anak
                        padding: EdgeInsets.only(top: 2), // Pengaturan jarak isi di dalam elemen
                        child: Icon( // Tampilkan ikon Material di layar
                          Icons.check_circle_outline_rounded, // Eksekusi pernyataan/properti program
                          size: 18, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Text( // Tampilkan widget teks di layar
                          specs[i], // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
              borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
              border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
            ),
            child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Icon( // Tampilkan ikon Material di layar
                  Icons.verified_user_outlined, // Eksekusi pernyataan/properti program
                  size: 20, // Eksekusi pernyataan/properti program
                  color: TaniSewaColors.primary, // Pengaturan warna elemen
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Text( // Tampilkan widget teks di layar
                    'Kondisi alat difoto oleh admin saat serah terima dan pengembalian serta dicatat dalam riwayat kondisi database.', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                    ),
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
        child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
          children: [ // Daftar widget anak di dalam tata letak ini
            Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
              child: TaniSewaSecondaryButton( // Tombol aksi sekunder dengan garis tepi
                icon: Icons.add_shopping_cart_rounded, // Ikon pendukung pada komponen
                label: isAvailable ? '+ Keranjang' : 'Stok Habis', // Teks label yang ditampilkan pada komponen
                textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                  horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                  vertical: 12, // Eksekusi pernyataan/properti program
                ),
                onTap: isAvailable // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    ? () { // Eksekusi pernyataan/properti program
                        state.addToCart(item.id); // Eksekusi pernyataan/properti program
                        Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                          context, // Eksekusi pernyataan/properti program
                          TaniSewaRoutes.keranjang, // Eksekusi pernyataan/properti program
                        );
                      }
                    : null, // Eksekusi pernyataan/properti program
              ),
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
              child: TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                label: isAvailable ? 'Sewa Sekarang' : 'Tidak Tersedia', // Teks label yang ditampilkan pada komponen
                textStyle: TaniSewaTextStyles.labelSm, // Eksekusi pernyataan/properti program
                padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                  horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                  vertical: 12, // Eksekusi pernyataan/properti program
                ),
                onTap: isAvailable // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    ? () { // Eksekusi pernyataan/properti program
                        state.prepareDirectCheckout(item); // Eksekusi pernyataan/properti program
                        Navigator.pushNamed(context, TaniSewaRoutes.ajukanSewa); // Navigasi berpindah ke halaman tujuan
                      }
                    : null, // Eksekusi pernyataan/properti program
              ),
            ),
          ],
        ),
      ),
    );
  }
}
