import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';
import '../penyewa/riwayat_chat_screens.dart' show ConditionPhotoPair;

void _handleAdminBottomNav(BuildContext context, int currentIdx, int targetIdx) {
  if (currentIdx == targetIdx) return;
  switch (targetIdx) {
    case 0:
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.admin);
      break;
    case 1:
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminMaster);
      break;
    case 2:
      Navigator.pushReplacementNamed(context, TaniSewaRoutes.adminVerifikasi);
      break;
  }
}

List<Widget> _buildAdminTopActions(BuildContext context, TaniSewaState state) {
  return const [
    TaniSewaChatIconButton(tooltip: 'Chat Konsultasi Penyewa'),
    TaniSewaProfileIconButton(),
  ];
}

void _openAdminTransactionDetail(
  BuildContext context,
  TaniSewaState state,
  RentalTransaction tx,
) {
  state.selectedTransactionId = tx.idTransaksi;
  Navigator.pushNamed(context, TaniSewaRoutes.adminTransaksiDetail);
}

/// Ringkasan Admin (`/admin`) backed by live MySQL queries & real-time sync.
class RingkasanAdminScreen extends StatelessWidget {
  const RingkasanAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final adminName = state.currentUser?.name ?? 'Admin';
    final queue = state.adminActionQueue;
    final allTxs = state.transactions;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Ringkasan Admin',
        subtitle: '$adminName · Admin',
        actions: _buildAdminTopActions(context, state),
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
            // Total Master Data KPI Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                    decoration: BoxDecoration(
                      color: TaniSewaColors.primary,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Master Alat',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs),
                        Text(
                          '${state.totalMasterAlatCount}',
                          style: TaniSewaTextStyles.headlineLg.copyWith(
                            color: TaniSewaColors.onPrimary,
                            fontFeatures: TaniSewaTextStyles.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd),
                Expanded(
                  child: Container(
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
                          'Total Paket Sewa',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs),
                        Text(
                          '${state.totalMasterPaketCount}',
                          style: TaniSewaTextStyles.headlineLg.copyWith(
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
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // Rekap Transaksi per Status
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
                          'Transaksi per Status',
                          style: TaniSewaTextStyles.titleMd,
                        ),
                      ),
                      if (state.countMenungguVerifikasi > 0)
                        TaniSewaBadge(
                          label:
                              '${state.countMenungguVerifikasi} Cek Bukti Bayar',
                          tone: BadgeTone.warning,
                        ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  Row(
                    children: [
                      Expanded(
                        child: _StatusCountTile(
                          count: state.countDipesan,
                          label: 'dipesan',
                          bg: TaniSewaColors.warningContainer,
                          fg: TaniSewaColors.onWarningContainer,
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                      Expanded(
                        child: _StatusCountTile(
                          count: state.countDisewa,
                          label: 'disewa',
                          bg: TaniSewaColors.tertiaryContainer,
                          fg: TaniSewaColors.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm),
                      Expanded(
                        child: _StatusCountTile(
                          count: state.countDikembalikan,
                          label: 'dikembalikan',
                          bg: TaniSewaColors.successContainer,
                          fg: TaniSewaColors.onSuccessContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // Kelola Master & Laporan Omzet Shortcuts
            Row(
              children: [
                Expanded(
                  child: _QuickMasterCard(
                    icon: Icons.handyman_outlined,
                    label: 'Kelola Alat',
                    onTap: () {
                      state.selectedMasterTab = ItemType.alat;
                      Navigator.pushReplacementNamed(
                        context,
                        TaniSewaRoutes.adminMaster,
                      );
                    },
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd),
                Expanded(
                  child: _QuickMasterCard(
                    icon: Icons.inventory_2_outlined,
                    label: 'Kelola Paket',
                    onTap: () {
                      state.selectedMasterTab = ItemType.paket;
                      Navigator.pushReplacementNamed(
                        context,
                        TaniSewaRoutes.adminMaster,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            _QuickMasterCard(
              icon: Icons.analytics_outlined,
              label:
                  'Laporan Pendapatan (${TaniSewaFormatters.rupiah(state.laporan?.totalPendapatan ?? state.totalPendapatanLunas)})',
              onTap: () => Navigator.pushNamed(
                context,
                TaniSewaRoutes.adminLaporan,
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Proses Transaksi Masuk',
                    style: TaniSewaTextStyles.titleLg,
                  ),
                ),
                if (allTxs.isNotEmpty)
                  TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      TaniSewaRoutes.adminVerifikasi,
                    ),
                    child: Text(
                      'Lihat Semua (${allTxs.length})',
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        color: TaniSewaColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterXs),

            if (queue.isEmpty && allTxs.isEmpty)
              Container(
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg),
                decoration: BoxDecoration(
                  color: TaniSewaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                  border: Border.all(color: TaniSewaColors.outlineVariant),
                ),
                child: Text(
                  'Belum ada transaksi penyewaan yang masuk.',
                  style: TaniSewaTextStyles.bodyMd.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
              )
            else if (queue.isNotEmpty)
              for (int i = 0; i < queue.length; i++) ...[
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm),
                _AdminVerificationCard(tx: queue[i]),
              ]
            else
              for (int i = 0; i < allTxs.take(5).length; i++) ...[
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm),
                _AdminVerificationCard(tx: allTxs[i]),
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav(
        currentIndex: 0,
        badgeCount: queue.length,
        onSelect: (idx) => _handleAdminBottomNav(context, 0, idx),
      ),
    );
  }
}

class _StatusCountTile extends StatelessWidget {
  final int count;
  final String label;
  final Color bg;
  final Color fg;

  const _StatusCountTile({
    required this.count,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TaniSewaTextStyles.headlineMd.copyWith(
              color: fg,
              fontFeatures: TaniSewaTextStyles.tabular,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TaniSewaTextStyles.labelSm.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class _QuickMasterCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickMasterCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TaniSewaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.md),
        side: BorderSide(color: TaniSewaColors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
          child: Row(
            children: [
              Icon(icon, size: 22, color: TaniSewaColors.primary),
              const SizedBox(width: TaniSewaSpacing.gutterSm),
              Expanded(
                child: Text(label, style: TaniSewaTextStyles.labelLg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified Admin Transaction Card with direct "Detail" inspection button + primary action!
class _AdminVerificationCard extends StatelessWidget {
  final RentalTransaction tx;

  const _AdminVerificationCard({required this.tx});

  Future<void> _decidePayment(
    BuildContext context,
    TaniSewaState state, {
    required bool setujui,
  }) async {
    final isPenalty = tx.status == TxStatus.verifikasiDenda; // Cek apakah Admin sedang memverifikasi bukti denda
    try {
      if (isPenalty) {
        await state.verifikasiDendaAdmin( // Setujui/Tolak bukti denda (jika disetujui -> status dikembalikan & stok pulih)
          idTransaksi: tx.idTransaksi,
          setujui: setujui,
        );
      } else {
        await state.verifikasiPembayaranAdmin( // Setujui/Tolak bukti bayar awal (jika disetujui -> status dipesan)
          idTransaksi: tx.idTransaksi,
          setujui: setujui,
        );
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPenalty
                ? (setujui
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.'
                    : 'Bukti denda #${tx.code} ditolak. Penyewa diminta unggah ulang.')
                : (setujui
                    ? 'Pembayaran #${tx.code} disetujui. Status kini "dipesan".'
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi;
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda;
    final isReviewStage = isPaymentReview || isPenaltyReview;
    final isConditionStage =
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa;
    final reviewPhoto = isPenaltyReview ? tx.buktiDenda : tx.buktiBayar;

    return Material(
      color: TaniSewaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.md),
        side: BorderSide(
          color: isReviewStage
              ? TaniSewaColors.primary
              : TaniSewaColors.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.md),
        onTap: () => _openAdminTransactionDetail(context, state, tx),
        child: Padding(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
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
                          '${tx.tenantName} · ${tx.summaryTitle} (${tx.durationDays} Hari)',
                          style: TaniSewaTextStyles.bodyMd.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tx.hasLatePenalty
                              ? '${TaniSewaFormatters.rupiah(tx.totalAmount)} · Denda: ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)}'
                              : '${TaniSewaFormatters.rupiah(tx.totalAmount)} · ${tx.paymentMethod}',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: tx.hasLatePenalty
                                ? TaniSewaColors.error
                                : TaniSewaColors.primary,
                            fontFeatures: TaniSewaTextStyles.tabular,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Lokasi: ${tx.deliveryAddress} (${tx.tenantPhone})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TaniSewaBadge.forTxStatus(tx.status),
                      if (tx.isOverdue) ...[
                        const SizedBox(height: 4),
                        TaniSewaBadge(
                          label: 'Telat ${tx.overdueDays} hr',
                          tone: BadgeTone.error,
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              if (isReviewStage &&
                  reviewPhoto != null &&
                  reviewPhoto.isNotEmpty) ...[
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                GestureDetector(
                  onTap: () => showFullImagePreviewDialog(
                    context,
                    title: isPenaltyReview
                        ? 'Bukti Pembayaran Denda #${tx.code}'
                        : 'Bukti Pembayaran #${tx.code}',
                    imageSource: reviewPhoto,
                    caption: isPenaltyReview
                        ? '${tx.tenantName} · Denda ${TaniSewaFormatters.rupiah(tx.effectiveLateFee)} (${tx.paymentMethod})'
                        : '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})',
                  ),
                  child: TaniSewaSmartImage(
                    source: reviewPhoto,
                    width: double.infinity,
                    height: 140,
                    borderRadius: TaniSewaRadius.sm,
                    showBorder: true,
                  ),
                ),
              ],

              const SizedBox(height: TaniSewaSpacing.gutterSm),
              const Divider(height: 1),
              const SizedBox(height: TaniSewaSpacing.gutterSm),

              if (isReviewStage)
                Row(
                  children: [
                    TaniSewaSecondaryButton(
                      icon: Icons.visibility_outlined,
                      label: 'Detail',
                      expand: false,
                      textColor: TaniSewaColors.onSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterSm,
                        vertical: 9,
                      ),
                      onTap: () =>
                          _openAdminTransactionDetail(context, state, tx),
                    ),
                    const SizedBox(width: 6),
                    TaniSewaSecondaryButton(
                      label: 'Tolak',
                      expand: false,
                      textColor: TaniSewaColors.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterSm,
                        vertical: 9,
                      ),
                      onTap: state.isBusy
                          ? null
                          : () =>
                              _decidePayment(context, state, setujui: false),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TaniSewaPrimaryButton(
                        icon: Icons.verified_outlined,
                        label: 'Setujui',
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        onTap: state.isBusy
                            ? null
                            : () =>
                                _decidePayment(context, state, setujui: true),
                      ),
                    ),
                  ],
                )
              else if (isConditionStage)
                Row(
                  children: [
                    TaniSewaSecondaryButton(
                      icon: Icons.visibility_outlined,
                      label: 'Lihat Detail',
                      expand: false,
                      textColor: TaniSewaColors.onSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterMd,
                        vertical: 9,
                      ),
                      onTap: () =>
                          _openAdminTransactionDetail(context, state, tx),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TaniSewaPrimaryButton(
                        icon: Icons.photo_camera_outlined,
                        label: tx.status == TxStatus.dipesan
                            ? 'Foto & Disewa'
                            : 'Foto & Kembali',
                        padding: const EdgeInsets.symmetric(
                          horizontal: TaniSewaSpacing.gutterSm,
                          vertical: 9,
                        ),
                        onTap: () {
                          state.selectedTransactionId = tx.idTransaksi;
                          Navigator.pushNamed(
                            context,
                            TaniSewaRoutes.adminKamera,
                          );
                        },
                      ),
                    ),
                  ],
                )
              else
                TaniSewaSecondaryButton(
                  icon: Icons.visibility_outlined,
                  label: 'Lihat Detail Transaksi',
                  trailingIcon: Icons.chevron_right_rounded,
                  onTap: () =>
                      _openAdminTransactionDetail(context, state, tx),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Complete Admin Transaction Detail Screen (`/admin/transaksi/detail`)
/// Shows full tenant profile, items, payment receipt verification, condition photos & actions!
class AdminDetailTransaksiScreen extends StatefulWidget {
  const AdminDetailTransaksiScreen({super.key});

  @override
  State<AdminDetailTransaksiScreen> createState() =>
      _AdminDetailTransaksiScreenState();
}

class _AdminDetailTransaksiScreenState
    extends State<AdminDetailTransaksiScreen> {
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

  /// Memproses keputusan Admin (Setujui / Tolak) untuk pembayaran sewa atau denda.
  Future<void> _decidePayment(
    TaniSewaState state,
    RentalTransaction tx, {
    required bool setujui,
  }) async {
    final isPenalty = tx.status == TxStatus.verifikasiDenda; // Cek apakah Admin sedang memverifikasi bukti denda
    try {
      if (isPenalty) {
        await state.verifikasiDendaAdmin( // Setujui/Tolak bukti denda (jika disetujui -> status dikembalikan & stok pulih)
          idTransaksi: tx.idTransaksi,
          setujui: setujui,
        );
      } else {
        await state.verifikasiPembayaranAdmin( // Setujui/Tolak bukti bayar awal (jika disetujui -> status dipesan)
          idTransaksi: tx.idTransaksi,
          setujui: setujui,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPenalty
                ? (setujui
                    ? 'Pembayaran denda #${tx.code} disetujui. Pesanan selesai & stok kembali.'
                    : 'Bukti denda #${tx.code} ditolak.')
                : (setujui
                    ? 'Pembayaran #${tx.code} berhasil disetujui ("dipesan").'
                    : 'Pembayaran #${tx.code} ditolak & stok dikembalikan.'),
          ),
        ),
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
        body: Center(child: Text('Detail transaksi tidak ditemukan')),
      );
    }

    final isPaymentReview = tx.status == TxStatus.menungguVerifikasi;
    final isPenaltyReview = tx.status == TxStatus.verifikasiDenda;
    final isConditionStage =
        tx.status == TxStatus.dipesan || tx.status == TxStatus.disewa;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Detail Transaksi',
        subtitle: '#${tx.code} · ${tx.tenantName}',
        monoSubtitle: false,
        onBack: () => Navigator.pop(context),
        actions: [TaniSewaBadge.forTxStatus(tx.status)],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterMd,
        ),
        children: [
          // 1. Tahapan Status Penyewaan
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
                        'Tahapan Penyewaan',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    if (tx.createdAt != null && tx.createdAt!.isNotEmpty)
                      Text(
                        tx.createdAt!,
                        style: TaniSewaTextStyles.monoMd.copyWith(
                          fontSize: 11,
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                TaniSewaStatusStepper(status: tx.status),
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

          // 2. Data Penyewa & Lokasi Pengiriman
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
                        'Informasi Penyewa & Lahan',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    TaniSewaSecondaryButton(
                      icon: Icons.chat_outlined,
                      label: 'Chat Penyewa',
                      expand: false,
                      textStyle: TaniSewaTextStyles.labelSm,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterSm,
                        vertical: 6,
                      ),
                      onTap: () {
                        state.selectedChatPartnerId = tx.idUser;
                        Navigator.pushNamed(
                          context,
                          TaniSewaRoutes.chat,
                          arguments: tx.idUser,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _DetailInfoRow(label: 'Nama Penyewa', value: tx.tenantName),
                if (tx.tenantEmail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _DetailInfoRow(label: 'Email Akun', value: tx.tenantEmail),
                ],
                const SizedBox(height: 4),
                _DetailInfoRow(label: 'Nomor HP', value: tx.tenantPhone),
                const SizedBox(height: 4),
                _DetailInfoRow(
                  label: 'Jadwal Sewa',
                  value:
                      '${TaniSewaFormatters.rentangTanggal(tx.startDate, tx.endDate)} (${tx.durationDays} Hari)',
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                const Divider(height: 1),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  'Alamat Pengiriman / Lokasi Lahan',
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(tx.deliveryAddress, style: TaniSewaTextStyles.bodyMd),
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

          // 3. Rincian Item yang Disewa (`detail_transaksi`)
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
                  'Rincian Item Disewa (${tx.items.length})',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                for (int i = 0; i < tx.items.length; i++) ...[
                  if (i > 0) ...[
                    const SizedBox(height: TaniSewaSpacing.gutterSm),
                    const Divider(height: 1),
                    const SizedBox(height: TaniSewaSpacing.gutterSm),
                  ],
                  Row(
                    children: [
                      TaniSewaSmartImage(
                        source: tx.items[i].imageSource,
                        width: 60,
                        height: 60,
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
                              '${tx.items[i].quantity} unit × ${TaniSewaFormatters.rupiah(tx.items[i].pricePerDay)}/hr × ${tx.durationDays} hari',
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                color: TaniSewaColors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                                fontFeatures: TaniSewaTextStyles.tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TaniSewaFormatters.rupiah(tx.items[i].subtotal),
                        style: TaniSewaTextStyles.monoMd.copyWith(
                          color: TaniSewaColors.primary,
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
                        'Total Nilai Sewa',
                        style: TaniSewaTextStyles.titleMd,
                      ),
                    ),
                    Text(
                      TaniSewaFormatters.rupiah(tx.totalAmount),
                      style: TaniSewaTextStyles.titleLg.copyWith(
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

          // 4. Pembayaran & Bukti Transfer (`metode_bayar`, `bukti_bayar`)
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
                  'Pembayaran & Bukti Transfer',
                  style: TaniSewaTextStyles.titleMd,
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                _DetailInfoRow(label: 'Metode Bayar', value: tx.paymentMethod),
                const SizedBox(height: 4),
                _DetailInfoRow(
                  label: 'Waktu Unggah Bukti',
                  value: tx.waktuBayar ?? 'Belum diunggah',
                ),
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                if (tx.buktiBayar != null && tx.buktiBayar!.isNotEmpty)
                  GestureDetector(
                    onTap: () => showFullImagePreviewDialog(
                      context,
                      title: 'Bukti Pembayaran #${tx.code}',
                      imageSource: tx.buktiBayar!,
                      caption:
                          '${tx.tenantName} · ${TaniSewaFormatters.rupiah(tx.totalAmount)} (${tx.paymentMethod})',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TaniSewaSmartImage(
                          source: tx.buktiBayar!,
                          width: double.infinity,
                          height: 180,
                          borderRadius: TaniSewaRadius.def,
                          showBorder: true,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Ketuk foto bukti bayar untuk memperbesar',
                          textAlign: TextAlign.center,
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                    decoration: BoxDecoration(
                      color: TaniSewaColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
                    ),
                    child: Text(
                      'Penyewa belum mengunggah foto bukti pembayaran.',
                      textAlign: TextAlign.center,
                      style: TaniSewaTextStyles.labelSm.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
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

          // 5. Riwayat & Foto Kondisi Alat (`riwayat_kondisi`)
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
                  'Riwayat & Foto Kondisi Alat',
                  style: TaniSewaTextStyles.titleMd,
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
        ],
      ),
      bottomBar: (isPaymentReview || isPenaltyReview)
          ? Container(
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
                      icon: Icons.close_rounded,
                      label: isPenaltyReview ? 'Tolak Denda' : 'Tolak Bukti',
                      textColor: TaniSewaColors.error,
                      onTap: state.isBusy
                          ? null
                          : () => _decidePayment(state, tx, setujui: false),
                    ),
                  ),
                  const SizedBox(width: TaniSewaSpacing.gutterSm),
                  Expanded(
                    flex: 2,
                    child: TaniSewaPrimaryButton(
                      icon: Icons.verified_outlined,
                      label: isPenaltyReview
                          ? 'Setujui Denda & Selesaikan'
                          : 'Setujui Pembayaran',
                      loading: state.isBusy,
                      onTap: () => _decidePayment(state, tx, setujui: true),
                    ),
                  ),
                ],
              ),
            )
          : isConditionStage
              ? Container(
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
                    icon: Icons.photo_camera_outlined,
                    label: tx.status == TxStatus.dipesan
                        ? 'Ambil Foto Kondisi & Ubah ke Disewa'
                        : 'Ambil Foto Pengembalian & Selesaikan',
                    onTap: () {
                      state.selectedTransactionId = tx.idTransaksi;
                      Navigator.pushNamed(context, TaniSewaRoutes.adminKamera);
                    },
                  ),
                )
              : null,
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TaniSewaTextStyles.bodyMd.copyWith(
            color: TaniSewaColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TaniSewaTextStyles.bodyMd.copyWith(
              fontFeatures: TaniSewaTextStyles.tabular,
            ),
          ),
        ),
      ],
    );
  }
}

/// Master Data Alat & Paket (`/admin/master`) backed by MySQL `alat` & `paket_sewa`.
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
class VerifikasiFotoScreen extends StatefulWidget {
  const VerifikasiFotoScreen({super.key});

  @override
  State<VerifikasiFotoScreen> createState() => _VerifikasiFotoScreenState();
}

class _VerifikasiFotoScreenState extends State<VerifikasiFotoScreen> {
  String _filter = 'antrean'; // 'antrean' | 'semua' | 'selesai'

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final adminName = state.currentUser?.name ?? 'Admin';
    final queue = state.adminActionQueue;
    final all = state.transactions;
    final completed = all
        .where((t) =>
            t.status == TxStatus.dikembalikan || t.status == TxStatus.ditolak)
        .toList();

    final List<RentalTransaction> visible = switch (_filter) {
      'semua' => all,
      'selesai' => completed,
      _ => queue,
    };

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Verifikasi & Transaksi',
        subtitle: '$adminName · Admin',
        actions: _buildAdminTopActions(context, state),
      ),
      body: RefreshIndicator(
        color: TaniSewaColors.primary,
        onRefresh: state.refreshTransaksi,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.pageMargin,
            vertical: TaniSewaSpacing.gutterMd,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
              decoration: BoxDecoration(
                color: TaniSewaColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                border: Border.all(color: TaniSewaColors.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Antrean Bukti Bayar & Foto Kondisi',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${queue.length} Perlu Tindakan · ${all.length} Total',
                          style: TaniSewaTextStyles.headlineMd.copyWith(
                            fontFeatures: TaniSewaTextStyles.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.verified_user_outlined,
                    size: 28,
                    color: TaniSewaColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),

            // Filter tabs so Admin can inspect detail of ANY transaction
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('Perlu Tindakan (${queue.length})'),
                    selected: _filter == 'antrean',
                    selectedColor: TaniSewaColors.primary,
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                      color: _filter == 'antrean'
                          ? TaniSewaColors.onPrimary
                          : TaniSewaColors.onSurfaceVariant,
                    ),
                    onSelected: (_) => setState(() => _filter = 'antrean'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Semua Transaksi (${all.length})'),
                    selected: _filter == 'semua',
                    selectedColor: TaniSewaColors.primary,
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                      color: _filter == 'semua'
                          ? TaniSewaColors.onPrimary
                          : TaniSewaColors.onSurfaceVariant,
                    ),
                    onSelected: (_) => setState(() => _filter = 'semua'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Selesai (${completed.length})'),
                    selected: _filter == 'selesai',
                    selectedColor: TaniSewaColors.primary,
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                      color: _filter == 'selesai'
                          ? TaniSewaColors.onPrimary
                          : TaniSewaColors.onSurfaceVariant,
                    ),
                    onSelected: (_) => setState(() => _filter = 'selesai'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            if (visible.isEmpty)
              Container(
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                decoration: BoxDecoration(
                  color: TaniSewaColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                  border: Border.all(color: TaniSewaColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.task_alt_rounded,
                      size: 40,
                      color: TaniSewaColors.success,
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm),
                    Text(
                      'Tidak ada transaksi pada filter ini',
                      style: TaniSewaTextStyles.titleMd,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ketuk tab "Semua Transaksi" untuk melihat riwayat transaksi keseluruhan.',
                      textAlign: TextAlign.center,
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (int i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterMd),
                _AdminVerificationCard(tx: visible[i]),
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav(
        currentIndex: 2,
        badgeCount: queue.length,
        onSelect: (idx) => _handleAdminBottomNav(context, 2, idx),
      ),
    );
  }
}

/// Kamera & Ubah Status Bertahap (`/admin/kamera`) -> inserts into `riwayat_kondisi`.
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
