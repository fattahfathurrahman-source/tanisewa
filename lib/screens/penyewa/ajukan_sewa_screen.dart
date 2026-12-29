part of 'keranjang_checkout_screens.dart';

// ============================================================================
// Halaman Ajukan Sewa: pilih tanggal sewa, alamat lahan & kirim pesanan.
// ============================================================================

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
