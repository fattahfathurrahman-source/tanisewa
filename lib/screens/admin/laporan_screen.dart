import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/tanisewa_models.dart';
import '../../routes/tanisewa_routes.dart';
import '../../state/tanisewa_state.dart';
import '../../theme/tanisewa_theme.dart';
import '../../widgets/tanisewa_widgets.dart';

/// Laporan Pendapatan & Keterlambatan Admin (`/admin/laporan`)
class LaporanAdminScreen extends StatefulWidget {
  const LaporanAdminScreen({super.key});

  @override
  State<LaporanAdminScreen> createState() => _LaporanAdminScreenState();
}

class _LaporanAdminScreenState extends State<LaporanAdminScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        TaniSewaScope.of(context).refreshLaporan();
      }
    });
  }

  Future<void> _salinCsv(TaniSewaState state) async {
    final buf = StringBuffer();
    buf.writeln(
      'Kode,Penyewa,No_HP,Tanggal_Sewa,Durasi_Hari,Total_Harga,Metode_Bayar,Status,Keterlambatan_Hari',
    );
    for (final tx in state.transactions) {
      final tgl =
          '${tx.startDate.year}-${tx.startDate.month.toString().padLeft(2, '0')}-${tx.startDate.day.toString().padLeft(2, '0')}';
      final safeName = tx.tenantName.replaceAll(',', ' ');
      final safeMethod = tx.paymentMethod.replaceAll(',', ' ');
      buf.writeln(
        '${tx.code},$safeName,${tx.tenantPhone},$tgl,${tx.durationDays},${tx.totalAmount},$safeMethod,${tx.status.dbValue},${tx.overdueDays}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Data laporan CSV berhasil disalin! Siap ditempel ke Excel / Google Sheets.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final laporan = state.laporan;
    final overdueList = state.transactions.where((t) => t.isOverdue).toList();

    final totalPendapatan = laporan?.totalPendapatan ?? state.totalPendapatanLunas;
    final bulanIni = laporan?.pendapatanBulanIni ?? state.totalPendapatanLunas;
    final totalOrder = laporan?.totalTransaksiLunas ??
        state.transactions.where((t) => t.status.isPaidAndVerified).length;
    final totalTerlambat = laporan?.totalTerlambat ?? overdueList.length;
    final topItems = laporan?.topItems ?? const <TopRentedItem>[];

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: 'Laporan Pendapatan',
        subtitle: 'Rekap Omzet & Keterlambatan Sewa',
        onBack: () => Navigator.pop(context),
        actions: [
          TaniSewaCircleIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Perbarui laporan',
            iconColor: TaniSewaColors.primary,
            onTap: () => state.refreshLaporan(),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: TaniSewaColors.primary,
        onRefresh: () => state.refreshLaporan(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.pageMargin,
            vertical: TaniSewaSpacing.gutterMd,
          ),
          children: [
            // Hero Total Omzet
            Container(
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg),
              decoration: BoxDecoration(
                color: TaniSewaColors.primary,
                borderRadius: BorderRadius.circular(TaniSewaRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Pendapatan Terverifikasi',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TaniSewaFormatters.rupiah(totalPendapatan),
                    style: TaniSewaTextStyles.displayLgMobile.copyWith(
                      color: TaniSewaColors.onPrimary,
                      fontFeatures: TaniSewaTextStyles.tabular,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bulan Ini: ${TaniSewaFormatters.rupiah(bulanIni)} · $totalOrder Transaksi Lunas',
                    style: TaniSewaTextStyles.labelSm.copyWith(
                      color: TaniSewaColors.onPrimaryContainer,
                      fontFeatures: TaniSewaTextStyles.tabular,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // 2-Column KPI
            Row(
              children: [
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
                          'Transaksi Lunas',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$totalOrder',
                          style: TaniSewaTextStyles.headlineLg.copyWith(
                            color: TaniSewaColors.success,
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
                      color: totalTerlambat > 0
                          ? TaniSewaColors.errorContainer
                          : TaniSewaColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                      border: Border.all(
                        color: totalTerlambat > 0
                            ? TaniSewaColors.error
                            : TaniSewaColors.outlineVariant,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sewa Terlambat',
                          style: TaniSewaTextStyles.labelSm.copyWith(
                            color: totalTerlambat > 0
                                ? TaniSewaColors.onErrorContainer
                                : TaniSewaColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$totalTerlambat',
                          style: TaniSewaTextStyles.headlineLg.copyWith(
                            color: totalTerlambat > 0
                                ? TaniSewaColors.onErrorContainer
                                : TaniSewaColors.onSurface,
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

            // Top Rented Items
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
                    'Alat & Paket Paling Laris',
                    style: TaniSewaTextStyles.titleMd,
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm),
                  if (topItems.isEmpty)
                    Text(
                      'Belum ada data transaksi lunas untuk dianalisis.',
                      style: TaniSewaTextStyles.bodyMd.copyWith(
                        color: TaniSewaColors.onSurfaceVariant,
                      ),
                    )
                  else
                    for (int i = 0; i < topItems.length; i++) ...[
                      if (i > 0) const Divider(height: 16),
                      Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: TaniSewaColors.surfaceContainerLow,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                color: TaniSewaColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topItems[i].namaItem,
                                  style: TaniSewaTextStyles.labelLg,
                                ),
                                Text(
                                  '${topItems[i].totalUnit} unit · ${topItems[i].totalOrder} order',
                                  style: TaniSewaTextStyles.labelSm.copyWith(
                                    color: TaniSewaColors.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            TaniSewaFormatters.rupiah(topItems[i].totalOmzet),
                            style: TaniSewaTextStyles.monoMd.copyWith(
                              color: TaniSewaColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd),

            // Overdue Rentals
            if (overdueList.isNotEmpty) ...[
              Text(
                'Daftar Penyewaan Terlambat',
                style: TaniSewaTextStyles.titleLg,
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm),
              for (final tx in overdueList) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: TaniSewaSpacing.gutterSm),
                  padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: TaniSewaColors.errorContainer,
                    borderRadius: BorderRadius.circular(TaniSewaRadius.md),
                    border: Border.all(color: TaniSewaColors.error),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Sewa #${tx.code} · ${tx.tenantName}',
                              style: TaniSewaTextStyles.titleMd.copyWith(
                                color: TaniSewaColors.onErrorContainer,
                              ),
                            ),
                          ),
                          TaniSewaBadge(
                            label: 'Telat ${tx.overdueDays} hr',
                            tone: BadgeTone.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tx.summaryTitle} · Estimasi Denda: ${TaniSewaFormatters.rupiah(tx.estimatedLateFee)}',
                        style: TaniSewaTextStyles.labelSm.copyWith(
                          color: TaniSewaColors.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TaniSewaSecondaryButton(
                        icon: Icons.visibility_outlined,
                        label: 'Buka Detail & Hubungi Penyewa',
                        onTap: () {
                          state.selectedTransactionId = tx.idTransaksi;
                          Navigator.pushNamed(
                            context,
                            TaniSewaRoutes.adminTransaksiDetail,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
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
          icon: Icons.download_rounded,
          label: 'Salin Laporan CSV (Excel)',
          onTap: () => _salinCsv(state),
        ),
      ),
    );
  }
}
