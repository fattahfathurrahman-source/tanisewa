part of 'admin_screens.dart';

// ============================================================================
// Halaman Ringkasan Admin: dashboard statistik alat, transaksi & antrean proses.
// ============================================================================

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
