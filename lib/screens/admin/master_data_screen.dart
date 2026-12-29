part of 'admin_screens.dart';

// ============================================================================
// Halaman Master Data & Form CRUD: tambah, ubah, dan hapus alat/paket sewa.
// ============================================================================

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({super.key});

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen> {
  Future<void> _confirmDelete(CatalogItem item) async {
    final state = TaniSewaScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TaniSewaColors.surfaceContainerLowest,
        title: const Text('Hapus Data Master?'),
        content: Text(
          'Hapus "${item.name}" dari database MySQL TaniSewa?',
          style: TaniSewaTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: TaniSewaColors.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await state.deleteMasterCatalogItem(item);
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final adminName = state.currentUser?.name ?? 'Admin';
    final activeTab = state.selectedMasterTab;
    final alatItems = state.alatList;
    final paketItems = state.paketList;
    final visibleList =
        activeTab == ItemType.alat ? alatItems : paketItems;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Master Data',
        subtitle: '$adminName · Admin',
        actions: _buildAdminTopActions(context, state),
      ),
      body: RefreshIndicator(
        color: TaniSewaColors.primary,
        onRefresh: state.refreshKatalog,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.pageMargin,
            vertical: TaniSewaSpacing.gutterMd,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Container(
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXs),
                      decoration: BoxDecoration(
                        color: TaniSewaColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MasterTabButton(
                            label: 'Alat (${alatItems.length})',
                            active: activeTab == ItemType.alat,
                            onTap: () => setState(
                              () => state.selectedMasterTab = ItemType.alat,
                            ),
                          ),
                          const SizedBox(width: 4),
                          _MasterTabButton(
                            label: 'Paket (${paketItems.length})',
                            active: activeTab == ItemType.paket,
                            onTap: () => setState(
                              () => state.selectedMasterTab = ItemType.paket,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TaniSewaPrimaryButton(
                  icon: Icons.add_rounded,
                  label: 'Tambah',
                  expand: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: TaniSewaSpacing.gutterMd,
                    vertical: 9,
                  ),
                  onTap: () {
                    state.editingCatalogItem = null;
                    state.initialFormItemType = activeTab;
                    Navigator.pushNamed(
                      context,
                      TaniSewaRoutes.adminMasterForm,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            for (int i = 0; i < visibleList.length; i++) ...[
              if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm),
              _MasterItemCard(
                item: visibleList[i],
                onEdit: () {
                  state.editingCatalogItem = visibleList[i];
                  state.initialFormItemType = visibleList[i].type;
                  Navigator.pushNamed(context, TaniSewaRoutes.adminMasterForm);
                },
                onDelete: () => _confirmDelete(visibleList[i]),
              ),
            ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav(
        currentIndex: 1,
        badgeCount: state.adminActionQueue.length,
        onSelect: (idx) => _handleAdminBottomNav(context, 1, idx),
      ),
    );
  }
}

class _MasterTabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MasterTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? TaniSewaColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.gutterMd,
            vertical: 6,
          ),
          child: Text(
            label,
            style: TaniSewaTextStyles.labelSm.copyWith(
              color: active
                  ? TaniSewaColors.onPrimary
                  : TaniSewaColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _MasterItemCard extends StatelessWidget {
  final CatalogItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MasterItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isPaket = item.type == ItemType.paket;

    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(TaniSewaRadius.md),
        border: Border.all(color: TaniSewaColors.outlineVariant),
      ),
      child: Row(
        children: [
          TaniSewaSmartImage(
            source: item.imageSource,
            fallbackCategory: item.category,
            width: 64,
            height: 64,
            borderRadius: TaniSewaRadius.def,
          ),
          const SizedBox(width: TaniSewaSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    const SizedBox(width: 6),
                    TaniSewaBadge(
                      label: isPaket
                          ? '${item.durasiHari} Hari'
                          : 'Stok: ${item.stock}',
                      tone: isPaket
                          ? BadgeTone.success
                          : (item.stock > 2
                              ? BadgeTone.success
                              : (item.stock > 0
                                  ? BadgeTone.warning
                                  : BadgeTone.error)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.category,
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isPaket && item.durasiHari > 1
                      ? '${TaniSewaFormatters.rupiah(item.pricePerDay)}/${item.durasiHari} hari'
                      : '${TaniSewaFormatters.rupiah(item.pricePerDay)}/hari',
                  style: TaniSewaTextStyles.monoMd.copyWith(
                    color: TaniSewaColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: TaniSewaColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ubah',
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                color: TaniSewaColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterMd),
                    InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: TaniSewaColors.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Hapus',
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                color: TaniSewaColors.error,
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
class FormMasterDataScreen extends StatefulWidget {
  const FormMasterDataScreen({super.key});

  @override
  State<FormMasterDataScreen> createState() => _FormMasterDataScreenState();
}

class _FormMasterDataScreenState extends State<FormMasterDataScreen> {
  bool _initialized = false;
  int? _existingDbId;
  ItemType _jenis = ItemType.alat;
  int? _selectedIdKategori;
  String _imageSource = '';

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _stockOrDurasiCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = TaniSewaScope.of(context);
      final kats = state.kategoriList;
      final defaultKatId = kats.isNotEmpty ? kats.first.idKategori : 1;
      final editing = state.editingCatalogItem;

      if (editing != null) {
        _existingDbId = editing.dbId;
        _jenis = editing.type;
        _selectedIdKategori = editing.idKategori ?? defaultKatId;
        _imageSource = editing.imageSource;
        _nameCtrl.text = editing.name;
        _stockOrDurasiCtrl.text = editing.type == ItemType.paket
            ? '${editing.durasiHari}'
            : '${editing.stock}';
        _priceCtrl.text = '${editing.pricePerDay}';
        _descCtrl.text = editing.description;
      } else {
        _jenis = state.initialFormItemType;
        _selectedIdKategori = defaultKatId;
        _imageSource = '';
        _nameCtrl.text = '';
        _stockOrDurasiCtrl.text = _jenis == ItemType.paket ? '1' : '4';
        _priceCtrl.text = '150000';
        _descCtrl.text = '';
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _stockOrDurasiCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _selectedCategoryName(List<KategoriAlat> kats) {
    for (final k in kats) {
      if (k.idKategori == _selectedIdKategori) return k.namaKategori;
    }
    return 'Olah Tanah';
  }

  Future<void> _simpan() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon isi Nama Alat / Paket.')),
      );
      return;
    }
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan tarif sewa yang valid (> Rp 0).')),
      );
      return;
    }

    final stockOrDurasi = int.tryParse(_stockOrDurasiCtrl.text.trim()) ?? 1;
    final state = TaniSewaScope.of(context);

    // If Admin creates a new product without uploading a custom file, assign a real
    // category product photo automatically so it always has a real photograph in MySQL!
    String? gambarPayload = _imageSource.isNotEmpty ? _imageSource : null;
    if (gambarPayload == null && _existingDbId == null) {
      final catName = _selectedCategoryName(state.kategoriList);
      final assetPath = TaniSewaSmartImage.categoryFallbackAsset(catName);
      gambarPayload = 'uploads/master/${assetPath.split('/').last}';
    }

    try {
      await state.saveMasterCatalogItem(
        existingDbId: _existingDbId,
        type: _jenis,
        idKategori: _selectedIdKategori ?? 1,
        name: _nameCtrl.text,
        stockOrDurasi: stockOrDurasi,
        price: price,
        description: _descCtrl.text,
        gambarDataOrPath: gambarPayload,
      );
      if (!mounted) return;
      Navigator.pop(context);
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
    final adminName = state.currentUser?.name ?? 'Admin';
    final kats = state.kategoriList;
    final catName = _selectedCategoryName(kats);

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: _existingDbId != null
            ? 'Ubah Data Master'
            : 'Tambah Alat / Paket',
        subtitle: '$adminName · Admin',
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterSm,
        ),
        children: [
          if (_existingDbId == null) ...[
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
                    'Jenis Data',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Row(
                    children: [
                      Expanded(
                        child: _JenisRadioTile(
                          label: 'Master Alat',
                          selected: _jenis == ItemType.alat,
                          onTap: () => setState(() => _jenis = ItemType.alat),
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                      Expanded(
                        child: _JenisRadioTile(
                          label: 'Master Paket',
                          selected: _jenis == ItemType.paket,
                          onTap: () => setState(() => _jenis = ItemType.paket),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
          ],

          // Foto Alat / Paket (`gambar`)
          Container(
            padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
            decoration: BoxDecoration(
              color: TaniSewaColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              border: Border.all(color: TaniSewaColors.outlineVariant),
            ),
            child: Row(
              children: [
                TaniSewaSmartImage(
                  source: _imageSource,
                  fallbackCategory: catName,
                  width: 80,
                  height: 80,
                  borderRadius: TaniSewaRadius.def,
                  showBorder: true,
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _jenis == ItemType.paket ? 'Foto Paket' : 'Foto Alat',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                      const SizedBox(height: 6),
                      TaniSewaSecondaryButton(
                        icon: Icons.upload_rounded,
                        label: 'Unggah Foto dari Perangkat',
                        textStyle: TaniSewaTextStyles.labelSm,
                        padding: const EdgeInsets.symmetric(
                          horizontal: TaniSewaSpacing.gutterMd,
                          vertical: 8,
                        ),
                        onTap: () async {
                          final picked = await pickDevicePhotoAsDataUri(
                            context,
                          );
                          if (picked != null) {
                            setState(() => _imageSource = picked);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterSm),

          // Detail Input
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
                  _jenis == ItemType.paket ? 'Nama Paket Sewa' : 'Nama Alat',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs),
                TextField(
                  controller: _nameCtrl,
                  style: TaniSewaTextStyles.bodyMd,
                  decoration: InputDecoration(
                    hintText: _jenis == ItemType.paket
                        ? 'Contoh: Paket Panen Padi'
                        : 'Contoh: Traktor Quick G1000',
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kategori',
                            style: TaniSewaTextStyles.labelSm.copyWith(
                              color: TaniSewaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs),
                          if (kats.isNotEmpty)
                            DropdownButtonFormField<int>(
                              initialValue: kats.any(
                                (k) => k.idKategori == _selectedIdKategori,
                              )
                                  ? _selectedIdKategori
                                  : kats.first.idKategori,
                              style: TaniSewaTextStyles.labelSm,
                              items: kats
                                  .map(
                                    (k) => DropdownMenuItem<int>(
                                      value: k.idKategori,
                                      child: Text(k.namaKategori),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedIdKategori = v);
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: TaniSewaSpacing.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _jenis == ItemType.paket
                                ? 'Durasi Paket (Hari)'
                                : 'Stok Tersedia',
                            style: TaniSewaTextStyles.labelSm.copyWith(
                              color: TaniSewaColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: TaniSewaSpacing.gutterXs),
                          TextField(
                            controller: _stockOrDurasiCtrl,
                            keyboardType: TextInputType.number,
                            style: TaniSewaTextStyles.bodyMd.copyWith(
                              fontFeatures: TaniSewaTextStyles.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  _jenis == ItemType.paket
                      ? 'Harga Paket (Rp)'
                      : 'Harga Sewa per Hari (Rp)',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs),
                TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  style: TaniSewaTextStyles.monoMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Spesifikasi / Isi Paket (pisahkan dengan titik koma ";")',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterXs),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  style: TaniSewaTextStyles.bodyMd,
                  decoration: const InputDecoration(
                    hintText:
                        'Contoh: Mesin diesel 8.5 HP; Termasuk bajak singkal; Siap operasional',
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
        child: TaniSewaPrimaryButton(
          icon: Icons.save_outlined,
          label: 'Simpan Data ke MySQL',
          loading: state.isBusy,
          onTap: _simpan,
        ),
      ),
    );
  }
}

class _JenisRadioTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _JenisRadioTile({
    required this.label,
    required this.selected,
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
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.gutterMd,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 18,
                color: selected
                    ? TaniSewaColors.primary
                    : TaniSewaColors.outline,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label, style: TaniSewaTextStyles.labelSm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Verifikasi & Daftar Seluruh Transaksi Admin (`/admin/verifikasi`)
