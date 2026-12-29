part of 'admin_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Ringkasan Admin: dashboard statistik alat, transaksi & antrean proses.
// ============================================================================

class RingkasanAdminScreen extends StatelessWidget { // Definisi class RingkasanAdminScreen
  const RingkasanAdminScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final adminName = state.currentUser?.name ?? 'Admin'; // Inisialisasi nilai adminName
    final queue = state.adminActionQueue; // Inisialisasi nilai queue
    final allTxs = state.transactions; // Inisialisasi nilai allTxs

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Ringkasan Admin', // Judul utama yang ditampilkan
        subtitle: '$adminName · Admin', // Judul utama yang ditampilkan
        actions: _buildAdminTopActions(context, state), // Eksekusi pernyataan/properti program
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: state.refreshAllData, // Eksekusi pernyataan/properti program
        child: ListView( // Daftar konten yang dapat digulir (scroll)
          physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
            vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          ),
          children: [ // Daftar widget anak di dalam tata letak ini
            // Total Master Data KPI Cards
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.primary, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Total Master Alat', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onPrimaryContainer, // Pengaturan warna elemen
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '${state.totalMasterAlatCount}', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.headlineLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
                    padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
                    decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                      color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                      borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                      border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                    ),
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Total Paket Sewa', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                        const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '${state.totalMasterPaketCount}', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.headlineLg.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.primary, // Pengaturan warna elemen
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Rekap Transaksi per Status
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              ),
              child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                children: [ // Daftar widget anak di dalam tata letak ini
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: Text( // Tampilkan widget teks di layar
                          'Transaksi per Status', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                        ),
                      ),
                      if (state.countMenungguVerifikasi > 0) // Pengecekan kondisi percabangan
                        TaniSewaBadge( // Label badge status berwarna
                          label: // Teks label yang ditampilkan pada komponen
                              '${state.countMenungguVerifikasi} Cek Bukti Bayar', // Eksekusi pernyataan/properti program
                          tone: BadgeTone.warning, // Eksekusi pernyataan/properti program
                        ),
                    ],
                  ),
                  const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                  Row( // Susun widget anak secara horizontal (kiri ke kanan)
                    children: [ // Daftar widget anak di dalam tata letak ini
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: _StatusCountTile( // Widget anak di dalam pembungkus ini
                          count: state.countDipesan, // Eksekusi pernyataan/properti program
                          label: 'dipesan', // Teks label yang ditampilkan pada komponen
                          bg: TaniSewaColors.warningContainer, // Eksekusi pernyataan/properti program
                          fg: TaniSewaColors.onWarningContainer, // Eksekusi pernyataan/properti program
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: _StatusCountTile( // Widget anak di dalam pembungkus ini
                          count: state.countDisewa, // Eksekusi pernyataan/properti program
                          label: 'disewa', // Teks label yang ditampilkan pada komponen
                          bg: TaniSewaColors.tertiaryContainer, // Eksekusi pernyataan/properti program
                          fg: TaniSewaColors.onTertiaryContainer, // Eksekusi pernyataan/properti program
                        ),
                      ),
                      const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                      Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                        child: _StatusCountTile( // Widget anak di dalam pembungkus ini
                          count: state.countDikembalikan, // Eksekusi pernyataan/properti program
                          label: 'dikembalikan', // Teks label yang ditampilkan pada komponen
                          bg: TaniSewaColors.successContainer, // Eksekusi pernyataan/properti program
                          fg: TaniSewaColors.onSuccessContainer, // Eksekusi pernyataan/properti program
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            // Kelola Master & Laporan Omzet Shortcuts
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: _QuickMasterCard( // Widget anak di dalam pembungkus ini
                    icon: Icons.handyman_outlined, // Ikon pendukung pada komponen
                    label: 'Kelola Alat', // Teks label yang ditampilkan pada komponen
                    onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      state.selectedMasterTab = ItemType.alat; // Eksekusi pernyataan/properti program
                      Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                        context, // Eksekusi pernyataan/properti program
                        TaniSewaRoutes.adminMaster, // Eksekusi pernyataan/properti program
                      );
                    },
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: _QuickMasterCard( // Widget anak di dalam pembungkus ini
                    icon: Icons.inventory_2_outlined, // Ikon pendukung pada komponen
                    label: 'Kelola Paket', // Teks label yang ditampilkan pada komponen
                    onTap: () { // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      state.selectedMasterTab = ItemType.paket; // Eksekusi pernyataan/properti program
                      Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                        context, // Eksekusi pernyataan/properti program
                        TaniSewaRoutes.adminMaster, // Eksekusi pernyataan/properti program
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            _QuickMasterCard( // Eksekusi pernyataan/properti program
              icon: Icons.analytics_outlined, // Ikon pendukung pada komponen
              label: // Teks label yang ditampilkan pada komponen
                  'Laporan Pendapatan (${TaniSewaFormatters.rupiah(state.laporan?.totalPendapatan ?? state.totalPendapatanLunas)})', // Format angka nominal menjadi format mata uang Rupiah
              onTap: () => Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
                context, // Eksekusi pernyataan/properti program
                TaniSewaRoutes.adminLaporan, // Eksekusi pernyataan/properti program
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: Text( // Tampilkan widget teks di layar
                    'Proses Transaksi Masuk', // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.titleLg, // Pengaturan gaya huruf, ukuran, dan warna teks
                  ),
                ),
                if (allTxs.isNotEmpty) // Pengecekan kondisi percabangan
                  TextButton( // Eksekusi pernyataan/properti program
                    onPressed: () => Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
                      context, // Eksekusi pernyataan/properti program
                      TaniSewaRoutes.adminVerifikasi, // Eksekusi pernyataan/properti program
                    ),
                    child: Text( // Tampilkan widget teks di layar
                      'Lihat Semua (${allTxs.length})', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.primary, // Pengaturan warna elemen
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel

            if (queue.isEmpty && allTxs.isEmpty) // Pengecekan kondisi percabangan
              Container( // Wadah pembungkus dengan padding, warna latar, atau border
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // Pengaturan jarak isi di dalam elemen
                decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                  color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                  border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                ),
                child: Text( // Tampilkan widget teks di layar
                  'Belum ada transaksi penyewaan yang masuk.', // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                  ),
                ),
              )
            else if (queue.isNotEmpty) // Pengecekan kondisi percabangan
              for (int i = 0; i < queue.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // Pengecekan kondisi percabangan
                _AdminVerificationCard(tx: queue[i]), // Eksekusi pernyataan/properti program
              ]
            else // Eksekusi pernyataan/properti program
              for (int i = 0; i < allTxs.take(5).length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterSm), // Pengecekan kondisi percabangan
                _AdminVerificationCard(tx: allTxs[i]), // Eksekusi pernyataan/properti program
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 0, // Eksekusi pernyataan/properti program
        badgeCount: queue.length, // Eksekusi pernyataan/properti program
        onSelect: (idx) => _handleAdminBottomNav(context, 0, idx), // Eksekusi pernyataan/properti program
      ),
    );
  }
}

