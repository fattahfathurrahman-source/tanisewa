part of 'keranjang_checkout_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Keranjang Sewa: atur jumlah unit & pilih item sebelum checkout.
// ============================================================================

class KeranjangScreen extends StatelessWidget { // halaman KeranjangScreen
  const KeranjangScreen({super.key}); // siapkan variabel data

  void _backToKatalog(BuildContext context) { // jalankan perintah ini
    if (Navigator.canPop(context)) { // cek kondisi sebelum lanjut
      Navigator.pop(context); // tutup halaman ini dan kembali
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // pindah ke halaman baru dan tutup halaman ini
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final entries = state.cart; // siapkan variabel entries
    final allChecked = state.areAllCartChecked; // siapkan variabel allChecked
    final checkedUnits = state.checkedCartUnits; // siapkan variabel checkedUnits
    final dailyTotal = state.checkedCartDailyTotal; // siapkan variabel dailyTotal

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Keranjang Saya (${entries.length})', // judul utama
        onBack: () => _backToKatalog(context), // isi nilai untuk onBack
        actions: const [ // isi nilai untuk actions
          TaniSewaChatIconButton(tooltip: 'Chat Admin'), // isi nilai untuk TaniSewaChatIconButton(tooltip
        ],
      ),
      body: entries.isEmpty // isi nilai untuk body
          ? Center( // jalankan perintah ini
              child: Padding( // beri jarak di sekeliling isi
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // atur jarak di dalam kotak
                child: Column( // susun ke bawah (atas ke bawah)
                  mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                  children: [ // isi komponen di dalamnya
                    Icon( // gambar ikon
                      Icons.remove_shopping_cart_outlined, // jalankan perintah ini
                      size: 48, // isi nilai untuk size
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      'Keranjang sewa masih kosong', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.titleLg, // atur bentuk, ukuran, dan warna tulisan
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      'Pilih alat atau paket sewa dari katalog TaniSewa untuk mulai menyewa.', // teks yang dikirim atau ditampilkan
                      textAlign: TextAlign.center, // isi nilai untuk textAlign
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterLg), // siapkan variabel data
                    TaniSewaPrimaryButton( // tombol utama warna coklat bata
                      label: 'Lihat Katalog Alat', // tulisan pada tombol/label
                      expand: false, // isi nilai untuk expand
                      onTap: () => Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                        context, // jalankan perintah ini
                        TaniSewaRoutes.katalog, // jalankan perintah ini
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView( // daftar yang bisa digeser naik-turun
              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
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
                      Container( // kotak pembungkus tampilan
                        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                          horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                          vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
                        ),
                        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                          color: TaniSewaColors.surfaceContainerLow, // atur warna
                          border: Border( // garis pinggir kotak
                            bottom: BorderSide( // isi nilai untuk bottom
                              color: TaniSewaColors.outlineVariant, // atur warna
                            ),
                          ),
                        ),
                        child: Row( // susun ke samping (kiri ke kanan)
                          children: [ // isi komponen di dalamnya
                            SizedBox( // kasih jarak spasi antar elemen
                              width: 22, // atur ukuran lebar atau tinggi
                              height: 22, // atur ukuran lebar atau tinggi
                              child: Checkbox( // komponen tunggal di dalamnya
                                value: allChecked, // isi nilai untuk value
                                onChanged: (v) => // aksi saat tombol ditekan atau diubah
                                    state.toggleAllCart(v ?? false), // jalankan perintah ini
                              ),
                            ),
                            const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                            Icon( // gambar ikon
                              Icons.storefront_outlined, // jalankan perintah ini
                              size: 18, // isi nilai untuk size
                              color: TaniSewaColors.primary, // atur warna
                            ),
                            const SizedBox(width: 6), // siapkan variabel data
                            Expanded( // isi sisa ruang yang masih kosong
                              child: Text( // tulisan yang tampil di layar
                                'TaniSewa · Gudang Tumpang', // teks yang dikirim atau ditampilkan
                                style: TaniSewaTextStyles.labelLg, // atur bentuk, ukuran, dan warna tulisan
                              ),
                            ),
                            InkWell( // jalankan perintah ini
                              onTap: () => Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                                context, // jalankan perintah ini
                                TaniSewaRoutes.katalog, // jalankan perintah ini
                              ),
                              child: Text( // tulisan yang tampil di layar
                                '+ Tambah', // teks yang dikirim atau ditampilkan
                                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                  color: TaniSewaColors.primary, // atur warna
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (int i = 0; i < entries.length; i++) // ulang untuk semua data di daftar
                        _CartItemTile( // jalankan perintah ini
                          entry: entries[i], // isi nilai untuk entry
                          item: state.findCatalogItem(entries[i].itemId), // isi nilai untuk item
                          showBottomBorder: i < entries.length - 1, // isi nilai untuk showBottomBorder
                        ),
                    ],
                  ),
                ),
              ],
            ),
      bottomBar: Column( // susun ke bawah (atas ke bawah)
        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
        children: [ // isi komponen di dalamnya
          Container( // kotak pembungkus tampilan
            padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
              horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
              vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
            ),
            decoration: BoxDecoration( // pengaturan warna dan sudut kotak
              color: TaniSewaColors.surfaceContainerLowest, // atur warna
              border: Border( // garis pinggir kotak
                top: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
              ),
            ),
            child: Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                GestureDetector( // jalankan perintah ini
                  onTap: () => state.toggleAllCart(!allChecked), // aksi saat tombol ditekan atau diubah
                  child: Row( // susun ke samping (kiri ke kanan)
                    mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                    children: [ // isi komponen di dalamnya
                      SizedBox( // kasih jarak spasi antar elemen
                        width: 22, // atur ukuran lebar atau tinggi
                        height: 22, // atur ukuran lebar atau tinggi
                        child: Checkbox( // komponen tunggal di dalamnya
                          value: allChecked, // isi nilai untuk value
                          onChanged: (v) => state.toggleAllCart(v ?? false), // aksi saat tombol ditekan atau diubah
                        ),
                      ),
                      const SizedBox(width: 6), // siapkan variabel data
                      Text('Semua', style: TaniSewaTextStyles.labelSm), // tulisan yang tampil di layar
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: Column( // susun ke bawah (atas ke bawah)
                    crossAxisAlignment: CrossAxisAlignment.end, // atur posisi rata kiri/tengah/kanan
                    children: [ // isi komponen di dalamnya
                      Text( // tulisan yang tampil di layar
                        'Tarif / Hari', // teks yang dikirim atau ditampilkan
                        maxLines: 1, // isi nilai untuk maxLines
                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                          fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                        ),
                      ),
                      Text( // tulisan yang tampil di layar
                        TaniSewaFormatters.rupiah(dailyTotal), // ubah angka jadi tulisan Rupiah
                        maxLines: 1, // isi nilai untuk maxLines
                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                        style: TaniSewaTextStyles.titleLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
                          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                TaniSewaPrimaryButton( // tombol utama warna coklat bata
                  label: 'Checkout ($checkedUnits)', // tulisan pada tombol/label
                  expand: false, // isi nilai untuk expand
                  padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                    horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                    vertical: 12, // isi nilai untuk vertical
                  ),
                  onTap: checkedUnits > 0 // aksi saat tombol ditekan atau diubah
                      ? () { // jalankan perintah ini
                          state.prepareCheckoutFromCart(); // jalankan perintah ini
                          Navigator.pushNamed( // buka halaman berikutnya
                            context, // jalankan perintah ini
                            TaniSewaRoutes.ajukanSewa, // jalankan perintah ini
                          );
                        }
                      : null, // isi nilai untuk 
                ),
              ],
            ),
          ),
          TaniSewaPenyewaBottomNav( // jalankan perintah ini
            currentIndex: 1, // isi nilai untuk currentIndex
            cartCount: entries.length, // isi nilai untuk cartCount
            onSelect: (idx) { // isi nilai untuk onSelect
              if (idx == 0) { // cek kondisi sebelum lanjut
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog); // pindah ke halaman baru dan tutup halaman ini
              } else if (idx == 2) { // cek kondisi sebelum lanjut
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat); // pindah ke halaman baru dan tutup halaman ini
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget { // cetakan data _CartItemTile
  final CartEntry entry; // siapkan variabel data
  final CatalogItem? item; // siapkan variabel data
  final bool showBottomBorder; // siapkan variabel data

  const _CartItemTile({ // siapkan variabel data
    required this.entry, // data wajib yang diterima bagian ini
    required this.item, // data wajib yang diterima bagian ini
    required this.showBottomBorder, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final catalogItem = item; // siapkan variabel catalogItem
    if (catalogItem == null) return const SizedBox.shrink(); // cek kalau datanya belum ada
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang

    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        border: showBottomBorder // garis pinggir kotak
            ? Border( // jalankan perintah ini
                bottom: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
              )
            : null, // isi nilai untuk 
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
        children: [ // isi komponen di dalamnya
          Padding( // beri jarak di sekeliling isi
            padding: const EdgeInsets.only(top: 24), // atur jarak di dalam kotak
            child: SizedBox( // kasih jarak spasi antar elemen
              width: 22, // atur ukuran lebar atau tinggi
              height: 22, // atur ukuran lebar atau tinggi
              child: Checkbox( // komponen tunggal di dalamnya
                value: entry.checked, // isi nilai untuk value
                onChanged: (v) => // aksi saat tombol ditekan atau diubah
                    state.toggleCartItem(entry.itemId, v ?? false), // jalankan perintah ini
              ),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
          TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
            source: catalogItem.imageSource, // isi nilai untuk source
            fallbackCategory: catalogItem.category, // isi nilai untuk fallbackCategory
            width: 80, // atur ukuran lebar atau tinggi
            height: 80, // atur ukuran lebar atau tinggi
            borderRadius: TaniSewaRadius.sm, // bikin sudut kotak agak melengkung
            showBorder: true, // isi nilai untuk showBorder
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              children: [ // isi komponen di dalamnya
                Row( // susun ke samping (kiri ke kanan)
                  crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        catalogItem.name, // jalankan perintah ini
                        style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                      ),
                    ),
                    InkWell( // jalankan perintah ini
                      onTap: () => state.removeCartItem(entry.itemId), // aksi saat tombol ditekan atau diubah
                      borderRadius: BorderRadius.circular(4), // bikin sudut kotak agak melengkung
                      child: Padding( // beri jarak di sekeliling isi
                        padding: EdgeInsets.all(2), // atur jarak di dalam kotak
                        child: Icon( // gambar ikon
                          Icons.delete_outline_rounded, // jalankan perintah ini
                          size: 18, // isi nilai untuk size
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4), // siapkan variabel data
                Container( // kotak pembungkus tampilan
                  padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                    horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
                    vertical: 3, // isi nilai untuk vertical
                  ),
                  decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                    color: TaniSewaColors.surfaceContainerLow, // atur warna
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
                  ),
                  child: Text( // tulisan yang tampil di layar
                    catalogItem.type == ItemType.paket // jalankan perintah ini
                        ? '${catalogItem.category} · Paket' // jalankan perintah ini
                        : '${catalogItem.category} · Stok ${catalogItem.stock}', // isi nilai untuk 
                    style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                  ),
                ),
                const SizedBox(height: 8), // siapkan variabel data
                Row( // susun ke samping (kiri ke kanan)
                  children: [ // isi komponen di dalamnya
                    Expanded( // isi sisa ruang yang masih kosong
                      child: Text( // tulisan yang tampil di layar
                        '${TaniSewaFormatters.rupiah(catalogItem.unitDailyRate)}/hr', // ubah angka jadi tulisan Rupiah
                        maxLines: 1, // isi nilai untuk maxLines
                        overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                        style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.primary, // atur warna
                        ),
                      ),
                    ),
                    const SizedBox(width: 6), // siapkan variabel data
                    Container( // kotak pembungkus tampilan
                      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                        borderRadius: BorderRadius.circular(TaniSewaRadius.sm), // bikin sudut kotak agak melengkung
                        border: Border.all( // garis pinggir kotak
                          color: TaniSewaColors.outlineVariant, // atur warna
                        ),
                      ),
                      clipBehavior: Clip.antiAlias, // isi nilai untuk clipBehavior
                      child: Row( // susun ke samping (kiri ke kanan)
                        mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
                        children: [ // isi komponen di dalamnya
                          _QtyStepButton( // jalankan perintah ini
                            label: '-', // tulisan pada tombol/label
                            color: TaniSewaColors.onSurface, // atur warna
                            onTap: () => state.updateCartQty(entry.itemId, -1), // aksi saat tombol ditekan atau diubah
                          ),
                          SizedBox( // kasih jarak spasi antar elemen
                            width: 28, // atur ukuran lebar atau tinggi
                            child: Text( // tulisan yang tampil di layar
                              '${entry.quantity}', // teks yang dikirim atau ditampilkan
                              textAlign: TextAlign.center, // isi nilai untuk textAlign
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                              ),
                            ),
                          ),
                          _QtyStepButton( // jalankan perintah ini
                            label: '+', // tulisan pada tombol/label
                            color: TaniSewaColors.primary, // atur warna
                            onTap: () => state.updateCartQty(entry.itemId, 1), // aksi saat tombol ditekan atau diubah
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

class _QtyStepButton extends StatelessWidget { // cetakan data _QtyStepButton
  final String label; // siapkan variabel data
  final Color color; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _QtyStepButton({ // siapkan variabel data
    required this.label, // data wajib yang diterima bagian ini
    required this.color, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: TaniSewaColors.surfaceContainerLow, // atur warna
      child: InkWell( // komponen tunggal di dalamnya
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: SizedBox( // kasih jarak spasi antar elemen
          width: 28, // atur ukuran lebar atau tinggi
          height: 28, // atur ukuran lebar atau tinggi
          child: Center( // komponen tunggal di dalamnya
            child: Text( // tulisan yang tampil di layar
              label, // jalankan perintah ini
              style: TaniSewaTextStyles.labelLg.copyWith(color: color), // atur bentuk, ukuran, dan warna tulisan
            ),
          ),
        ),
      ),
    );
  }
}

/// Ajukan Sewa (`/ajukan-sewa`) -> creates real `transaksi_sewa` & `detail_transaksi` in MySQL.
