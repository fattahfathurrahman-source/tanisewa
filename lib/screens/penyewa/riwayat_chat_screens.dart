import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Riwayat Sewa & Kondisi Alat (`/riwayat`) with real-time automatic updates
/// whenever Admin verifies payment or uploads condition photos!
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

class ConditionPhotoPair extends StatelessWidget {
  final RentalTransaction tx;

  const ConditionPhotoPair({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    final awal = tx.kondisiAwalEntry;
    final akhir = tx.kondisiAkhirEntry;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (awal != null && awal.fotoKondisi.isNotEmpty)
                GestureDetector(
                  onTap: () => showFullImagePreviewDialog(
                    context,
                    title: 'Kondisi Awal #${tx.code}',
                    imageSource: awal.fotoKondisi,
                    caption:
                        '${awal.statusKondisi}\n${awal.catatan}\nWaktu: ${awal.waktu}',
                  ),
                  child: TaniSewaSmartImage(
                    source: awal.fotoKondisi,
                    width: double.infinity,
                    height: 96,
                    borderRadius: TaniSewaRadius.sm,
                    showBorder: true,
                  ),
                )
              else
                const _WaitingAdminPhotoBox(),
              const SizedBox(height: 4),
              Text(
                awal != null ? awal.statusKondisi : 'Foto Serah Terima',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (akhir != null && akhir.fotoKondisi.isNotEmpty)
                GestureDetector(
                  onTap: () => showFullImagePreviewDialog(
                    context,
                    title: 'Kondisi Kembali #${tx.code}',
                    imageSource: akhir.fotoKondisi,
                    caption:
                        '${akhir.statusKondisi}\n${akhir.catatan}\nWaktu: ${akhir.waktu}',
                  ),
                  child: TaniSewaSmartImage(
                    source: akhir.fotoKondisi,
                    width: double.infinity,
                    height: 96,
                    borderRadius: TaniSewaRadius.sm,
                    showBorder: true,
                  ),
                )
              else
                const _WaitingAdminPhotoBox(),
              const SizedBox(height: 4),
              Text(
                akhir != null ? akhir.statusKondisi : 'Foto Pengembalian',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TaniSewaTextStyles.labelSm.copyWith(
                  color: TaniSewaColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WaitingAdminPhotoBox extends StatelessWidget {
  const _WaitingAdminPhotoBox();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: TaniSewaColors.outline,
        radius: TaniSewaRadius.sm,
      ),
      child: Container(
        width: double.infinity,
        height: 96,
        decoration: BoxDecoration(
          color: TaniSewaColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(TaniSewaRadius.sm),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: 22,
              color: TaniSewaColors.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              'Menunggu Admin',
              style: TaniSewaTextStyles.labelSm.copyWith(
                color: TaniSewaColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = (dist + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Detail Pesanan Penyewa (`/riwayat/detail`) with live real-time photo & status sync!
/// Halaman detail pesanan penyewa (status real-time, biaya denda, & foto kondisi).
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
class ChatAdminScreen extends StatefulWidget {
  const ChatAdminScreen({super.key});

  @override
  State<ChatAdminScreen> createState() => _ChatAdminScreenState();
}

class _ChatAdminScreenState extends State<ChatAdminScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  Timer? _pollTimer;
  bool _prefilled = false;
  bool _sending = false;
  int _lastMsgCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = TaniSewaScope.of(context);
      _refreshChat();
      if (state.enableRealtimePolling) {
        _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
          if (mounted) _refreshChat();
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String && arg.isNotEmpty) {
        _inputCtrl.text = arg;
      } else if (arg is int && arg > 0) {
        TaniSewaScope.of(context).selectedChatPartnerId = arg;
      }
      _prefilled = true;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshChat({int? partnerId}) async {
    try {
      final state = TaniSewaScope.of(context);
      await state.loadChat(partnerId: partnerId);
      if (!mounted) return;
      if (state.messages.length != _lastMsgCount) {
        _lastMsgCount = state.messages.length;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollCtrl.hasClients) {
            _scrollCtrl.animateTo(
              _scrollCtrl.position.maxScrollExtent + 120,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await TaniSewaScope.of(context).sendChatMessage(trimmed);
      _inputCtrl.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final currentUser = state.currentUser;
    final isAdminViewer = currentUser?.role == UserRole.admin;
    final partner = state.activeChatPartner;
    final threads = state.chatThreads;
    final messages = state.messages;
    final unrepliedTotal = state.unrepliedChatCount;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: isAdminViewer ? 'Chat Konsultasi Penyewa' : 'Chat Admin',
        subtitle: isAdminViewer
            ? (partner != null
                ? '${partner.name} · ${partner.email}'
                : 'Pilih penyewa untuk membalas')
            : '${partner?.name ?? "Admin TaniSewa"} · Online',
        subtitleColor: TaniSewaColors.success,
        onBack: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacementNamed(
              context,
              isAdminViewer ? TaniSewaRoutes.admin : TaniSewaRoutes.katalog,
            );
          }
        },
        actions: [
          if (unrepliedTotal > 0)
            TaniSewaBadge(
              label: '$unrepliedTotal Belum Dibalas',
              tone: BadgeTone.error,
            )
          else
            const TaniSewaBadge(
              label: 'Terbalas',
              tone: BadgeTone.success,
            ),
        ],
      ),
      body: Column(
        children: [
          // Admin Tenant Switcher Bar with Unreplied Numeric Badge per Penyewa
          if (isAdminViewer && threads.isNotEmpty)
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.pageMargin,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: TaniSewaColors.surfaceContainerLow,
                border: Border(
                  bottom: BorderSide(color: TaniSewaColors.outlineVariant),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: threads.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final t = threads[idx];
                  final active = t.idUser == state.selectedChatPartnerId;
                  final label = t.unrepliedCount > 0
                      ? '${t.nama} (${t.unrepliedCount})'
                      : t.nama;
                  return ChoiceChip(
                    label: Text(label),
                    selected: active,
                    selectedColor: TaniSewaColors.primary,
                    backgroundColor: t.unrepliedCount > 0
                        ? TaniSewaColors.errorContainer
                        : TaniSewaColors.surfaceContainerLowest,
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                      color: active
                          ? TaniSewaColors.onPrimary
                          : (t.unrepliedCount > 0
                              ? TaniSewaColors.onErrorContainer
                              : TaniSewaColors.onSurface),
                    ),
                    onSelected: (_) => _refreshChat(partnerId: t.idUser),
                  );
                },
              ),
            ),

          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                      child: Text(
                        'Belum ada pesan percakapan. Tulis pesan di bawah untuk memulai konsultasi.',
                        textAlign: TextAlign.center,
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                      horizontal: TaniSewaSpacing.pageMargin,
                      vertical: TaniSewaSpacing.gutterMd,
                    ),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: TaniSewaSpacing.gutterMd),
                    itemBuilder: (_, idx) {
                      final msg = messages[idx];
                      final isMine = msg.idPengirim == currentUser?.idUser;
                      return _ChatBubble(message: msg, alignRight: isMine);
                    },
                  ),
          ),
        ],
      ),
      bottomBar: Container(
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 30,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickReplyChip(
                    label: isAdminViewer
                        ? 'Unit Siap Dikirim'
                        : 'Cek Ketersediaan Alat',
                    onTap: () => _send(
                      isAdminViewer
                          ? 'Unit sudah kami cek kondisinya dan siap diserahterimakan.'
                          : 'Halo Admin, apakah stok alat untuk minggu ini tersedia?',
                    ),
                  ),
                  const SizedBox(width: 6),
                  _QuickReplyChip(
                    label: isAdminViewer
                        ? 'Pembayaran Diterima'
                        : 'Konfirmasi Pembayaran',
                    onTap: () => _send(
                      isAdminViewer
                          ? 'Bukti pembayaran sudah kami verifikasi. Terima kasih!'
                          : 'Halo Admin, saya sudah mengunggah bukti pembayaran sewa.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    onSubmitted: _send,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: InputDecoration(
                      hintText: isAdminViewer
                          ? 'Tulis balasan untuk penyewa...'
                          : 'Tulis pesan untuk admin...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterMd,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.outlineVariant,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm),
                Material(
                  color: TaniSewaColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _sending ? null : () => _send(_inputCtrl.text),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: _sending
                          ? Padding(
                              padding: EdgeInsets.all(11),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: TaniSewaColors.onPrimary,
                              ),
                            )
                          : Icon(
                              Icons.send_rounded,
                              size: 19,
                              color: TaniSewaColors.onPrimary,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool alignRight;

  const _ChatBubble({
    required this.message,
    required this.alignRight,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
          decoration: BoxDecoration(
            color: alignRight
                ? TaniSewaColors.primary
                : TaniSewaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(TaniSewaRadius.md),
            border: alignRight
                ? null
                : Border.all(color: TaniSewaColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!alignRight) ...[
                Text(
                  message.senderName,
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                message.text,
                style: TaniSewaTextStyles.bodyMd.copyWith(
                  color: alignRight
                      ? TaniSewaColors.onPrimary
                      : TaniSewaColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  message.timeLabel,
                  style: TaniSewaTextStyles.monoMd.copyWith(
                    fontSize: 12,
                    color: alignRight
                        ? TaniSewaColors.onPrimaryContainer
                        : TaniSewaColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickReplyChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickReplyChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TaniSewaColors.surfaceContainerLow,
      shape: StadiumBorder(
        side: BorderSide(color: TaniSewaColors.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.gutterMd,
            vertical: 5,
          ),
          child: Text(label, style: TaniSewaTextStyles.labelSm),
        ),
      ),
    );
  }
}
