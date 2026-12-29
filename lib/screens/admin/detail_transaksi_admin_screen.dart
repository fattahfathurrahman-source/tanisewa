part of 'admin_screens.dart';

// ============================================================================
// Halaman Detail Transaksi Admin: cek bukti bayar, denda & tombol verifikasi.
// ============================================================================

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
