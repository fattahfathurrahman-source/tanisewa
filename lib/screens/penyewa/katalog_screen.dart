import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Katalog Alat & Paket (`/katalog`) backed by MySQL `kategori_alat`, `alat`, `paket_sewa`.
class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Menyaring item katalog berdasarkan chip kategori dan kata kunci pencarian.
  bool _matchesFilter(CatalogItem item) {
    final matchesCat = // Cek apakah kategori item cocok dengan chip yang dipilih
        _selectedCategory == 'Semua' || item.category == _selectedCategory;
    if (!matchesCat) return false;
    final q = _searchQuery.trim().toLowerCase(); // Ubah kata kunci jadi huruf kecil agar pencarian tidak sensitif huruf besar/kecil
    if (q.isEmpty) return true; // Jika kotak pencarian kosong, tampilkan semua item kategori tersebut
    return item.name.toLowerCase().contains(q) || // Cocokkan kata kunci ke nama, kategori, atau deskripsi alat
        item.shortName.toLowerCase().contains(q) ||
        item.category.toLowerCase().contains(q) ||
        item.description.toLowerCase().contains(q);
  }

  void _openDetail(TaniSewaState state, CatalogItem item) {
    state.selectedCatalogItemId = item.id;
    Navigator.pushNamed(context, TaniSewaRoutes.detail);
  }

  void _onBottomNav(int index) {
    if (index == 0) return;
    if (index == 1) {
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang);
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final userName = state.currentUser?.name ?? 'Penyewa';
    final categories = [
      'Semua',
      ...state.kategoriList.map((k) => k.namaKategori),
    ];
    final paketItems = state.paketList.where(_matchesFilter).toList();
    final alatItems = state.alatList.where(_matchesFilter).toList();

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Katalog Alat',
        subtitle: '$userName · Penyewa',
        actions: [
          const TaniSewaChatIconButton(tooltip: 'Chat Admin'),
          const TaniSewaProfileIconButton(),
        ],
      ),
      body: RefreshIndicator(
        color: TaniSewaColors.primary,
        onRefresh: state.refreshAllData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.pageMargin,
            vertical: TaniSewaSpacing.gutterMd,
          ),
          children: [
            // Searchbar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.gutterMd,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: TaniSewaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(TaniSewaRadius.full),
                border: Border.all(color: TaniSewaColors.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: TaniSewaColors.primary,
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: TaniSewaTextStyles.bodyMd,
                      decoration: const InputDecoration(
                        hintText: 'Cari alat atau kategori...',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // Category filter chips from MySQL `kategori_alat`
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: TaniSewaSpacing.gutterSm),
                itemBuilder: (_, idx) {
                  final cat = categories[idx];
                  final active = cat == _selectedCategory;
                  return Material(
                    color: active
                        ? TaniSewaColors.primary
                        : TaniSewaColors.surfaceContainerLow,
                    shape: StadiumBorder(
                      side: active
                          ? BorderSide.none
                          : BorderSide(
                              color: TaniSewaColors.outlineVariant,
                            ),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TaniSewaSpacing.gutterMd,
                          vertical: 6,
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TaniSewaTextStyles.labelSm.copyWith(
                              color: active
                                  ? TaniSewaColors.onPrimary
                                  : TaniSewaColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // Paket Sewa horizontal cards (`paket_sewa`)
            if (paketItems.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('Paket Sewa', style: TaniSewaTextStyles.titleLg),
                  Text(
                    'Durasi Fleksibel',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm),
              SizedBox(
                height: 102,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: paketItems.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                  itemBuilder: (_, idx) {
                    final paket = paketItems[idx];
                    final durasiText = paket.durasiHari > 1
                        ? '/${paket.durasiHari} hari'
                        : '/hari';
                    return SizedBox(
                      width: 288,
                      child: Material(
                        color: TaniSewaColors.surfaceContainerLowest,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(TaniSewaRadius.md),
                          side: BorderSide(
                            color: TaniSewaColors.outlineVariant,
                          ),
                        ),
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(TaniSewaRadius.md),
                          onTap: () => _openDetail(state, paket),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              TaniSewaSpacing.gutterSm,
                            ),
                            child: Row(
                              children: [
                                TaniSewaSmartImage(
                                  source: paket.imageSource,
                                  fallbackCategory: paket.category,
                                  width: 80,
                                  height: 80,
                                  borderRadius: TaniSewaRadius.sm,
                                ),
                                const SizedBox(width: TaniSewaSpacing.gutterSm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        paket.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TaniSewaTextStyles.titleMd,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        paket.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            TaniSewaTextStyles.labelSm.copyWith(
                                          color:
                                              TaniSewaColors.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${TaniSewaFormatters.rupiah(paket.pricePerDay)}$durasiText',
                                        style:
                                            TaniSewaTextStyles.labelLg.copyWith(
                                          color: TaniSewaColors.primary,
                                          fontFeatures:
                                              TaniSewaTextStyles.tabular,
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
              const SizedBox(height: TaniSewaSpacing.gutterMd),
            ],

            // Alat Tersedia 2-column grid (`alat`)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('Alat Tersedia', style: TaniSewaTextStyles.titleLg),
                Text(
                  '${alatItems.length} unit',
                  style: TaniSewaTextStyles.monoMd.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),

            if (alatItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                decoration: BoxDecoration(
                  color: TaniSewaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                  border: Border.all(color: TaniSewaColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 36,
                      color: TaniSewaColors.onSurfaceVariant,
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm),
                    Text(
                      'Tidak ada alat yang cocok dengan filter saat ini.',
                      textAlign: TextAlign.center,
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: alatItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: TaniSewaSpacing.gutterMd,
                  mainAxisSpacing: TaniSewaSpacing.gutterMd,
                  mainAxisExtent: 194,
                ),
                itemBuilder: (_, idx) {
                  final alat = alatItems[idx];
                  return Material(
                    color: TaniSewaColors.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                      side: BorderSide(
                        color: TaniSewaColors.outlineVariant,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openDetail(state, alat),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TaniSewaSmartImage(
                            source: alat.imageSource,
                            fallbackCategory: alat.category,
                            width: double.infinity,
                            height: 96,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(
                                TaniSewaSpacing.gutterSm,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alat.shortName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TaniSewaTextStyles.titleMd,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        alat.stock > 0
                                            ? 'Stok: ${alat.stock}'
                                            : 'Stok Habis',
                                        style:
                                            TaniSewaTextStyles.labelSm.copyWith(
                                          color: alat.stock > 0
                                              ? TaniSewaColors.onSurfaceVariant
                                              : TaniSewaColors.error,
                                          fontWeight: FontWeight.w500,
                                          fontFeatures:
                                              TaniSewaTextStyles.tabular,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${TaniSewaFormatters.rupiah(alat.pricePerDay)}/hr',
                                    style: TaniSewaTextStyles.labelLg.copyWith(
                                      color: TaniSewaColors.primary,
                                      fontFeatures: TaniSewaTextStyles.tabular,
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
      bottomBar: TaniSewaPenyewaBottomNav(
        currentIndex: 0,
        cartCount: state.cartItemCount,
        onSelect: _onBottomNav,
      ),
    );
  }
}

/// Detail Alat & Paket (`/detail`)
class DetailAlatScreen extends StatelessWidget {
  const DetailAlatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final item = state.findCatalogItem(state.selectedCatalogItemId);
    if (item == null) {
      return const Scaffold(body: Center(child: Text('Alat tidak ditemukan')));
    }

    final isAvailable = item.type == ItemType.paket || item.stock > 0;
    final specs = item.specs.isNotEmpty
        ? item.specs
        : [
            if (item.description.isNotEmpty) item.description,
            'Kondisi unit terawat dan siap operasional di lahan',
          ];

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: item.type == ItemType.paket ? 'Detail Paket' : 'Detail Alat',
        onBack: () => Navigator.pop(context),
        actions: const [
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
        ),
        children: [
          Container(
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TaniSewaSmartImage(
                  source: item.imageSource,
                  fallbackCategory: item.category,
                  width: double.infinity,
                  height: 208,
                ),
                Padding(
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: TaniSewaTextStyles.headlineMd,
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm),
                          TaniSewaBadge(
                            label: item.type == ItemType.paket
                                ? 'Paket ${item.durasiHari} Hari'
                                : (item.stock > 0
                                    ? 'Stok: ${item.stock}'
                                    : 'Stok Habis'),
                            tone: isAvailable
                                ? BadgeTone.success
                                : BadgeTone.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs),
                      Text(
                        'Kategori: ${item.category}',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm),
                      Text(
                        item.type == ItemType.paket && item.durasiHari > 1
                            ? '${TaniSewaFormatters.rupiah(item.pricePerDay)} / ${item.durasiHari} hari'
                            : '${TaniSewaFormatters.rupiah(item.pricePerDay)} / hari',
                        style: TaniSewaTextStyles.titleLg.copyWith(
                          color: TaniSewaColors.primary,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spesifikasi & Kelengkapan',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                for (int i = 0; i < specs.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: TaniSewaColors.primary,
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                      Expanded(
                        child: Text(
                          specs[i],
                          style: TaniSewaTextStyles.bodyMd.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: TaniSewaColors.primary,
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'Kondisi alat difoto oleh admin saat serah terima dan pengembalian serta dicatat dalam riwayat kondisi database.',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomBar: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
        ),
        decoration: BoxDecoration(
          color: TaniSewaColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: TaniSewaColors.outlineVariant),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TaniSewaSecondaryButton(
                icon: Icons.add_shopping_cart_rounded,
                label: isAvailable ? '+ Keranjang' : 'Stok Habis',
                textStyle: TaniSewaTextStyles.labelSm,
                padding: const EdgeInsets.symmetric(
                  horizontal: TaniSewaSpacing.gutterMd,
                  vertical: 12,
                ),
                onTap: isAvailable
                    ? () {
                        state.addToCart(item.id);
                        Navigator.pushReplacementNamed(
                          context,
                          TaniSewaRoutes.keranjang,
                        );
                      }
                    : null,
              ),
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm),
            Expanded(
              child: TaniSewaPrimaryButton(
                label: isAvailable ? 'Sewa Sekarang' : 'Tidak Tersedia',
                textStyle: TaniSewaTextStyles.labelSm,
                padding: const EdgeInsets.symmetric(
                  horizontal: TaniSewaSpacing.gutterMd,
                  vertical: 12,
                ),
                onTap: isAvailable
                    ? () {
                        state.prepareDirectCheckout(item);
                        Navigator.pushNamed(context, TaniSewaRoutes.ajukanSewa);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
