part of 'riwayat_chat_screens.dart';

// ============================================================================
// Halaman Riwayat Sewa: pantau status pesanan & foto kondisi secara real-time.
// ============================================================================

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  Timer? _liveTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = TaniSewaScope.of(context);
      unawaited(state.refreshTransaksi());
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

  void _onBottomNav(BuildContext context, int index) {
    if (index == 2) return;
    if (index == 0) {
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.katalog);
    } else if (index == 1) {
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.keranjang);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final tenantName = state.currentUser?.name ?? 'Penyewa';
    final txs = state.transactions;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Riwayat Sewa',
        subtitle: 'Transaksi milik $tenantName · Live',
        actions: const [
          TaniSewaChatIconButton(tooltip: 'Chat Admin'),
          TaniSewaProfileIconButton(),
        ],
      ),
      body: RefreshIndicator(
        color: TaniSewaColors.primary,
        onRefresh: state.refreshTransaksi,
        child: txs.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                children: [
                  const SizedBox(height: 80),
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 48,
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterMd),
                  Text(
                    'Belum ada transaksi penyewaan',
                    textAlign: TextAlign.center,
                    style: TaniSewaTextStyles.titleLg,
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterXs),
                  Text(
                    'Pengajuan sewa dan foto kondisi alat dari Admin akan muncul secara real-time di halaman ini.',
                    textAlign: TextAlign.center,
                    style: TaniSewaTextStyles.bodyMd.copyWith(
                      color: TaniSewaColors.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: TaniSewaSpacing.pageMargin,
                  vertical: TaniSewaSpacing.gutterMd,
                ),
                itemCount: txs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: TaniSewaSpacing.gutterMd),
                itemBuilder: (_, idx) => _RiwayatTransactionCard(tx: txs[idx]),
              ),
      ),
      bottomBar: TaniSewaPenyewaBottomNav(
        currentIndex: 2,
        cartCount: state.cartItemCount,
        onSelect: (idx) => _onBottomNav(context, idx),
      ),
    );
  }
}

class _RiwayatTransactionCard extends StatelessWidget {
  final RentalTransaction tx;

  const _RiwayatTransactionCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);

    // 1. Belum Bayar / Ditolak -> CTA Bayar / Unggah Bukti
    if (tx.status == TxStatus.belumBayar || tx.status == TxStatus.ditolak) {
      return Container(
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
        decoration: BoxDecoration(
          color: TaniSewaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(TaniSewaRadius.md),
          border: Border.all(
            color: tx.status == TxStatus.ditolak
                ? TaniSewaColors.error
                : TaniSewaColors.primary,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sewa #${tx.code}',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TaniSewaBadge.forTxStatus(tx.status),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            const Divider(height: 1),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Tagihan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        TaniSewaFormatters.rupiah(tx.totalAmount),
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
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TaniSewaSecondaryButton(
                      label: 'Detail',
                      expand: false,
                      textColor: TaniSewaColors.onSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterSm,
                        vertical: 8,
                      ),
                      onTap: () {
                        state.selectedTransactionId = tx.idTransaksi;
                        Navigator.pushNamed(
                          context,
                          TaniSewaRoutes.riwayatDetail,
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    TaniSewaPrimaryButton(
                      icon: Icons.payments_outlined,
                      label: tx.status == TxStatus.ditolak
                          ? 'Unggah Ulang'
                          : 'Bayar',
                      expand: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterMd,
                        vertical: 8,
                      ),
                      onTap: () {
                        state.selectedTransactionId = tx.idTransaksi;
                        Navigator.pushNamed(
                          context,
                          TaniSewaRoutes.pembayaran,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. Menunggu Verifikasi Admin (Sewa Awal atau Denda)
    if (tx.status == TxStatus.menungguVerifikasi ||
        tx.status == TxStatus.verifikasiDenda) {
      final isDenda = tx.status == TxStatus.verifikasiDenda;
      return Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sewa #${tx.code}',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TaniSewaBadge.forTxStatus(tx.status),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Text(
              isDenda
                  ? 'Bukti pembayaran denda (${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} via ${tx.paymentMethod}) sedang diperiksa oleh Admin sebelum pesanan selesai.'
                  : 'Bukti pembayaran (${tx.paymentMethod}) sedang diperiksa oleh Admin. Halaman ini akan terbarui otomatis saat disetujui.',
              style: TaniSewaTextStyles.labelSm.copyWith(
                color: TaniSewaColors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            TaniSewaSecondaryButton(
              label: 'Lihat Detail Pesanan',
              trailingIcon: Icons.chevron_right_rounded,
              onTap: () {
                state.selectedTransactionId = tx.idTransaksi;
                Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail);
              },
            ),
          ],
        ),
      );
    }

    // 2b. Menunggu Pembayaran Denda Keterlambatan
    if (tx.status == TxStatus.menungguDenda) {
      return Container(
        padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
        decoration: BoxDecoration(
          color: TaniSewaColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(TaniSewaRadius.md),
          border: Border.all(color: TaniSewaColors.error),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd),
                      const SizedBox(height: 2),
                      Text(
                        '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}',
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                          fontFeatures: TaniSewaTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TaniSewaBadge.forTxStatus(tx.status),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
              decoration: BoxDecoration(
                color: TaniSewaColors.errorContainer,
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
              ),
              child: Text(
                'Pengembalian terlambat. Selesaikan biaya denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} agar status pesanan dapat menjadi Selesai.',
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Row(
              children: [
                TaniSewaSecondaryButton(
                  label: 'Detail',
                  expand: false,
                  textColor: TaniSewaColors.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: TaniSewaSpacing.gutterSm,
                    vertical: 8,
                  ),
                  onTap: () {
                    state.selectedTransactionId = tx.idTransaksi;
                    Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail);
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TaniSewaPrimaryButton(
                    icon: Icons.payments_outlined,
                    label:
                        'Bayar Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}',
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onTap: () {
                      state.selectedTransactionId = tx.idTransaksi;
                      Navigator.pushNamed(context, TaniSewaRoutes.pembayaran);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 3. Active or Completed (`dipesan`, `disewa`, `dikembalikan`)
    return Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sewa #${tx.code}', style: TaniSewaTextStyles.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} · ${tx.summaryTitle}',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                        fontFeatures: TaniSewaTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
              ),
              TaniSewaBadge.forTxStatus(tx.status),
            ],
          ),
          if (tx.isOverdue || tx.dendaNominal > 0) ...[
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
              decoration: BoxDecoration(
                color: TaniSewaColors.errorContainer,
                borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
              ),
              child: Text(
                tx.isOverdue
                    ? 'Terlambat ${tx.overdueDays} hari · Estimasi denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}'
                    : 'Biaya Denda Keterlambatan: ${TaniSewaFormatters.rupiah(tx.dendaNominal)} (Lunas)',
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onErrorContainer,
                ),
              ),
            ),
          ],
          const SizedBox(height: TaniSewaSpacing.gutterMd),
          TaniSewaStatusStepper(status: tx.status),
          const SizedBox(height: TaniSewaSpacing.gutterMd),
          ConditionPhotoPair(tx: tx),
          const SizedBox(height: TaniSewaSpacing.gutterMd),
          TaniSewaSecondaryButton(
            label: 'Lihat Detail Pesanan',
            trailingIcon: Icons.chevron_right_rounded,
            onTap: () {
              state.selectedTransactionId = tx.idTransaksi;
              Navigator.pushNamed(context, TaniSewaRoutes.riwayatDetail);
            },
          ),
        ],
      ),
    );
  }
}

