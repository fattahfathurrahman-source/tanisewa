import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Keranjang Sewa (`/keranjang`)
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
class AjukanSewaScreen extends StatefulWidget {
  const AjukanSewaScreen({super.key});

  @override
  State<AjukanSewaScreen> createState() => _AjukanSewaScreenState();
}

class _AjukanSewaScreenState extends State<AjukanSewaScreen> {
  late DateTime _tglSewa;
  late DateTime _tglKembali;
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _tglSewa = DateTime(now.year, now.month, now.day);
    _tglKembali = _tglSewa.add(const Duration(days: 2));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = TaniSewaScope.of(context).currentUser;
      if (user != null) {
        _phoneCtrl.text = user.phone;
        _addressCtrl.text = user.address;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  int get _durationDays {
    final diff = _tglKembali.difference(_tglSewa).inDays;
    return diff > 0 ? diff : 1;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _tglSewa : _tglKembali;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _tglSewa = picked;
        if (!_tglKembali.isAfter(_tglSewa)) {
          _tglKembali = _tglSewa.add(const Duration(days: 1));
        }
      } else {
        _tglKembali = picked.isAfter(_tglSewa)
            ? picked
            : _tglSewa.add(const Duration(days: 1));
      }
    });
  }

  /// Memvalidasi form pengajuan sewa lalu menyimpan transaksi baru ke database.
  Future<void> _submitOrder() async {
    final state = TaniSewaScope.of(context);
    if (state.pendingCheckoutItems.isEmpty) { // Tolak jika belum ada item yang dipilih
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada item yang dipilih untuk disewa.')),
      );
      return;
    }
    if (_phoneCtrl.text.trim().isEmpty || _addressCtrl.text.trim().isEmpty) { // Wajib isi nomor HP & alamat lahan
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon lengkapi Nomor HP dan Alamat Lahan / Pengiriman.'),
        ),
      );
      return;
    }

    try {
      await state.submitRentalOrder( // Kirim pengajuan sewa ke server & potong stok alat
        startDate: _tglSewa,
        endDate: _tglKembali,
        phone: _phoneCtrl.text,
        address: _addressCtrl.text,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.pembayaran); // Lanjut ke halaman Pembayaran
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final tenantName = state.currentUser?.name ?? 'Penyewa';
    final items = state.pendingCheckoutItems;
    final dailyRate = items.fold<int>(0, (acc, e) => acc + e.dailySubtotal);
    final totalCost = dailyRate * _durationDays;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Ajukan Sewa',
        onBack: () => Navigator.pop(context),
        actions: const [
          TaniSewaChatIconButton(tooltip: 'Tanya Admin'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterSm,
        ),
        children: [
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
                Text('Item Disewa', style: TaniSewaTextStyles.titleMd),
                const SizedBox(height: 6),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${item.name}',
                            style: TaniSewaTextStyles.bodyMd,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${TaniSewaFormatters.rupiah(item.dailySubtotal)}/hr',
                          style: TaniSewaTextStyles.monoMd.copyWith(
                            color: TaniSewaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm),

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
                  'Tanggal & Lama Pinjam',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: _DateFieldBox(
                        label: 'Tanggal Sewa',
                        date: _tglSewa,
                        onTap: () => _pickDate(isStart: true),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm),
                    Expanded(
                      child: _DateFieldBox(
                        label: 'Rencana Kembali',
                        date: _tglKembali,
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm),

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
                Text('Data Penyewa', style: TaniSewaTextStyles.titleMd),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Nomor HP Penyewa',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TaniSewaTextStyles.bodyMd.copyWith(
                    fontFeatures: TaniSewaTextStyles.tabular,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 0812-3456-7890',
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Alamat Pengiriman / Lahan',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  style: TaniSewaTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan alamat lengkap atau lokasi lahan',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm),

          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Penyewa',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Text(tenantName, style: TaniSewaTextStyles.labelLg),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lama Pinjam',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '$_durationDays Hari',
                      style: TaniSewaTextStyles.labelLg.copyWith(
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Biaya',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TaniSewaFormatters.rupiah(totalCost),
                      style: TaniSewaTextStyles.titleLg.copyWith(
                        color: TaniSewaColors.primary,
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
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
        child: TaniSewaPrimaryButton(
          label: 'Lanjut ke Pembayaran',
          loading: state.isBusy,
          onTap: _submitOrder,
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateFieldBox({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TaniSewaTextStyles.labelSm.copyWith(
            color: TaniSewaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: TaniSewaSpacing.gutterXs),
        Material(
          color: TaniSewaColors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TaniSewaRadius.def),
            side: BorderSide(color: TaniSewaColors.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(TaniSewaRadius.def),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.gutterSm,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      TaniSewaFormatters.tanggalPendek(date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: TaniSewaColors.primary,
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
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key});

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  String _metode = 'va'; // 'va' | 'qris'
  String? _buktiDataUri;

  Future<void> _pilihBukti({required bool camera}) async {
    final picked = await pickDevicePhotoAsDataUri(context, preferCamera: camera);
    if (picked != null) {
      setState(() => _buktiDataUri = picked);
    }
  }

  Future<void> _kirimBukti(RentalTransaction tx) async {
    if (_buktiDataUri == null || _buktiDataUri!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih / foto bukti pembayaran terlebih dahulu sebelum mengirim.',
          ),
        ),
      );
      return;
    }

    final state = TaniSewaScope.of(context);
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda; // Cek apakah pembayaran ini untuk melunasi denda keterlambatan
    try {
      if (isPenaltyPayment) {
        await state.uploadBuktiDenda( // Jika status menunggu_denda, unggah bukti bayar denda
          idTransaksi: tx.idTransaksi,
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account',
          buktiBase64: _buktiDataUri!,
        );
      } else {
        await state.uploadBuktiPembayaran( // Jika sewa awal, unggah bukti pembayaran sewa
          idTransaksi: tx.idTransaksi,
          metodeBayar: _metode == 'qris' ? 'QRIS' : 'BRI Virtual Account',
          buktiBase64: _buktiDataUri!,
        );
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed( // Buka halaman konfirmasi pembayaran berhasil diunggah
        context,
        TaniSewaRoutes.pembayaranSukses,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final tx = state.findTransaction(state.selectedTransactionId);
    if (tx == null) {
      return const Scaffold(
        body: Center(child: Text('Transaksi tidak ditemukan')),
      );
    }

    const vaNumber = '8801 0812 3456 7890';
    final isPenaltyPayment = tx.status == TxStatus.menungguDenda;
    final payableAmount = isPenaltyPayment ? tx.effectiveLateFee : tx.totalAmount;
    final previewSource =
        _buktiDataUri ?? (isPenaltyPayment ? tx.buktiDenda : tx.buktiBayar);

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: isPenaltyPayment ? 'Pembayaran Denda' : 'Pembayaran Sewa',
        subtitle: 'Sewa #${tx.code} · ${tx.tenantName}',
        onBack: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.riwayat);
          }
        },
        actions: [TaniSewaBadge.forTxStatus(tx.status)],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
        ),
        children: [
          // Ringkasan Tagihan
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Item Sewa',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${tx.summaryTitle} (${tx.durationDays} Hari)',
                        textAlign: TextAlign.right,
                        style: TaniSewaTextStyles.labelLg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Jadwal',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      TaniSewaFormatters.rentangTanggal(
                        tx.startDate,
                        tx.endDate,
                      ),
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                if (isPenaltyPayment) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Biaya Sewa Dasar (Lunas)',
                          style: TaniSewaTextStyles.bodyMd.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TaniSewaFormatters.rupiah(tx.totalAmount),
                        style: TaniSewaTextStyles.labelLg.copyWith(
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Biaya Denda Keterlambatan',
                          style: TaniSewaTextStyles.bodyMd.copyWith(
                            color: TaniSewaColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee),
                        style: TaniSewaTextStyles.labelLg.copyWith(
                          color: TaniSewaColors.error,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  const Divider(height: 1),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isPenaltyPayment ? 'Total Tagihan Denda' : 'Total Tagihan',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TaniSewaFormatters.rupiah(payableAmount),
                      style: TaniSewaTextStyles.headlineMd.copyWith(
                        color: isPenaltyPayment
                            ? TaniSewaColors.error
                            : TaniSewaColors.primary,
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Pilih Metode Pembayaran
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
                  'Metode Pembayaran',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _PaymentOptionCard(
                  selected: _metode == 'va',
                  title: 'Virtual Account (BRI / BCA / Mandiri)',
                  subtitle: 'Transfer ke rekening VA lalu unggah bukti bayar',
                  onTap: () => setState(() => _metode = 'va'),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _PaymentOptionCard(
                  selected: _metode == 'qris',
                  title: 'QRIS',
                  subtitle:
                      'Scan QR via GoPay, OVO, Dana, ShopeePay, atau M-Banking',
                  onTap: () => setState(() => _metode = 'qris'),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Detail VA / QRIS
          if (_metode == 'va')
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Nomor Virtual Account',
                          style: TaniSewaTextStyles.titleMd,
                        ),
                      ),
                      SizedBox(width: 8),
                      TaniSewaBadge(label: 'BRI VA', tone: BadgeTone.active),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Container(
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                    decoration: BoxDecoration(
                      color: TaniSewaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                      border: Border.all(color: TaniSewaColors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            vaNumber,
                            style: TaniSewaTextStyles.monoMd.copyWith(
                              fontSize: 15,
                              color: TaniSewaColors.primary,
                            ),
                          ),
                        ),
                        Material(
                          color: TaniSewaColors.surfaceContainerLowest,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(TaniSewaRadius.sm),
                            side: BorderSide(
                              color: TaniSewaColors.outlineVariant,
                            ),
                          ),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(TaniSewaRadius.sm),
                            onTap: () async {
                              await Clipboard.setData(
                                const ClipboardData(text: '8801081234567890'),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Nomor Virtual Account berhasil disalin.',
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TaniSewaSpacing.gutterSm,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.content_copy_rounded,
                                    size: 15,
                                    color: TaniSewaColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Salin',
                                    style: TaniSewaTextStyles.labelSm.copyWith(
                                      color: TaniSewaColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
              decoration: BoxDecoration(
                color: TaniSewaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                border: Border.all(color: TaniSewaColors.outlineVariant),
              ),
              child: Column(
                children: [
                  Text(
                    'Scan Kode QRIS TaniSewa',
                    style: TaniSewaTextStyles.titleMd,
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Container(
                    width: 164,
                    height: 164,
                    decoration: BoxDecoration(
                      color: TaniSewaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                      border: Border.all(color: TaniSewaColors.outlineVariant),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 82,
                          color: TaniSewaColors.onSurface,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'NMID: ID102600${tx.idTransaksi.toString().padLeft(4, "0")}',
                          style: TaniSewaTextStyles.monoMd.copyWith(
                            fontSize: 11,
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Upload Bukti Pembayaran Card (Real ERD `bukti_bayar`)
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
                  'Upload Bukti Pembayaran',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: 4),
                Text(
                  'Unggah foto struk transfer atau tangkapan layar m-banking/e-wallet untuk diverifikasi Admin.',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                if (previewSource != null && previewSource.isNotEmpty) ...[
                  TaniSewaSmartImage(
                    source: previewSource,
                    width: double.infinity,
                    height: 170,
                    borderRadius: TaniSewaRadius.def,
                    showBorder: true,
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TaniSewaSecondaryButton(
                        icon: Icons.upload_file_rounded,
                        label: previewSource != null
                            ? 'Ganti File Bukti'
                            : 'Pilih File Bukti',
                        textStyle: TaniSewaTextStyles.labelSm,
                        onTap: () => _pilihBukti(camera: false),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm),
                    Expanded(
                      child: TaniSewaSecondaryButton(
                        icon: Icons.photo_camera_outlined,
                        label: 'Foto Struk',
                        textStyle: TaniSewaTextStyles.labelSm,
                        onTap: () => _pilihBukti(camera: true),
                      ),
                    ),
                  ],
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
        child: TaniSewaPrimaryButton(
          icon: Icons.cloud_upload_outlined,
          label: 'Kirim Bukti Pembayaran',
          loading: state.isBusy,
          onTap: () => _kirimBukti(tx),
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? TaniSewaColors.surfaceContainerLow
          : TaniSewaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        side: BorderSide(
          color:
              selected ? TaniSewaColors.primary : TaniSewaColors.outlineVariant,
          width: selected ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected
                    ? TaniSewaColors.primary
                    : TaniSewaColors.outline,
              ),
              const SizedBox(width: TaniSewaSpacing.gutterSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TaniSewaTextStyles.labelLg),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Konfirmasi Bukti Pembayaran Terkirim / Berhasil (`/pembayaran-sukses`)
class PembayaranBerhasilScreen extends StatelessWidget {
  const PembayaranBerhasilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final tx = state.findTransaction(state.selectedTransactionId);
    if (tx == null) {
      return const Scaffold(
        body: Center(child: Text('Transaksi tidak ditemukan')),
      );
    }

    final isVerified = tx.status.isPaidAndVerified;

    return TaniSewaMobileShell(
      centerVertically: true,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isVerified
                  ? TaniSewaColors.successContainer
                  : TaniSewaColors.warningContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              isVerified
                  ? Icons.check_circle_rounded
                  : Icons.hourglass_top_rounded,
              size: 42,
              color: isVerified
                  ? TaniSewaColors.onSuccessContainer
                  : TaniSewaColors.onWarningContainer,
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm),
          Text(
            isVerified ? 'Pembayaran Terverifikasi' : 'Bukti Pembayaran Terkirim',
            textAlign: TextAlign.center,
            style: TaniSewaTextStyles.headlineLg,
          ),
          const SizedBox(height: TaniSewaSpacing.gutterXs),
          Text(
            isVerified
                ? 'Pembayaran Anda telah diverifikasi Admin dan alat sedang disiapkan.'
                : 'Bukti pembayaran telah tersimpan di server dan sedang menunggu verifikasi Admin.',
            textAlign: TextAlign.center,
            style: TaniSewaTextStyles.bodyMd.copyWith(
              color: TaniSewaColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterLg),
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Struk Transaksi',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    TaniSewaBadge.forTxStatus(tx.status),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _ReceiptRow(
                  label: 'No. Transaksi',
                  value: '#${tx.code}',
                  mono: true,
                ),
                const SizedBox(height: 6),
                _ReceiptRow(
                  label: 'Item Sewa',
                  value: '${tx.summaryTitle} (${tx.durationDays} Hari)',
                ),
                const SizedBox(height: 6),
                _ReceiptRow(label: 'Metode', value: tx.paymentMethod),
                const SizedBox(height: 6),
                _ReceiptRow(
                  label: 'Waktu Unggah',
                  value: tx.waktuBayar ?? TaniSewaFormatters.waktuSekarangWib(),
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  TaniSewaSecondaryButton(
                    icon: Icons.receipt_outlined,
                    label: 'Lihat Bukti Pembayaran',
                    textStyle: TaniSewaTextStyles.labelSm,
                    onTap: () => showFullImagePreviewDialog(
                      context,
                      title: 'Bukti Pembayaran #${tx.code}',
                      imageSource: tx.buktiBayar!,
                      caption: 'Metode: ${tx.paymentMethod}',
                    ),
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tx.status == TxStatus.verifikasiDenda
                            ? 'Nominal Denda Dibayar'
                            : 'Total Nominal',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TaniSewaFormatters.rupiah(
                        tx.status == TxStatus.verifikasiDenda
                            ? tx.effectiveLateFee
                            : tx.totalAmount,
                      ),
                      style: TaniSewaTextStyles.titleLg.copyWith(
                        color: tx.status == TxStatus.verifikasiDenda
                            ? TaniSewaColors.error
                            : TaniSewaColors.primary,
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TaniSewaPrimaryButton(
              label: 'Lihat Riwayat Sewa',
              onTap: () => Navigator.pushNamedAndRemoveUntil(
                context,
                TaniSewaRoutes.riwayat,
                (_) => false,
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            TaniSewaSecondaryButton(
              label: 'Kembali ke Katalog',
              onTap: () => Navigator.pushNamedAndRemoveUntil(
                context,
                TaniSewaRoutes.katalog,
                (_) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TaniSewaTextStyles.bodyMd.copyWith(
            color: TaniSewaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: mono
                ? TaniSewaTextStyles.monoMd
                : TaniSewaTextStyles.labelLg.copyWith(
                    fontFeatures: TaniSewaTextStyles.tabular,
                  ),
          ),
        ),
      ],
    );
  }
}
