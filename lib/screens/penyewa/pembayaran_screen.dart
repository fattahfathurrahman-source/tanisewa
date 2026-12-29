part of 'keranjang_checkout_screens.dart';

// ============================================================================
// Halaman Pembayaran Sewa & Pembayaran Denda: pilih VA/QRIS & upload bukti.
// ============================================================================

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
