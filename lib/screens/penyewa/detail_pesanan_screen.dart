part of 'riwayat_chat_screens.dart';

// ============================================================================
// Halaman Detail Pesanan Penyewa: rincian biaya, denda keterlambatan & foto kondisi.
// ============================================================================

class DetailPesananScreen extends StatefulWidget {
  const DetailPesananScreen({super.key});

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  Timer? _liveTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = TaniSewaScope.of(context);
      if (state.enableRealtimePolling) {
        _liveTimer = Timer.periodic(const Duration(seconds: 2), (_) {
          if (mounted) {
            unawaited(TaniSewaScope.of(context).refreshTransaksi());
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final tx = state.findTransaction(state.selectedTransactionId);
    if (tx == null) {
      return const Scaffold(
        body: Center(child: Text('Pesanan tidak ditemukan')),
      );
    }

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Detail Pesanan',
        subtitle: '#${tx.code}',
        monoSubtitle: true,
        onBack: () => Navigator.pop(context),
        actions: [TaniSewaBadge.forTxStatus(tx.status)],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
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
                Text(
                  'Status Penyewaan (Real-Time)',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                TaniSewaStatusStepper(status: tx.status),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Rented Item Summary (`detail_transaksi`)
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
                  'Alat yang Disewa',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                for (int i = 0; i < tx.items.length; i++) ...[
                  if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Row(
                    children: [
                      TaniSewaSmartImage(
                        source: tx.items[i].imageSource,
                        width: 64,
                        height: 64,
                        borderRadius: TaniSewaRadius.sm,
                        showBorder: true,
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.items[i].name,
                              style: TaniSewaTextStyles.titleMd,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${tx.items[i].quantity} unit · ${tx.durationDays} hari (${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)})',
                              style: TaniSewaTextStyles.bodyMd.copyWith(
                                color: TaniSewaColors.onSurfaceVariant,
                                fontFeatures: TaniSewaTextStyles.tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Harga Sewa (${tx.durationDays} hari)',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TaniSewaFormatters.rupiah(tx.totalAmount),
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Metode Bayar',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '${tx.paymentMethod} · ${tx.status.badgeLabel}',
                        textAlign: TextAlign.right,
                        style: TaniSewaTextStyles.bodyMd,
                      ),
                    ),
                  ],
                ),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty) ...[
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  TaniSewaSecondaryButton(
                    icon: Icons.receipt_long_outlined,
                    label: 'Lihat Foto Bukti Pembayaran',
                    textStyle: TaniSewaTextStyles.labelSm,
                    onTap: () => showFullImagePreviewDialog(
                      context,
                      title: 'Bukti Pembayaran #${tx.code}',
                      imageSource: tx.buktiBayar!,
                      caption: 'Metode: ${tx.paymentMethod}',
                    ),
                  ),
                ],
                if (tx.buktiDenda != null && tx.buktiDenda!.isNotEmpty) ...[
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  TaniSewaSecondaryButton(
                    icon: Icons.receipt_long_outlined,
                    label: 'Lihat Foto Bukti Pembayaran Denda',
                    textStyle: TaniSewaTextStyles.labelSm,
                    onTap: () => showFullImagePreviewDialog(
                      context,
                      title: 'Bukti Pembayaran Denda #${tx.code}',
                      imageSource: tx.buktiDenda!,
                      caption:
                          'Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})',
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
                        tx.status.isPaidAndVerified
                            ? 'Biaya Sewa (Lunas)'
                            : 'Total Tagihan Sewa',
                        style: TaniSewaTextStyles.bodyMd,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      TaniSewaFormatters.rupiah(tx.totalAmount),
                      style: TaniSewaTextStyles.titleMd.copyWith(
                        color: TaniSewaColors.primary,
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
                if (tx.hasLatePenalty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tx.dendaNominal > 0
                              ? 'Biaya Denda Keterlambatan'
                              : 'Estimasi Denda (${tx.overdueDays} Hari)',
                          style: TaniSewaTextStyles.bodyMd.copyWith(
                            color: TaniSewaColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TaniSewaFormatters.rupiah(tx.effectiveLateFee),
                        style: TaniSewaTextStyles.titleMd.copyWith(
                          color: TaniSewaColors.error,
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
                          'Total Keseluruhan (Sewa + Denda)',
                          style: TaniSewaTextStyles.titleMd,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TaniSewaFormatters.rupiah(
                          tx.totalAmount + tx.effectiveLateFee,
                        ),
                        style: TaniSewaTextStyles.titleLg.copyWith(
                          color: TaniSewaColors.primary,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Data Penyewa & Lokasi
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
                  'Data Penyewa & Lokasi',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nama Penyewa',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Text(tx.tenantName, style: TaniSewaTextStyles.bodyMd),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nomor HP',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      tx.tenantPhone,
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Alamat Lahan / Pengiriman',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd),
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          // Foto Kondisi Alat (`riwayat_kondisi`)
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
                        'Riwayat & Foto Kondisi Alat',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: TaniSewaColors.successContainer,
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                      ),
                      child: Text(
                        'Live',
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          fontSize: 10,
                          color: TaniSewaColors.onSuccessContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                ConditionPhotoPair(tx: tx),
                if (tx.riwayatKondisi.isNotEmpty) ...[
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  const Divider(height: 1),
                  const SizedBox(height: TaniSewaSpacing.gutterXs),
                  for (final log in tx.riwayatKondisi)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '• ${log.statusKondisi}: ${log.catatan} (${log.waktu})',
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: TaniSewaSpacing.gutterMd),

          if (tx.status == TxStatus.menungguDenda) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
              margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm),
              decoration: BoxDecoration(
                color: TaniSewaColors.errorContainer,
                borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              ),
              child: Text(
                'Anda memiliki tagihan denda keterlambatan sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}. Silakan bayar denda dan unggah bukti agar pesanan dapat diselesaikan.',
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onErrorContainer,
                ),
              ),
            ),
            TaniSewaPrimaryButton(
              icon: Icons.payments_outlined,
              label:
                  'Bayar Denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)})',
              onTap: () {
                state.selectedTransactionId = tx.idTransaksi;
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran);
              },
            ),
          ] else if (tx.status == TxStatus.verifikasiDenda) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
              decoration: BoxDecoration(
                color: TaniSewaColors.warningContainer,
                borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              ),
              child: Text(
                'Bukti pembayaran denda sebesar ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} sedang menunggu verifikasi Admin sebelum pesanan selesai.',
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onWarningContainer,
                ),
              ),
            ),
          ] else if (tx.status == TxStatus.belumBayar ||
              tx.status == TxStatus.ditolak) ...[
            TaniSewaPrimaryButton(
              icon: Icons.payments_outlined,
              label: 'Bayar & Upload Bukti Sekarang',
              onTap: () {
                state.selectedTransactionId = tx.idTransaksi;
                Navigator.pushNamed(context, TaniSewaRoutes.pembayaran);
              },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            TaniSewaSecondaryButton(
              icon: Icons.cancel_outlined,
              label: 'Batalkan Pesanan',
              textColor: TaniSewaColors.error,
              onTap: state.isBusy
                  ? null
                  : () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: TaniSewaColors.surfaceContainerLowest,
                          title: const Text('Batalkan Pesanan?'),
                          content: Text(
                            'Pesanan #${tx.code} akan dibatalkan dan stok alat akan dikembalikan.',
                            style: TaniSewaTextStyles.bodyMd,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Kembali'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: TaniSewaColors.error,
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Ya, Batalkan'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        try {
                          await state.cancelTransaksi(tx.idTransaksi);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        } on ApiException catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.message)),
                          );
                        }
                      }
                    },
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
          ],
          TaniSewaSecondaryButton(
            icon: Icons.chat_outlined,
            label: 'Tanya Admin soal Pesanan Ini',
            onTap: () => Navigator.pushNamed(
              context,
              TaniSewaRoutes.chat,
              arguments:
                  'Halo Admin, saya ingin menanyakan status Pesanan #${tx.code} (${tx.summaryTitle}).',
            ),
          ),
        ],
      ),
      bottomBar: TaniSewaPenyewaBottomNav(
        currentIndex: 2,
        cartCount: state.cartItemCount,
        onSelect: (idx) {
          if (idx == 0) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              TaniSewaRoutes.katalog,
              (_) => false,
            );
          } else if (idx == 1) {
            Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang);
          } else if (idx == 2) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}

/// Real 2-Way Chat Konsultasi (`/chat`) backed by MySQL `pesan_chat`
/// with automatic 2-second real-time sync and unreplied badge per tenant!
/// Halaman chat konsultasi langsung antara Penyewa dan Admin.
