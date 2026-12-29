part of 'keranjang_checkout_screens.dart';

// ============================================================================
// Halaman Keranjang Sewa: atur jumlah unit & pilih item sebelum checkout.
// ============================================================================

class KeranjangScreen extends StatelessWidget {
  const KeranjangScreen({super.key});

  void _backToKatalog(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final entries = state.cart;
    final allChecked = state.areAllCartChecked;
    final checkedUnits = state.checkedCartUnits;
    final dailyTotal = state.checkedCartDailyTotal;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Keranjang Saya (${entries.length})',
        onBack: () => _backToKatalog(context),
        actions: const [
          TaniSewaChatIconButton(tooltip: 'Chat Admin'),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.remove_shopping_cart_outlined,
                      size: 48,
                      color: TaniSewaColors.onSurfaceVariant,
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterMd),
                    Text(
                      'Keranjang sewa masih kosong',
                      style: TaniSewaTextStyles.titleLg,
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterXs),
                    Text(
                      'Pilih alat atau paket sewa dari katalog TaniSewa untuk mulai menyewa.',
                      textAlign: TextAlign.center,
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterLg),
                    TaniSewaPrimaryButton(
                      label: 'Lihat Katalog Alat',
                      expand: false,
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        TaniSewaRoutes.katalog,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.pageMargin,
                vertical: TaniSewaSpacing.gutterSm,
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
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TaniSewaSpacing.gutterMd,
                          vertical: TaniSewaSpacing.gutterSm,
                        ),
                        decoration: BoxDecoration(
                          color: TaniSewaColors.surfaceContainerLow,
                          border: Border(
                            bottom: BorderSide(
                              color: TaniSewaColors.outlineVariant,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: allChecked,
                                onChanged: (v) =>
                                    state.toggleAllCart(v ?? false),
                              ),
                            ),
                            const SizedBox(width: TaniSewaSpacing.gutterSm),
                            Icon(
                              Icons.storefront_outlined,
                              size: 18,
                              color: TaniSewaColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'TaniSewa · Gudang Tumpang',
                                style: TaniSewaTextStyles.labelLg,
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.pushReplacementNamed(
                                context,
                                TaniSewaRoutes.katalog,
                              ),
                              child: Text(
                                '+ Tambah',
                                style: TaniSewaTextStyles.labelSm.copyWith(
                                  color: TaniSewaColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (int i = 0; i < entries.length; i++)
                        _CartItemTile(
                          entry: entries[i],
                          item: state.findCatalogItem(entries[i].itemId),
                          showBottomBorder: i < entries.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
            ),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TaniSewaSpacing.pageMargin,
              vertical: TaniSewaSpacing.gutterSm,
            ),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              border: Border(
                top: BorderSide(color: TaniSewaColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => state.toggleAllCart(!allChecked),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: allChecked,
                          onChanged: (v) => state.toggleAllCart(v ?? false),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('Semua', style: TaniSewaTextStyles.labelSm),
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Tarif / Hari',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        TaniSewaFormatters.rupiah(dailyTotal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TaniSewaTextStyles.titleLg.copyWith(
                          color: TaniSewaColors.primary,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm),
                TaniSewaPrimaryButton(
                  label: 'Checkout ($checkedUnits)',
                  expand: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: TaniSewaSpacing.gutterMd,
                    vertical: 12,
                  ),
                  onTap: checkedUnits > 0
                      ? () {
                          state.prepareCheckoutFromCart();
                          Navigator.pushNamed(
                            context,
                            TaniSewaRoutes.ajukanSewa,
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
          TaniSewaPenyewaBottomNav(
            currentIndex: 1,
            cartCount: entries.length,
            onSelect: (idx) {
              if (idx == 0) {
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog);
              } else if (idx == 2) {
                Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartEntry entry;
  final CatalogItem? item;
  final bool showBottomBorder;

  const _CartItemTile({
    required this.entry,
    required this.item,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    final catalogItem = item;
    if (catalogItem == null) return const SizedBox.shrink();
    final state = TaniSewaScope.of(context);

    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
      decoration: BoxDecoration(
        border: showBottomBorder
            ? Border(
                bottom: BorderSide(color: TaniSewaColors.outlineVariant),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: entry.checked,
                onChanged: (v) =>
                    state.toggleCartItem(entry.itemId, v ?? false),
              ),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm),
          TaniSewaSmartImage(
            source: catalogItem.imageSource,
            fallbackCategory: catalogItem.category,
            width: 80,
            height: 80,
            borderRadius: TaniSewaRadius.sm,
            showBorder: true,
          ),
          const SizedBox(width: TaniSewaSpacing.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        catalogItem.name,
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    InkWell(
                      onTap: () => state.removeCartItem(entry.itemId),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TaniSewaSpacing.gutterSm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: TaniSewaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
                  ),
                  child: Text(
                    catalogItem.type == ItemType.paket
                        ? '${catalogItem.category} · Paket'
                        : '${catalogItem.category} · Stok ${catalogItem.stock}',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${TaniSewaFormatters.rupiah(catalogItem.unitDailyRate)}/hr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TaniSewaTextStyles.monoMd.copyWith(
                          color: TaniSewaColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
                        border: Border.all(
                          color: TaniSewaColors.outlineVariant,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _QtyStepButton(
                            label: '-',
                            color: TaniSewaColors.onSurface,
                            onTap: () => state.updateCartQty(entry.itemId, -1),
                          ),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${entry.quantity}',
                              textAlign: TextAlign.center,
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                fontFeatures: TaniSewaTextStyles.tabular,
                              ),
                            ),
                          ),
                          _QtyStepButton(
                            label: '+',
                            color: TaniSewaColors.primary,
                            onTap: () => state.updateCartQty(entry.itemId, 1),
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

class _QtyStepButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QtyStepButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TaniSewaColors.surfaceContainerLow,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Center(
            child: Text(
              label,
              style: TaniSewaTextStyles.labelLg.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ajukan Sewa (`/ajukan-sewa`) -> creates real `transaksi_sewa` & `detail_transaksi` in MySQL.
