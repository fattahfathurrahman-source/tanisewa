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

part 'riwayat_screen.dart';
part 'detail_pesanan_screen.dart';
part 'chat_admin_screen.dart';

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
