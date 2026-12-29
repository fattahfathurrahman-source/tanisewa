part of 'admin_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Antrean Verifikasi & Foto Kondisi Admin.
// ============================================================================

class VerifikasiFotoScreen extends StatefulWidget { // Definisi class VerifikasiFotoScreen
  const VerifikasiFotoScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<VerifikasiFotoScreen> createState() => _VerifikasiFotoScreenState(); // Eksekusi pernyataan/properti program
}

class _VerifikasiFotoScreenState extends State<VerifikasiFotoScreen> { // Definisi class _VerifikasiFotoScreenState
  String _filter = 'antrean'; // 'antrean' | 'semua' | 'selesai'

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final adminName = state.currentUser?.name ?? 'Admin'; // Inisialisasi nilai adminName
    final queue = state.adminActionQueue; // Inisialisasi nilai queue
    final all = state.transactions; // Inisialisasi nilai all
    final completed = all // Inisialisasi nilai completed
        .where((t) => // Eksekusi pernyataan/properti program
            t.status == TxStatus.dikembalikan || t.status == TxStatus.ditolak) // Eksekusi pernyataan/properti program
        .toList(); // Eksekusi pernyataan/properti program

    final List<RentalTransaction> visible = switch (_filter) { // Inisialisasi nilai visible
      'semua' => all, // Eksekusi pernyataan/properti program
      'selesai' => completed, // Eksekusi pernyataan/properti program
      _ => queue, // Eksekusi pernyataan/properti program
    };

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: 'Verifikasi & Transaksi', // Judul utama yang ditampilkan
        subtitle: '$adminName · Admin', // Judul utama yang ditampilkan
        actions: _buildAdminTopActions(context, state), // Eksekusi pernyataan/properti program
      ),
      body: RefreshIndicator( // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
        onRefresh: state.refreshTransaksi, // Eksekusi pernyataan/properti program
        child: ListView( // Daftar konten yang dapat digulir (scroll)
          physics: const AlwaysScrollableScrollPhysics(), // Eksekusi pernyataan/properti program
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
            vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          ),
          children: [ // Daftar widget anak di dalam tata letak ini
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
              ),
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                      crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
                      children: [ // Daftar widget anak di dalam tata letak ini
                        Text( // Tampilkan widget teks di layar
                          'Antrean Bukti Bayar & Foto Kondisi', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                          ),
                        ),
                        const SizedBox(height: 2), // Inisialisasi nilai variabel
                        Text( // Tampilkan widget teks di layar
                          '${queue.length} Perlu Tindakan · ${all.length} Total', // Eksekusi pernyataan/properti program
                          style: TaniSewaTextStyles.headlineMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                            fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8), // Inisialisasi nilai variabel
                  Icon( // Tampilkan ikon Material di layar
                    Icons.verified_user_outlined, // Eksekusi pernyataan/properti program
                    size: 28, // Eksekusi pernyataan/properti program
                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel

            // Filter tabs so Admin can inspect detail of ANY transaction
            SingleChildScrollView( // Eksekusi pernyataan/properti program
              scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
              child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  ChoiceChip( // Eksekusi pernyataan/properti program
                    label: Text('Perlu Tindakan (${queue.length})'), // Tampilkan widget teks di layar
                    selected: _filter == 'antrean', // Eksekusi pernyataan/properti program
                    selectedColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                      color: _filter == 'antrean' // Pengaturan warna elemen
                          ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                          : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                    ),
                    onSelected: (_) => setState(() => _filter = 'antrean'), // Perbarui state lokal dan gambar ulang tampilan layar
                  ),
                  const SizedBox(width: 8), // Inisialisasi nilai variabel
                  ChoiceChip( // Eksekusi pernyataan/properti program
                    label: Text('Semua Transaksi (${all.length})'), // Tampilkan widget teks di layar
                    selected: _filter == 'semua', // Eksekusi pernyataan/properti program
                    selectedColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                      color: _filter == 'semua' // Pengaturan warna elemen
                          ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                          : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                    ),
                    onSelected: (_) => setState(() => _filter = 'semua'), // Perbarui state lokal dan gambar ulang tampilan layar
                  ),
                  const SizedBox(width: 8), // Inisialisasi nilai variabel
                  ChoiceChip( // Eksekusi pernyataan/properti program
                    label: Text('Selesai (${completed.length})'), // Tampilkan widget teks di layar
                    selected: _filter == 'selesai', // Eksekusi pernyataan/properti program
                    selectedColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                      color: _filter == 'selesai' // Pengaturan warna elemen
                          ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                          : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                    ),
                    onSelected: (_) => setState(() => _filter = 'selesai'), // Perbarui state lokal dan gambar ulang tampilan layar
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel

            if (visible.isEmpty) // Pengecekan kondisi percabangan
              Container( // Wadah pembungkus dengan padding, warna latar, atau border
                padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // Pengaturan jarak isi di dalam elemen
                decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                  color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                  borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
                  border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                ),
                child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                  children: [ // Daftar widget anak di dalam tata letak ini
                    const Icon( // Inisialisasi nilai variabel
                      Icons.task_alt_rounded, // Eksekusi pernyataan/properti program
                      size: 40, // Eksekusi pernyataan/properti program
                      color: TaniSewaColors.success, // Pengaturan warna elemen
                    ),
                    const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      'Tidak ada transaksi pada filter ini', // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.titleMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    ),
                    const SizedBox(height: 4), // Inisialisasi nilai variabel
                    Text( // Tampilkan widget teks di layar
                      'Ketuk tab "Semua Transaksi" untuk melihat riwayat transaksi keseluruhan.', // Eksekusi pernyataan/properti program
                      textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                      style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                        color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                      ),
                    ),
                  ],
                ),
              )
            else // Eksekusi pernyataan/properti program
              for (int i = 0; i < visible.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
                if (i > 0) const SizedBox(height: TaniSewaSpacing.gutterMd), // Pengecekan kondisi percabangan
                _AdminVerificationCard(tx: visible[i]), // Eksekusi pernyataan/properti program
              ],
          ],
        ),
      ),
      bottomBar: TaniSewaAdminBottomNav( // Eksekusi pernyataan/properti program
        currentIndex: 2, // Eksekusi pernyataan/properti program
        badgeCount: queue.length, // Eksekusi pernyataan/properti program
        onSelect: (idx) => _handleAdminBottomNav(context, 2, idx), // Eksekusi pernyataan/properti program
      ),
    );
  }
}

/// Kamera & Ubah Status Bertahap (`/admin/kamera`) -> inserts into `riwayat_kondisi`.