class _StatusCountTile extends StatelessWidget { // Definisi class _StatusCountTile
  final int count; // Inisialisasi nilai variabel
  final String label; // Inisialisasi nilai variabel
  final Color bg; // Inisialisasi nilai variabel
  final Color fg; // Inisialisasi nilai variabel

  const _StatusCountTile({ // Inisialisasi nilai variabel
    required this.count, // Parameter properti yang diterima oleh class ini
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.bg, // Parameter properti yang diterima oleh class ini
    required this.fg, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: bg, // Pengaturan warna elemen
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
      ),
      child: Column( // Susun widget anak secara vertikal (atas ke bawah)
        children: [ // Daftar widget anak di dalam tata letak ini
          Text( // Tampilkan widget teks di layar
            '$count', // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.headlineMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
              color: fg, // Pengaturan warna elemen
              fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
            ),
          ),
          const SizedBox(height: 2), // Inisialisasi nilai variabel
          Text( // Tampilkan widget teks di layar
            label, // Eksekusi pernyataan/properti program
            maxLines: 1, // Eksekusi pernyataan/properti program
            overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
            style: TaniSewaTextStyles.labelSm.copyWith(color: fg), // Pengaturan gaya huruf, ukuran, dan warna teks
          ),
        ],
      ),
    );
  }
}

class _QuickMasterCard extends StatelessWidget { // Definisi class _QuickMasterCard
  final IconData icon; // Inisialisasi nilai variabel
  final String label; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _QuickMasterCard({ // Inisialisasi nilai variabel
    required this.icon, // Parameter properti yang diterima oleh class ini
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
        side: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
      ),
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
          child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
            children: [ // Daftar widget anak di dalam tata letak ini
              Icon(icon, size: 22, color: TaniSewaColors.primary), // Tampilkan ikon Material di layar
              const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                child: Text(label, style: TaniSewaTextStyles.labelLg), // Tampilkan widget teks di layar
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified Admin Transaction Card with direct "Detail" inspection button + primary action!
