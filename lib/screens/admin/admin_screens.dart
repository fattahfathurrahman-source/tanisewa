import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../services/tanisewa_api.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';
import '../penyewa/riwayat_chat_screens.dart' show ConditionPhotoPair;

part 'ringkasan_admin_screen.dart';
part 'detail_transaksi_admin_screen.dart';
part 'master_data_screen.dart';
part 'verifikasi_admin_screen.dart';
part 'kamera_kondisi_screen.dart';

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
