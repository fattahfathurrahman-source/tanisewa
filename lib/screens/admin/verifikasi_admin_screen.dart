part of 'admin_screens.dart';

// ============================================================================
// Halaman Antrean Verifikasi & Foto Kondisi Admin.
// ============================================================================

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
