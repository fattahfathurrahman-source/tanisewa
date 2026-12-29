part of 'riwayat_chat_screens.dart'; // Bagian dari file induknya agar bisa berbagi helper & import

// ============================================================================
// Halaman Chat Konsultasi: percakapan langsung antara Penyewa dan Admin.
// ============================================================================

class ChatAdminScreen extends StatefulWidget { // Definisi class ChatAdminScreen
  const ChatAdminScreen({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  State<ChatAdminScreen> createState() => _ChatAdminScreenState(); // Eksekusi pernyataan/properti program
}

class _ChatAdminScreenState extends State<ChatAdminScreen> { // Definisi class _ChatAdminScreenState
  final TextEditingController _inputCtrl = TextEditingController(); // Inisialisasi nilai _inputCtrl
  final ScrollController _scrollCtrl = ScrollController(); // Inisialisasi nilai _scrollCtrl
  Timer? _pollTimer; // Eksekusi pernyataan/properti program
  bool _prefilled = false; // Eksekusi pernyataan/properti program
  bool _sending = false; // Eksekusi pernyataan/properti program
  int _lastMsgCount = 0; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void initState() { // Dipanggil sekali saat halaman pertama kali dibuka
    super.initState(); // Jalankan inisialisasi bawaan State
    WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
      if (!mounted) return; // Pengecekan kondisi percabangan
      final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
      _refreshChat(); // Eksekusi pernyataan/properti program
      if (state.enableRealtimePolling) { // Pengecekan kondisi percabangan
        _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) { // Eksekusi pernyataan/properti program
          if (mounted) _refreshChat(); // Pengecekan kondisi percabangan
        });
      }
    });
  }

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    if (!_prefilled) { // Pengecekan kondisi percabangan
      final arg = ModalRoute.of(context)?.settings.arguments; // Inisialisasi nilai arg
      if (arg is String && arg.isNotEmpty) { // Pengecekan kondisi percabangan
        _inputCtrl.text = arg; // Eksekusi pernyataan/properti program
      } else if (arg is int && arg > 0) { // Pengecekan kondisi percabangan
        TaniSewaScope.of(context).selectedChatPartnerId = arg; // Eksekusi pernyataan/properti program
      }
      _prefilled = true; // Eksekusi pernyataan/properti program
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _pollTimer?.cancel(); // Eksekusi pernyataan/properti program
    _inputCtrl.dispose(); // Bebaskan memori controller/timer
    _scrollCtrl.dispose(); // Bebaskan memori controller/timer
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  Future<void> _refreshChat({int? partnerId}) async { // Fungsi asynchronous yang mengembalikan Future
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
      await state.loadChat(partnerId: partnerId); // Tunggu proses asynchronous hingga selesai
      if (!mounted) return; // Pengecekan kondisi percabangan
      if (state.messages.length != _lastMsgCount) { // Pengecekan kondisi percabangan
        _lastMsgCount = state.messages.length; // Eksekusi pernyataan/properti program
        WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
          if (_scrollCtrl.hasClients) { // Pengecekan kondisi percabangan
            _scrollCtrl.animateTo( // Eksekusi pernyataan/properti program
              _scrollCtrl.position.maxScrollExtent + 120, // Eksekusi pernyataan/properti program
              duration: const Duration(milliseconds: 220), // Eksekusi pernyataan/properti program
              curve: Curves.easeOut, // Eksekusi pernyataan/properti program
            );
          }
        });
      }
    } catch (_) {} // Tangani error jika proses di dalam try gagal
  }

  Future<void> _send(String text) async { // Fungsi asynchronous yang mengembalikan Future
    final trimmed = text.trim(); // Inisialisasi nilai trimmed
    if (trimmed.isEmpty || _sending) return; // Pengecekan kondisi percabangan
    setState(() => _sending = true); // Perbarui state lokal dan gambar ulang tampilan layar
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      await TaniSewaScope.of(context).sendChatMessage(trimmed); // Tunggu proses asynchronous hingga selesai
      _inputCtrl.clear(); // Eksekusi pernyataan/properti program
      WidgetsBinding.instance.addPostFrameCallback((_) { // Eksekusi pernyataan/properti program
        if (_scrollCtrl.hasClients) { // Pengecekan kondisi percabangan
          _scrollCtrl.animateTo( // Eksekusi pernyataan/properti program
            _scrollCtrl.position.maxScrollExtent + 120, // Eksekusi pernyataan/properti program
            duration: const Duration(milliseconds: 220), // Eksekusi pernyataan/properti program
            curve: Curves.easeOut, // Eksekusi pernyataan/properti program
          );
        }
      });
    } on ApiException catch (e) { // Tangani error jika proses di dalam try gagal
      if (!mounted) return; // Pengecekan kondisi percabangan
      ScaffoldMessenger.of(context).showSnackBar( // Tampilkan notifikasi pesan singkat (SnackBar) di bawah layar
        SnackBar(content: Text(e.message)), // Tampilkan widget teks di layar
      );
    } finally { // Blok yang selalu dijalankan baik sukses maupun gagal
      if (mounted) setState(() => _sending = false); // Pengecekan kondisi percabangan
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final currentUser = state.currentUser; // Inisialisasi nilai currentUser
    final isAdminViewer = currentUser?.role == UserRole.admin; // Inisialisasi nilai isAdminViewer
    final partner = state.activeChatPartner; // Inisialisasi nilai partner
    final threads = state.chatThreads; // Inisialisasi nilai threads
    final messages = state.messages; // Inisialisasi nilai messages
    final unrepliedTotal = state.unrepliedChatCount; // Inisialisasi nilai unrepliedTotal

    return TaniSewaMobileShell( // Kembalikan kerangka tata letak utama aplikasi mobile
      header: TaniSewaTopBar( // Header atas halaman berisi judul dan tombol aksi
        title: isAdminViewer ? 'Chat Konsultasi Penyewa' : 'Chat Admin', // Judul utama yang ditampilkan
        subtitle: isAdminViewer // Judul utama yang ditampilkan
            ? (partner != null // Eksekusi pernyataan/properti program
                ? '${partner.name} · ${partner.email}' // Eksekusi pernyataan/properti program
                : 'Pilih penyewa untuk membalas') // Eksekusi pernyataan/properti program
            : '${partner?.name ?? "Admin TaniSewa"} · Online', // Eksekusi pernyataan/properti program
        subtitleColor: TaniSewaColors.success, // Eksekusi pernyataan/properti program
        onBack: () { // Eksekusi pernyataan/properti program
          if (Navigator.canPop(context)) { // Pengecekan kondisi percabangan
            Navigator.pop(context); // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
          } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
            Navigator.pushReplacementNamed( // Pindah halaman dan ganti halaman saat ini dari riwayat
              context, // Eksekusi pernyataan/properti program
              isAdminViewer ? TaniSewaRoutes.admin : TaniSewaRoutes.katalog, // Eksekusi pernyataan/properti program
            );
          }
        },
        actions: [ // Eksekusi pernyataan/properti program
          if (unrepliedTotal > 0) // Pengecekan kondisi percabangan
            TaniSewaBadge( // Label badge status berwarna
              label: '$unrepliedTotal Belum Dibalas', // Teks label yang ditampilkan pada komponen
              tone: BadgeTone.error, // Eksekusi pernyataan/properti program
            )
          else // Eksekusi pernyataan/properti program
            const TaniSewaBadge( // Inisialisasi nilai variabel
              label: 'Terbalas', // Teks label yang ditampilkan pada komponen
              tone: BadgeTone.success, // Eksekusi pernyataan/properti program
            ),
        ],
      ),
      body: Column( // Susun widget anak secara vertikal (atas ke bawah)
        children: [ // Daftar widget anak di dalam tata letak ini
          // Admin Tenant Switcher Bar with Unreplied Numeric Badge per Penyewa
          if (isAdminViewer && threads.isNotEmpty) // Pengecekan kondisi percabangan
            Container( // Wadah pembungkus dengan padding, warna latar, atau border
              height: 52, // Pengaturan ukuran lebar/tinggi elemen
              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                vertical: 6, // Eksekusi pernyataan/properti program
              ),
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
                border: Border( // Garis tepi pembungkus
                  bottom: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                ),
              ),
              child: ListView.separated( // Daftar konten yang dapat digulir (scroll)
                scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
                itemCount: threads.length, // Eksekusi pernyataan/properti program
                separatorBuilder: (_, _) => const SizedBox(width: 8), // Beri jarak/ukuran spasi tetap antar elemen
                itemBuilder: (_, idx) { // Eksekusi pernyataan/properti program
                  final t = threads[idx]; // Inisialisasi nilai t
                  final active = t.idUser == state.selectedChatPartnerId; // Inisialisasi nilai active
                  final label = t.unrepliedCount > 0 // Inisialisasi nilai label
                      ? '${t.nama} (${t.unrepliedCount})' // Eksekusi pernyataan/properti program
                      : t.nama; // Eksekusi pernyataan/properti program
                  return ChoiceChip( // Kembalikan hasil widget/nilai dari fungsi ini
                    label: Text(label), // Tampilkan widget teks di layar
                    selected: active, // Eksekusi pernyataan/properti program
                    selectedColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
                    backgroundColor: t.unrepliedCount > 0 // Eksekusi pernyataan/properti program
                        ? TaniSewaColors.errorContainer // Eksekusi pernyataan/properti program
                        : TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                      color: active // Pengaturan warna elemen
                          ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                          : (t.unrepliedCount > 0 // Eksekusi pernyataan/properti program
                              ? TaniSewaColors.onErrorContainer // Eksekusi pernyataan/properti program
                              : TaniSewaColors.onSurface), // Eksekusi pernyataan/properti program
                    ),
                    onSelected: (_) => _refreshChat(partnerId: t.idUser), // Eksekusi pernyataan/properti program
                  );
                },
              ),
            ),

          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: messages.isEmpty // Widget anak di dalam pembungkus ini
                ? Center( // Eksekusi pernyataan/properti program
                    child: Padding( // Beri jarak ruang di sekeliling widget anak
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // Pengaturan jarak isi di dalam elemen
                      child: Text( // Tampilkan widget teks di layar
                        'Belum ada pesan percakapan. Tulis pesan di bawah untuk memulai konsultasi.', // Eksekusi pernyataan/properti program
                        textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                        style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                          color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                        ),
                      ),
                    ),
                  )
                : ListView.separated( // Daftar konten yang dapat digulir (scroll)
                    controller: _scrollCtrl, // Hubungkan input dengan controller teks
                    padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                      horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                      vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                    ),
                    itemCount: messages.length, // Eksekusi pernyataan/properti program
                    separatorBuilder: (_, _) => // Eksekusi pernyataan/properti program
                        const SizedBox(height: TaniSewaSpacing.gutterMd), // Inisialisasi nilai variabel
                    itemBuilder: (_, idx) { // Eksekusi pernyataan/properti program
                      final msg = messages[idx]; // Inisialisasi nilai msg
                      final isMine = msg.idPengirim == currentUser?.idUser; // Inisialisasi nilai isMine
                      return _ChatBubble(message: msg, alignRight: isMine); // Kembalikan hasil widget/nilai dari fungsi ini
                    },
                  ),
          ),
        ],
      ),
      bottomBar: Container( // Wadah pembungkus dengan padding, warna latar, atau border
        padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
          horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
          vertical: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
        ),
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
          border: Border( // Garis tepi pembungkus
            top: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
          ),
        ),
        child: Column( // Susun widget anak secara vertikal (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
          children: [ // Daftar widget anak di dalam tata letak ini
            SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
              height: 30, // Pengaturan ukuran lebar/tinggi elemen
              child: ListView( // Daftar konten yang dapat digulir (scroll)
                scrollDirection: Axis.horizontal, // Eksekusi pernyataan/properti program
                children: [ // Daftar widget anak di dalam tata letak ini
                  _QuickReplyChip( // Eksekusi pernyataan/properti program
                    label: isAdminViewer // Teks label yang ditampilkan pada komponen
                        ? 'Unit Siap Dikirim' // Eksekusi pernyataan/properti program
                        : 'Cek Ketersediaan Alat', // Eksekusi pernyataan/properti program
                    onTap: () => _send( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      isAdminViewer // Eksekusi pernyataan/properti program
                          ? 'Unit sudah kami cek kondisinya dan siap diserahterimakan.' // Eksekusi pernyataan/properti program
                          : 'Halo Admin, apakah stok alat untuk minggu ini tersedia?', // Eksekusi pernyataan/properti program
                    ),
                  ),
                  const SizedBox(width: 6), // Inisialisasi nilai variabel
                  _QuickReplyChip( // Eksekusi pernyataan/properti program
                    label: isAdminViewer // Teks label yang ditampilkan pada komponen
                        ? 'Pembayaran Diterima' // Eksekusi pernyataan/properti program
                        : 'Konfirmasi Pembayaran', // Eksekusi pernyataan/properti program
                    onTap: () => _send( // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                      isAdminViewer // Eksekusi pernyataan/properti program
                          ? 'Bukti pembayaran sudah kami verifikasi. Terima kasih!' // Eksekusi pernyataan/properti program
                          : 'Halo Admin, saya sudah mengunggah bukti pembayaran sewa.', // Eksekusi pernyataan/properti program
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
            Row( // Susun widget anak secara horizontal (kiri ke kanan)
              children: [ // Daftar widget anak di dalam tata letak ini
                Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                  child: TextField( // Kolom input teks yang dapat diketik pengguna
                    controller: _inputCtrl, // Hubungkan input dengan controller teks
                    onSubmitted: _send, // Eksekusi pernyataan/properti program
                    style: TaniSewaTextStyles.bodyMd, // Pengaturan gaya huruf, ukuran, dan warna teks
                    decoration: InputDecoration( // Pengaturan tampilan dekorasi/border
                      hintText: isAdminViewer // Eksekusi pernyataan/properti program
                          ? 'Tulis balasan untuk penyewa...' // Eksekusi pernyataan/properti program
                          : 'Tulis pesan untuk admin...', // Eksekusi pernyataan/properti program
                      contentPadding: const EdgeInsets.symmetric( // Eksekusi pernyataan/properti program
                        horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
                        vertical: 10, // Eksekusi pernyataan/properti program
                      ),
                      border: OutlineInputBorder( // Garis tepi pembungkus
                        borderRadius: // Pembulatan sudut kotak
                            BorderRadius.circular(TaniSewaRadius.full), // Eksekusi pernyataan/properti program
                        borderSide: BorderSide( // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                        ),
                      ),
                      enabledBorder: OutlineInputBorder( // Eksekusi pernyataan/properti program
                        borderRadius: // Pembulatan sudut kotak
                            BorderRadius.circular(TaniSewaRadius.full), // Eksekusi pernyataan/properti program
                        borderSide: BorderSide( // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.outlineVariant, // Pengaturan warna elemen
                        ),
                      ),
                      focusedBorder: OutlineInputBorder( // Eksekusi pernyataan/properti program
                        borderRadius: // Pembulatan sudut kotak
                            BorderRadius.circular(TaniSewaRadius.full), // Eksekusi pernyataan/properti program
                        borderSide: BorderSide( // Eksekusi pernyataan/properti program
                          color: TaniSewaColors.primary, // Pengaturan warna elemen
                          width: 1.5, // Pengaturan ukuran lebar/tinggi elemen
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Material( // Eksekusi pernyataan/properti program
                  color: TaniSewaColors.primary, // Pengaturan warna elemen
                  shape: const CircleBorder(), // Eksekusi pernyataan/properti program
                  child: InkWell( // Widget anak di dalam pembungkus ini
                    customBorder: const CircleBorder(), // Eksekusi pernyataan/properti program
                    onTap: _sending ? null : () => _send(_inputCtrl.text), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
                    child: SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                      width: 40, // Pengaturan ukuran lebar/tinggi elemen
                      height: 40, // Pengaturan ukuran lebar/tinggi elemen
                      child: _sending // Widget anak di dalam pembungkus ini
                          ? Padding( // Beri jarak ruang di sekeliling widget anak
                              padding: EdgeInsets.all(11), // Pengaturan jarak isi di dalam elemen
                              child: CircularProgressIndicator( // Widget anak di dalam pembungkus ini
                                strokeWidth: 2, // Eksekusi pernyataan/properti program
                                color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                              ),
                            )
                          : Icon( // Tampilkan ikon Material di layar
                              Icons.send_rounded, // Eksekusi pernyataan/properti program
                              size: 19, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget { // Definisi class _ChatBubble
  final ChatMessage message; // Inisialisasi nilai variabel
  final bool alignRight; // Inisialisasi nilai variabel

  const _ChatBubble({ // Inisialisasi nilai variabel
    required this.message, // Parameter properti yang diterima oleh class ini
    required this.alignRight, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Align( // Kembalikan hasil widget/nilai dari fungsi ini
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft, // Eksekusi pernyataan/properti program
      child: ConstrainedBox( // Widget anak di dalam pembungkus ini
        constraints: const BoxConstraints(maxWidth: 320), // Eksekusi pernyataan/properti program
        child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // Pengaturan jarak isi di dalam elemen
          decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
            color: alignRight // Pengaturan warna elemen
                ? TaniSewaColors.primary // Eksekusi pernyataan/properti program
                : TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
            borderRadius: BorderRadius.circular(TaniSewaRadius.md), // Pembulatan sudut kotak
            border: alignRight // Garis tepi pembungkus
                ? null // Eksekusi pernyataan/properti program
                : Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
          ),
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              if (!alignRight) ...[ // Pengecekan kondisi percabangan
                Text( // Tampilkan widget teks di layar
                  message.senderName, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.primary, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(height: 2), // Inisialisasi nilai variabel
              ],
              Text( // Tampilkan widget teks di layar
                message.text, // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  color: alignRight // Pengaturan warna elemen
                      ? TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
                      : TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
                ),
              ),
              const SizedBox(height: 4), // Inisialisasi nilai variabel
              Align( // Eksekusi pernyataan/properti program
                alignment: Alignment.centerRight, // Eksekusi pernyataan/properti program
                child: Text( // Tampilkan widget teks di layar
                  message.timeLabel, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.monoMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    fontSize: 12, // Eksekusi pernyataan/properti program
                    color: alignRight // Pengaturan warna elemen
                        ? TaniSewaColors.onPrimaryContainer // Eksekusi pernyataan/properti program
                        : TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickReplyChip extends StatelessWidget { // Definisi class _QuickReplyChip
  final String label; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _QuickReplyChip({required this.label, required this.onTap}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
      shape: StadiumBorder( // Eksekusi pernyataan/properti program
        side: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
      ),
      child: InkWell( // Widget anak di dalam pembungkus ini
        customBorder: const StadiumBorder(), // Eksekusi pernyataan/properti program
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
            horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
            vertical: 5, // Eksekusi pernyataan/properti program
          ),
          child: Text(label, style: TaniSewaTextStyles.labelSm), // Tampilkan widget teks di layar
        ),
      ),
    );
  }
}
