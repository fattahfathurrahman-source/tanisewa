part of 'keranjang_checkout_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Keranjang Sewa: atur jumlah unit & pilih item sebelum checkout.
// ============================================================================

class KeranjangScreen extends StatelessWidget { // Definisi class KeranjangScreen
  const KeranjangScreen({super.key}); // Inisialisasi nilai variabel

  void _backToKatalog(BuildContext context) { // Eksekusi pernyataan/properti program
    if (Navigator.canPop(context)) { // Pengecekan kondisi percabangan
      Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // Pindah halaman dan ganti halaman saat ini dari riwayat
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final entries = state.cart; // Inisialisasi nilai entries
    final allChecked = state.areAllCartChecked; // Inisialisasi nilai allChecked
    final checkedUnits = state.checkedCartUnits; // Inisialisasi nilai checkedUnits
    final dailyTotal = state.checkedCartDailyTotal; // Inisialisasi nilai dailyTotal

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Keranjang Saya (${entries.length})', // Judul utama yang ditampilkan
        onBack: () => _backToKatalog(context), // Eksekusi pernyataan/properti program
        actions: const [ // Eksekusi pernyataan/properti program
          TaniSewaChatIconButton(tooltip: 'Chat Admin'), // Eksekusi pernyataan/properti program
        ],
      ),
      body: entries.isEmpty // Eksekusi pernyataan/properti program
          ? Center( // Eksekusi pernyataan/properti program
              child: Padding( // Beri jarak ruang di sekeliling widget anak
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // Pengaturan jarak isi di dalam elemen
                child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                  mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Icon( // Tampilkan ikon Material di layar
                      Icons.remove_shopping_cart_outlined, // Eksekusi pernyataan/properti program
                      size: 48, // Eksekusi pernyataan/properti program
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      'Keranjang sewa masih kosong', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.titleLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      'Pilih alat atau paket sewa dari katalog TaniSewa untuk mulai menyewa.', // Eksekusi pernyataan/properti program
                      textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterLg), // Inisialisasi nilai variabel
                    TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                      label: 'Lihat Katalog Alat', // Teks label yang ditampilkan pada komponen
                      expand: false, // Eksekusi pernyataan/properti program
                      onTap: () => Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                        context, // Eksekusi pernyataan/properti program
                        TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView( // Daftar konten yang dapat digulir (scroll)
              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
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
                      Container( // Wadah pembungkus dengan padding, warna latar, atau border
                        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                          horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                          vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                        ),
                        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                          color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                          border: Border( // Garis tepi pembungkus
                            bottom: BorderSide( // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                            ),
                          ),
                        ),
                        child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                          children: [ // Daftar widget anak di dalam tata letak ini
                            SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                              width: 22, // Pengaturan ukuran lebar/tinggi elemen
                              height: 22, // Pengaturan ukuran lebar/tinggi elemen
                              child: Checkbox( // Widget anak di dalam pembungkus ini
                                value: allChecked, // Eksekusi pernyataan/properti program
                                onChanged: (v) => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                                    state.toggleAllCart(v ?? false), // Eksekusi pernyataan/properti program
                              ),
                            ),
                            const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                            Icon( // Tampilkan ikon Material di layar
                              Icons.storefront_outlined, // Eksekusi pernyataan/properti program
                              size: 18, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.primary, // Pengaturan warna elemen
                            ),
                            const SizedBox(width: 6), // Inisialisasi nilai variabel
                            Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                              child: Text( // Tampilkan widget teks di layar
                                'TaniSewa · Gudang Tumpang', // Eksekusi pernyataan/properti program
                                style: TaniSewaTextStyles.labelLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                              ),
                            ),
                            InkWell( // Eksekusi pernyataan/properti program
                              onTap: () => Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                                context, // Eksekusi pernyataan/properti program
                                TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
                              ),
                              child: Text( // Tampilkan widget teks di layar
                                '+ Tambah', // Eksekusi pernyataan/properti program
                                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                  color: TaniSewaColors.primary, // Pengaturan warna elemen
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (int i = 0; i < entries.length; i++) // Perulangan untuk memproses setiap item dalam daftar
                        _CartItemTile( // Eksekusi pernyataan/properti program
                          entry: entries[i], // Eksekusi pernyataan/properti program
                          item: state.findCatalogItem(entries[i].itemId), // Eksekusi pernyataan/properti program
                          showBottomBorder: i < entries.length - 1, // Eksekusi pernyataan/properti program
                        ),
                    ],
                  ),
                ),
              ],
            ),
      bottomBar: Column( // Susun widget anak secara vertikal (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
        children: [ // Daftar widget anak di dalam tata letak ini
          Container( // Wadah pembungkus dengan padding, warna latar, atau border
            padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
              horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
              vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
            ),
            decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
              color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
              border: Border( // Garis tepi pembungkus
                top: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              ),
            ),
            child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                GestureDetector( // Eksekusi pernyataan/properti program
                  onTap: () => state.toggleAllCart(!allChecked), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                  child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                    children: [ // Daftar widget anak di dalam tata letak ini
                      SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                        width: 22, // Pengaturan ukuran lebar/tinggi elemen
                        height: 22, // Pengaturan ukuran lebar/tinggi elemen
                        child: Checkbox( // Widget anak di dalam pembungkus ini
                          value: allChecked, // Eksekusi pernyataan/properti program
                          onChanged: (v) => state.toggleAllCart(v ?? false), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                        ),
                      ),
                      const SizedBox(width: 6), // Inisialisasi nilai variabel
                      Text('Semua', style: TaniSewaTextStyles.labelSm), // Tampilkan widget teks di layar
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.end, // Pengaturan perataan posisi elemen anak
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Text( // Tampilkan widget teks di layar
                        'Tarif / Hari', // Eksekusi pernyataan/properti program
                        maxLines: 1, // Eksekusi pernyataan/properti program
                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                        ),
                      ),
                      Text( // Tampilkan widget teks di layar
                        TaniSewaFormatters.rupiah(dailyTotal), // Format angka nominal menjadi format mata uang Rupiah
                        maxLines: 1, // Eksekusi pernyataan/properti program
                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                TaniSewaPrimaryButton( // Tombol aksi utama berwarna primer TaniSewa
                  label: 'Checkout ($checkedUnits)', // Teks label yang ditampilkan pada komponen
                  expand: false, // Eksekusi pernyataan/properti program
                  padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                    horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                    vertical: 12, // Eksekusi pernyataan/properti program
                  ),
                  onTap: checkedUnits > 0 // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      ? () { // Eksekusi pernyataan/properti program
                          state.prepareCheckoutFromCart(); // Eksekusi pernyataan/properti program
                          Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                            context, // Eksekusi pernyataan/properti program
                            TaniSewaRoutes.ajukanSewa, // Eksekusi pernyataan/properti program
                          );
                        }
                      : null, // Eksekusi pernyataan/properti program
                ),
              ],
            ),
          ),
          TaniSewaPenyewaBottomNav( // Eksekusi pernyataan/properti program
            currentIndex: 1, // Eksekusi pernyataan/properti program
            cartCount: entries.length, // Eksekusi pernyataan/properti program
            onSelect: (idx) { // Eksekusi pernyataan/properti program
              if (idx == 0) { // Pengecekan kondisi percabangan
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // Pindah halaman dan ganti halaman saat ini dari riwayat
              } else if (idx == 2) { // Pengecekan kondisi percabangan
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // Pindah halaman dan ganti halaman saat ini dari riwayat
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget { // Definisi class _CartItemTile
  final CartEntry entry; // Inisialisasi nilai variabel
  final CatalogItem? item; // Inisialisasi nilai variabel
  final bool showBottomBorder; // Inisialisasi nilai variabel

  const _CartItemTile({ // Inisialisasi nilai variabel
    required this.entry, // Parameter properti yang diterima oleh class ini
    required this.item, // Parameter properti yang diterima oleh class ini
    required this.showBottomBorder, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final catalogItem = item; // Inisialisasi nilai catalogItem
    if (catalogItem == null) return const SizedBox.shrink(); // Pengecekan kondisi percabangan
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState

    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        border: showBottomBorder // Garis tepi pembungkus
            ? Border( // Eksekusi pernyataan/properti program
                bottom: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              )
            : null, // Eksekusi pernyataan/properti program
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
        children: [ // Daftar widget anak di dalam tata letak ini
          Padding( // Beri jarak ruang di sekeliling widget anak
            padding: const EdgeInsets.only(top: 24), // Pengaturan jarak isi di dalam elemen
            child: SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
              width: 22, // Pengaturan ukuran lebar/tinggi elemen
              height: 22, // Pengaturan ukuran lebar/tinggi elemen
              child: Checkbox( // Widget anak di dalam pembungkus ini
                value: entry.checked, // Eksekusi pernyataan/properti program
                onChanged: (v) => // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    state.toggleCartItem(entry.itemId, v ?? false), // Eksekusi pernyataan/properti program
              ),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
            source: catalogItem.imageSource, // Eksekusi pernyataan/properti program
            fallbackCategory: catalogItem.category, // Eksekusi pernyataan/properti program
            width: 80, // Pengaturan ukuran lebar/tinggi elemen
            height: 80, // Pengaturan ukuran lebar/tinggi elemen
            borderRadius: TaniSewaRadius.sm, // Pembulatan sudut kotak
            showBorder: true, // Eksekusi pernyataan/properti program
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              children: [ // Daftar widget anak di dalam tata letak ini
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        catalogItem.name, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                      ),
                    ),
                    InkWell( // Eksekusi pernyataan/properti program
                      onTap: () => state.removeCartItem(entry.itemId), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      borderRadius: BorderRadius.circular(4), // Pembulatan sudut kotak
                      child: Padding( // Beri jarak ruang di sekeliling widget anak
                        padding: EdgeInsets.all(2), // Pengaturan jarak isi di dalam elemen
                        child: Icon( // Tampilkan ikon Material di layar
                          Icons.delete_outline_rounded, // Eksekusi pernyataan/properti program
                          size: 18, // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // Inisialisasi nilai variabel
                Container( // Wadah pembungkus dengan padding, warna latar, atau border
                  padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                    horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
                    vertical: 3, // Eksekusi pernyataan/properti program
                  ),
                  decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                    color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
                  ),
                  child: Text( // Tampilkan widget teks di layar
                    catalogItem.type == ItemType.paket // Eksekusi pernyataan/properti program
                        ? '${catalogItem.category} · Paket' // Eksekusi pernyataan/properti program
                        : '${catalogItem.category} · Stok ${catalogItem.stock}', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                  ),
                ),
                const SizedBox(height: 8), // Inisialisasi nilai variabel
                Row( // Susun widget anak secara horizontal (kiri ke kanan)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                      child: Text( // Tampilkan widget teks di layar
                        '${TaniSewaFormatters.rupiah(catalogItem.unitDailyRate)}/hr', // Format angka nominal menjadi format mata uang Rupiah
                        maxLines: 1, // Eksekusi pernyataan/properti program
                        overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                    const SizedBox(width: 6), // Inisialisasi nilai variabel
                    Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // Pembulatan sudut kotak
                        border: Border.all( // Garis tepi pembungkus
                          color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                        ),
                      ),
                      clipBehavior: Clip.antiAlias, // Eksekusi pernyataan/properti program
                      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
                        children: [ // Daftar widget anak di dalam tata letak ini
                          _QtyStepButton( // Eksekusi pernyataan/properti program
                            label: '-', // Teks label yang ditampilkan pada komponen
                            color: TaniSewaColors.onSurface, // Pengaturan warna elemen
                            onTap: () => state.updateCartQty(entry.itemId, -1), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          ),
                          SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                            width: 28, // Pengaturan ukuran lebar/tinggi elemen
                            child: Text( // Tampilkan widget teks di layar
                              '${entry.quantity}', // Eksekusi pernyataan/properti program
                              textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                              ),
                            ),
                          ),
                          _QtyStepButton( // Eksekusi pernyataan/properti program
                            label: '+', // Teks label yang ditampilkan pada komponen
                            color: TaniSewaColors.primary, // Pengaturan warna elemen
                            onTap: () => state.updateCartQty(entry.itemId, 1), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                          ),
                        ],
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

class _QtyStepButton extends StatelessWidget { // Definisi class _QtyStepButton
  final String label; // Inisialisasi nilai variabel
  final Color color; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _QtyStepButton({ // Inisialisasi nilai variabel
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.color, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
      child: InkWell( // Widget anak di dalam pembungkus ini
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
          width: 28, // Pengaturan ukuran lebar/tinggi elemen
          height: 28, // Pengaturan ukuran lebar/tinggi elemen
          child: Center( // Widget anak di dalam pembungkus ini
            child: Text( // Tampilkan widget teks di layar
              label, // Eksekusi pernyataan/properti program
              style: TaniSewaTextStyles.labelLg.copyWith(color: color), // Pengaturan gaya huruf, ukuran, dan warna teks
            ),
          ),
        ),
      ),
    );
  }
}

/// Ajukan Sewa (`/ajukan-sewa`) -> creates real `transaksi_sewa` & `detail_transaksi` in MySQL.
