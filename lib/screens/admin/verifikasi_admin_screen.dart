part of 'admin_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Antrean Verifikasi & Foto Kondisi Admin.
// ============================================================================

class VerifikasiFotoScreen extends StatefulWidget { // halaman VerifikasiFotoScreen
  const VerifikasiFotoScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<VerifikasiFotoScreen> createState() => _VerifikasiFotoScreenState(); // jalankan perintah ini
}

class _VerifikasiFotoScreenState extends State<VerifikasiFotoScreen> { // pengatur tampilan untuk VerifikasiFotoScreen
  String _filter = 'antrean'; // 'antrean' | 'semua' | 'selesai'

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final adminName = state.currentUser?.name ?? 'Admin'; // siapkan variabel adminName
    final queue = state.adminActionQueue; // siapkan variabel queue
    final all = state.transactions; // siapkan variabel all
    final completed = all // siapkan variabel completed
        .where((t) => // jalankan perintah ini
            t.status == TxStatus.dikembalikan || t.status == TxStatus.ditolak) // jalankan perintah ini
        .toList(); // jalankan perintah ini

    final List<RentalTransaction> visible = switch (_filter) { // siapkan variabel visible
      'semua' => all, // teks yang dikirim atau ditampilkan
      'selesai' => completed, // teks yang dikirim atau ditampilkan
      _ => queue, // jalankan perintah ini
    };

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: 'Verifikasi & Transaksi', // judul utama
        subtitle: '$adminName · Admin', // judul utama
        actions: _buildAdminTopActions(context, state), // isi nilai untuk actions
      ),
      body: RefreshIndicator( // isi nilai untuk body
        color: TaniSewaColors.primary, // atur warna
        onRefresh: state.refreshTransaksi, // isi nilai untuk onRefresh
        child: ListView( // daftar yang bisa digeser naik-turun
          physics: const AlwaysScrollableScrollPhysics(), // isi nilai untuk physics
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
            vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
          ),
          children: [ // isi komponen di dalamnya
            Container( // kotak pembungkus tampilan
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surfaceContainerLow, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
              ),
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: Column( // susun ke bawah (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
                      children: [ // isi komponen di dalamnya
                        Text( // tulisan yang tampil di layar
                          'Antrean Bukti Bayar & Foto Kondisi', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            color: TaniSewaColors.onSurfaceVariant, // atur warna
                          ),
                        ),
                        const SizedBox(height: 2), // siapkan variabel data
                        Text( // tulisan yang tampil di layar
                          '${queue.length} Perlu Tindakan · ${all.length} Total', // teks yang dikirim atau ditampilkan
                          style: TaniSewaTextStyles.headlineMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                            fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8), // siapkan variabel data
                  Icon( // gambar ikon
                    Icons.verified_user_outlined, // jalankan perintah ini
                    size: 28, // isi nilai untuk size
                    color: TaniSewaColors.primary, // atur warna
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data

            // Filter tabs so Admin can inspect detail of ANY transaction
            SingleChildScrollView( // jalankan perintah ini
              scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
              child: Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  ChoiceChip( // jalankan perintah ini
                    label: Text('Perlu Tindakan (${queue.length})'), // tulisan yang tampil di layar
                    selected: _filter == 'antrean', // isi nilai untuk selected
                    selectedColor: TaniSewaColors.primary, // isi nilai untuk selectedColor
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk labelStyle
                      color: _filter == 'antrean' // atur warna
                          ? TaniSewaColors.onPrimary // jalankan perintah ini
                          : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                    ),
                    onSelected: (_) => setState(() => _filter = 'antrean'), // perbarui tampilan layar dengan data baru
                  ),
                  const SizedBox(width: 8), // siapkan variabel data
                  ChoiceChip( // jalankan perintah ini
                    label: Text('Semua Transaksi (${all.length})'), // tulisan yang tampil di layar
                    selected: _filter == 'semua', // isi nilai untuk selected
                    selectedColor: TaniSewaColors.primary, // isi nilai untuk selectedColor
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk labelStyle
                      color: _filter == 'semua' // atur warna
                          ? TaniSewaColors.onPrimary // jalankan perintah ini
                          : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                    ),
                    onSelected: (_) => setState(() => _filter = 'semua'), // perbarui tampilan layar dengan data baru
                  ),
                  const SizedBox(width: 8), // siapkan variabel data
                  ChoiceChip( // jalankan perintah ini
                    label: Text('Selesai (${completed.length})'), // tulisan yang tampil di layar
                    selected: _filter == 'selesai', // isi nilai untuk selected
                    selectedColor: TaniSewaColors.primary, // isi nilai untuk selectedColor
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk labelStyle
                      color: _filter == 'selesai' // atur warna
                          ? TaniSewaColors.onPrimary // jalankan perintah ini
                          : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
                    ),
                    onSelected: (_) => setState(() => _filter = 'selesai'), // perbarui tampilan layar dengan data baru
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data

            if (visible.isEmpty) // cek kalau isiannya masih kosong
              Container( // kotak pembungkus tampilan
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // atur jarak di dalam kotak
                decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                  color: TaniSewaColors.surfaceContainerLowest, // atur warna
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
                  border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
                ),
                child: Column( // susun ke bawah (atas ke bawah)
                  children: [ // isi komponen di dalamnya
                    const Icon( // siapkan variabel data
                      Icons.task_alt_rounded, // jalankan perintah ini
                      size: 40, // isi nilai untuk size
                      color: TaniSewaColors.success, // atur warna
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      'Tidak ada transaksi pada filter ini', // teks yang dikirim atau ditampilkan
                      style: TaniSewaTextStyles.titleMd, // atur bentuk, ukuran, dan warna tulisan
                    ),
                    const SizedBox(height: 4), // siapkan variabel data
                    Text( // tulisan yang tampil di layar
                      'Ketuk tab "Semua Transaksi" untuk melihat riwayat transaksi keseluruhan.', // teks yang dikirim atau ditampilkan
                      textAlign: TextAlign.center, // isi nilai untuk textAlign
                      style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                        color: TaniSewaColors.onSurfaceVariant, // atur warna
                      ),
                    ),
                  ],
                ),
              )
            else // jalankan perintah ini
              for (int i = 0; i < visible.length; i++) ...[ // ulang untuk semua data di daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterMd), // cek kondisi sebelum lanjut
                _AdminVerificationCard(tx: visible[i]), // isi nilai untuk _AdminVerificationCard(tx
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // isi nilai untuk bottomBar
        currentIndex: 2, // isi nilai untuk currentIndex
        badgeCount: queue.length, // isi nilai untuk badgeCount
        onSelect: (idx) => _handleAdminBottomNav(context, 2, idx), // isi nilai untuk onSelect
      ),
    );
  }
}

/// Kamera & Ubah Status Bertahap (`/admin/kamera`) -> inserts into `riwayat_kondisi`.
