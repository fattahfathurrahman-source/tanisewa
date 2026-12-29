part of 'admin_screens.dart';

// ============================================================================
// Halaman Kamera Kondisi Alat: foto serah terima/pengembalian & hitung denda.
// ============================================================================

class KameraUbahStatusScreen extends StatefulWidget {
  const KameraUbahStatusScreen({super.key});

  @override
  State<KameraUbahStatusScreen> createState() => _KameraUbahStatusScreenState();
}

class _KameraUbahStatusScreenState extends State<KameraUbahStatusScreen> {
  String? _capturedDataUri;
  String _kondisi = 'Baik';
  final TextEditingController _catatanCtrl = TextEditingController();

  static const List<String> _kondisiOptions = [
    'Baik',
    'Normal',
    'Perlu Bersih',
  ];

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool preferCamera}) async {
    final picked = await pickDevicePhotoAsDataUri(
      context,
      preferCamera: preferCamera,
    );
    if (picked != null) {
      setState(() => _capturedDataUri = picked);
    }
  }

  /// Mengirim foto kondisi alat dari kamera dan memajukan status transaksi.
  Future<void> _submitKondisi(RentalTransaction tx) async {
    if (_capturedDataUri == null || _capturedDataUri!.isEmpty) { // Wajib ambil foto kondisi sebelum simpan
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan ambil foto kamera atau pilih foto kondisi alat dari perangkat terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final state = TaniSewaScope.of(context);
    final nextStage = tx.status.nextRentalStage; // Tentukan tahap status berikutnya (disewa / dikembalikan)
    if (nextStage == null) return;

    try {
      await state.advanceTransactionWithPhoto( // Simpan foto ke riwayat_kondisi & majukan status (atau tagih denda jika telat)
        idTransaksi: tx.idTransaksi,
        fotoBase64: _capturedDataUri!,
        conditionLabel: _kondisi,
        catatan: _catatanCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Riwayat kondisi #${tx.code} tersimpan & otomatis tampil real-time di akun Penyewa!',
          ),
        ),
      );
      Navigator.pop(context); // Kembali ke halaman sebelumnya setelah tersimpan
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
    final tx = state.findTransaction(state.selectedTransactionId) ??
        (state.conditionPhotoQueue.isNotEmpty
            ? state.conditionPhotoQueue.first
            : null);

    if (tx == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali ke Admin'),
          ),
        ),
      );
    }

    final nextStage = tx.status.nextRentalStage;
    final submitLabel = tx.status == TxStatus.dipesan
        ? 'Simpan Foto & Ubah ke Disewa'
        : nextStage == TxStatus.dikembalikan
            ? (tx.isOverdue
                ? 'Simpan Foto & Tagih Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})'
                : 'Simpan Foto & Ubah ke Dikembalikan')
            : 'Status Sudah Selesai';

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Foto Kondisi Alat',
        subtitle: 'Sewa #${tx.code} · $adminName',
        onBack: () => Navigator.pop(context),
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
              children: [
                if (_capturedDataUri != null)
                  TaniSewaSmartImage(
                    source: _capturedDataUri!,
                    width: double.infinity,
                    height: 224,
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 200,
                    color: TaniSewaColors.surfaceContainerLow,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 42,
                          color: TaniSewaColors.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ambil foto kondisi ${tx.summaryTitle}',
                          style: TaniSewaTextStyles.labelLg.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TaniSewaPrimaryButton(
                              icon: Icons.photo_camera_outlined,
                              label: 'Kamera',
                              padding: const EdgeInsets.symmetric(
                                horizontal: TaniSewaSpacing.gutterMd,
                                vertical: 10,
                              ),
                              onTap: () => _pickPhoto(preferCamera: true),
                            ),
                          ),
                          const SizedBox(width: TaniSewaSpacing.gutterSm),
                          Expanded(
                            child: TaniSewaSecondaryButton(
                              icon: Icons.photo_library_outlined,
                              label: 'Galeri / File',
                              padding: const EdgeInsets.symmetric(
                                horizontal: TaniSewaSpacing.gutterMd,
                                vertical: 10,
                              ),
                              onTap: () => _pickPhoto(preferCamera: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm),
                      Text(
                        'Status Kondisi:',
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs),
                      Wrap(
                        spacing: 6,
                        children: _kondisiOptions.map((opt) {
                          final selected = _kondisi == opt;
                          return ChoiceChip(
                            label: Text(opt),
                            selected: selected,
                            labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                              color: selected
                                  ? TaniSewaColors.onPrimary
                                  : TaniSewaColors.onSurfaceVariant,
                            ),
                            selectedColor: TaniSewaColors.primary,
                            backgroundColor:
                                TaniSewaColors.surfaceContainerLow,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => setState(() => _kondisi = opt),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterSm),
                      Text(
                        'Catatan Pemeriksaan (tersimpan di tabel riwayat_kondisi):',
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: TaniSewaSpacing.gutterXs),
                      TextField(
                        controller: _catatanCtrl,
                        maxLines: 2,
                        style: TaniSewaTextStyles.bodyMd,
                        decoration: const InputDecoration(
                          hintText:
                              'Contoh: Mesin menyala normal, oli penuh, pisau lengkap',
                        ),
                      ),
                    ],
                  ),
                ),
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[
                  const SizedBox(height: TaniSewaSpacing.gutterMd),
                  const Divider(height: 1),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Text(
                    'Bukti Pembayaran Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})',
                    style: TaniSewaTextStyles.titleMd.copyWith(
                      color: TaniSewaColors.error,
                    ),
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  GestureDetector(
                    onTap: () => showFullImagePreviewDialog(
                      context,
                      title: 'Bukti Denda #${tx.code}',
                      imageSource: tx.buktiDenda!,
                      caption:
                          '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})',
                    ),
                    child: TaniSewaSmartImage(
                      source: tx.buktiDenda!,
                      width: double.infinity,
                      height: 180,
                      borderRadius: TaniSewaRadius.def,
                      showBorder: true,
                    ),
                  ),
                ],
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
                  'Ubah Status Bertahap',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Container(
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: TaniSewaColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TaniSewaBadge.forTxStatus(tx.status),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: TaniSewaColors.primary,
                      ),
                      TaniSewaBadge.forTxStatus(
                        nextStage ?? TxStatus.dikembalikan,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Foto dan status terbaru akan langsung tampil secara real-time di halaman Riwayat milik Penyewa tanpa perlu refresh.',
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
          label: submitLabel,
          loading: state.isBusy,
          onTap: nextStage == null ? null : () => _submitKondisi(tx),
        ),
      ),
    );
  }
}
