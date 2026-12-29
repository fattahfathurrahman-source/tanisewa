part of 'admin_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Ringkasan Admin: dashboard statistik alat, transaksi & antrean proses.
// ============================================================================

class RingkasanAdminScreen extends StatelessWidget { // halaman RingkasanAdminScreen
  const RingkasanAdminScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final adminName = state.currentUser?.name ?? 'Admin'; // siapkan variabel adminName
    final queue = state.adminActionQueue; // siapkan variabel queue
    final allTxs = state.transactions; // siapkan variabel allTxs

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Ringkasan Admin', // judul utama
        subtitle: '$adminName · Admin', // judul utama
        actions: _buildAdminTopActions(context, state), // isi nilai untuk actions
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: state.refreshAllData, // isi nilai untuk onRefresh
        child: ListView( // daftar yang bisa digeser naik-turun
          physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
            vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
          ),
          children: [ // isi komponen di dalamnya
            // Total Master Data KPI Cards
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.primary, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Total Master Alat', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onPrimaryContainer, // atur warna
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '${state.totalMasterAlatCount}', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.headlineLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onPrimary, // atur warna
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: Container( // kotak pembungkus tampilan
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
                    decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                      color: TaniSewaColors.surfaceContainerLowest, // atur warna
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                      border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                    ),
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Total Paket Sewa', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '${state.totalMasterPaketCount}', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.headlineLg.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.primary, // atur warna
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Rekap Transaksi per Status
            Container( // kotak pembungkus tampilan
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surfaceContainerLowest, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
              ),
              child: Column( // susun ke bawah (atas ke bawah)
                crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                children: [ // isi komponen di dalamnya
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: Text( // tulisan yang tampil di layar
                          'Transaksi per Status', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                        ),
                      ),
                      if (state.countMenungguVerifikasi > 0) // cek kondisi sebelum lanjut
                        TaniSewaBadge( // label kecil penanda status
                          label: // tulisan pada tombol/label
                              '${state.countMenungguVerifikasi} Cek Bukti Bayar', // teks yang dikirim atau ditampilkan
                          tone: BadgeTone.warning, // isi nilai untuk tone
                        ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                  Row( // susun ke samping (kiri ke kanan)
                    children: [ // isi komponen di dalamnya
                      Expanded( // isi sisa ruang yang masih kosong
                        child: _StatusCountTile( // komponen tunggal di dalamnya
                          count: state.countDipesan, // isi nilai untuk count
                          label: 'dipesan', // tulisan pada tombol/label
                          bg: TaniSewaColors.warningContainer, // isi nilai untuk bg
                          fg: TaniSewaColors.onWarningContainer, // isi nilai untuk fg
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Expanded( // isi sisa ruang yang masih kosong
                        child: _StatusCountTile( // komponen tunggal di dalamnya
                          count: state.countDisewa, // isi nilai untuk count
                          label: 'disewa', // tulisan pada tombol/label
                          bg: TaniSewaColors.tertiaryContainer, // isi nilai untuk bg
                          fg: TaniSewaColors.onTertiaryContainer, // isi nilai untuk fg
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                      Expanded( // isi sisa ruang yang masih kosong
                        child: _StatusCountTile( // komponen tunggal di dalamnya
                          count: state.countDikembalikan, // isi nilai untuk count
                          label: 'dikembalikan', // tulisan pada tombol/label
                          bg: TaniSewaColors.successContainer, // isi nilai untuk bg
                          fg: TaniSewaColors.onSuccessContainer, // isi nilai untuk fg
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            // Kelola Master & Laporan Omzet Shortcuts
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: _QuickMasterCard( // komponen tunggal di dalamnya
                    icon: Icons.handyman_outlined, // ikon pendukung
                    label: 'Kelola Alat', // tulisan pada tombol/label
                    onTap: () { // aksi saat tombol ditekan atau diubah
                      state.selectedMasterTab = ItemType.alat; // jalankan perintah ini
                      Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                        context, // jalankan perintah ini
                        TaniSewaRoutes.adminMaster, // jalankan perintah ini
                      );
                    },
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // siapkan variabel data
                Expanded( // isi sisa ruang yang masih kosong
                  child: _QuickMasterCard( // komponen tunggal di dalamnya
                    icon: Icons.inventory_2_outlined, // ikon pendukung
                    label: 'Kelola Paket', // tulisan pada tombol/label
                    onTap: () { // aksi saat tombol ditekan atau diubah
                      state.selectedMasterTab = ItemType.paket; // jalankan perintah ini
                      Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                        context, // jalankan perintah ini
                        TaniSewaRoutes.adminMaster, // jalankan perintah ini
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            _QuickMasterCard( // jalankan perintah ini
              icon: Icons.analytics_outlined, // ikon pendukung
              label: // tulisan pada tombol/label
                  'Laporan Pendapatan (${TaniSewaFormatters.rupiah(state.laporan?.totalPendapatan ?? state.totalPendapatanLunas)})', // ubah angka jadi tulisan Rupiah
              onTap: () => Navigator.pushNamed( // buka halaman berikutnya
                context, // jalankan perintah ini
                TaniSewaRoutes.adminLaporan, // jalankan perintah ini
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: Text( // tulisan yang tampil di layar
                    'Proses Transaksi Masuk', // teks yang dikirim atau ditampilkan
                    style: TaniSewaTextStyles.titleLg, // atur bentuk, ukuran, dan warna tulisan
                  ),
                ),
                if (allTxs.isNotEmpty) // cek kondisi sebelum lanjut
                  TextButton( // jalankan perintah ini
                    onPressed: () => Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
                      context, // jalankan perintah ini
                      TaniSewaRoutes.adminVerifikasi, // jalankan perintah ini
                    ),
                    child: Text( // tulisan yang tampil di layar
                      'Lihat Semua (${allTxs.length})', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.primary, // atur warna
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data

            if (queue.isEmpty && allTxs.isEmpty) // cek kalau isiannya masih kosong
              Container( // kotak pembungkus tampilan
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // atur jarak di dalam kotak
                decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                  color: TaniSewaColors.surfaceContainerLowest, // atur warna
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                  border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                ),
                child: Text( // tulisan yang tampil di layar
                  'Belum ada transaksi penyewaan yang masuk.', // teks yang dikirim atau ditampilkan
                  style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
                  ),
                ),
              )
            else if (queue.isNotEmpty) // cek kondisi sebelum lanjut
              for (int i = 0; i < queue.length; i++) ...[ // ulang untuk semua data di daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // cek kondisi sebelum lanjut
                _AdminVerificationCard(tx: queue[i]), // isi nilai untuk _AdminVerificationCard(tx
              ]
            else // jalankan perintah ini
              for (int i = 0; i < allTxs.take(5).length; i++) ...[ // ulang untuk semua data di daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // cek kondisi sebelum lanjut
                _AdminVerificationCard(tx: allTxs[i]), // isi nilai untuk _AdminVerificationCard(tx
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // isi nilai untuk bottomBar
        currentIndex: 0, // isi nilai untuk currentIndex
        badgeCount: queue.length, // isi nilai untuk badgeCount
        onSelect: (idx) => _handleAdminBottomNav(context, 0, idx), // isi nilai untuk onSelect
      ),
    );
  }
}

class _StatusCountTile extends StatelessWidget { // cetakan data _StatusCountTile
  final int count; // siapkan variabel data
  final String label; // siapkan variabel data
  final Color bg; // siapkan variabel data
  final Color fg; // siapkan variabel data

  const _StatusCountTile({ // siapkan variabel data
    required this.count, // data wajib yang diterima bagian ini
    required this.label, // data wajib yang diterima bagian ini
    required this.bg, // data wajib yang diterima bagian ini
    required this.fg, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: bg, // atur warna
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
      ),
      child: Column( // susun ke bawah (atas ke bawah)
        children: [ // isi komponen di dalamnya
          Text( // tulisan yang tampil di layar
            '$count', // teks yang dikirim atau ditampilkan
            style: TaniSewaTextStyles.headlineMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
              color: fg, // atur warna
              fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
            ),
          ),
          const SizedBox(height: 2), // siapkan variabel data
          Text( // tulisan yang tampil di layar
            label, // jalankan perintah ini
            maxLines: 1, // isi nilai untuk maxLines
            overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
            style: TaniSewaTextStyles.labelSm.copyWith(color: fg), // atur bentuk, ukuran, dan warna tulisan
          ),
        ],
      ),
    );
  }
}

class _QuickMasterCard extends StatelessWidget { // cetakan data _QuickMasterCard
  final IconData icon; // siapkan variabel data
  final String label; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _QuickMasterCard({ // siapkan variabel data
    required this.icon, // data wajib yang diterima bagian ini
    required this.label, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: TaniSewaColors.surfaceContainerLowest, // atur warna
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
        side: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
      ),
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
          child: Row( // susun ke samping (kiri ke kanan)
            children: [ // isi komponen di dalamnya
              Icon(icon, size: 22, color: TaniSewaColors.primary), // gambar ikon
              const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
              Expanded( // isi sisa ruang yang masih kosong
                child: Text(label, style: TaniSewaTextStyles.labelLg), // tulisan yang tampil di layar
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified Admin Transaction Card with direct "Detail" inspection button + primary action!
