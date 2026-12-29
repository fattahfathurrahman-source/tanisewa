part of 'riwayat_chat_screens.dart'; // sambungkan ke file induknya

// ============================================================================
// Halaman Chat Konsultasi: percakapan langsung antara Penyewa dan Admin.
// ============================================================================

class ChatAdminScreen extends StatefulWidget { // halaman ChatAdminScreen
  const ChatAdminScreen({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  State<ChatAdminScreen> createState() => _ChatAdminScreenState(); // jalankan perintah ini
}

class _ChatAdminScreenState extends State<ChatAdminScreen> { // pengatur tampilan untuk ChatAdminScreen
  final TextEditingController _inputCtrl = TextEditingController(); // siapkan variabel _inputCtrl
  final ScrollController _scrollCtrl = ScrollController(); // siapkan variabel _scrollCtrl
  Timer? _pollTimer; // jalankan perintah ini
  bool _prefilled = false; // jalankan perintah ini
  bool _sending = false; // jalankan perintah ini
  int _lastMsgCount = 0; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void initState() { // jalan otomatis pas halaman baru dibuka
    super.initState(); // jalankan persiapan awal halaman
    WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
      _refreshChat(); // jalankan perintah ini
      if (state.enableRealtimePolling) { // cek kondisi sebelum lanjut
        _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) { // isi nilai untuk _pollTimer = Timer.periodic(const Duration(seconds
          if (mounted) _refreshChat(); // cek kondisi sebelum lanjut
        });
      }
    });
  }

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    if (!_prefilled) { // cek kondisi sebelum lanjut
      final arg = ModalRoute.of(context)?.settings.arguments; // siapkan variabel arg
      if (arg is String && arg.isNotEmpty) { // cek kondisi sebelum lanjut
        _inputCtrl.text = arg; // jalankan perintah ini
      } else if (arg is int && arg > 0) { // cek kondisi sebelum lanjut
        TaniSewaScope.of(context).selectedChatPartnerId = arg; // jalankan perintah ini
      }
      _prefilled = true; // jalankan perintah ini
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _pollTimer?.cancel(); // jalankan perintah ini
    _inputCtrl.dispose(); // hapus controller supaya memori gak penuh
    _scrollCtrl.dispose(); // hapus controller supaya memori gak penuh
    super.dispose(); // jalankan pembersihan halaman
  }

  Future<void> _refreshChat({int? partnerId}) async { // proses yang menunggu hasil dari server atau perangkat
    try { // coba jalankan proses berikut
      final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
      await state.loadChat(partnerId: partnerId); // tunggu sampai prosesnya selesai
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      if (state.messages.length != _lastMsgCount) { // cek kondisi sebelum lanjut
        _lastMsgCount = state.messages.length; // jalankan perintah ini
        WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
          if (_scrollCtrl.hasClients) { // cek kondisi sebelum lanjut
            _scrollCtrl.animateTo( // jalankan perintah ini
              _scrollCtrl.position.maxScrollExtent + 120, // jalankan perintah ini
              duration: const Duration(milliseconds: 220), // isi nilai untuk duration
              curve: Curves.easeOut, // isi nilai untuk curve
            );
          }
        });
      }
    } catch (_) {} // tangkap pesan gagalnya kalau error
  }

  Future<void> _send(String text) async { // proses yang menunggu hasil dari server atau perangkat
    final trimmed = text.trim(); // siapkan variabel trimmed
    if (trimmed.isEmpty || _sending) return; // cek kalau isiannya masih kosong
    setState(() => _sending = true); // perbarui tampilan layar dengan data baru
    try { // coba jalankan proses berikut
      await TaniSewaScope.of(context).sendChatMessage(trimmed); // tunggu sampai prosesnya selesai
      _inputCtrl.clear(); // jalankan perintah ini
      WidgetsBinding.instance.addPostFrameCallback((_) { // jalankan perintah ini
        if (_scrollCtrl.hasClients) { // cek kondisi sebelum lanjut
          _scrollCtrl.animateTo( // jalankan perintah ini
            _scrollCtrl.position.maxScrollExtent + 120, // jalankan perintah ini
            duration: const Duration(milliseconds: 220), // isi nilai untuk duration
            curve: Curves.easeOut, // isi nilai untuk curve
          );
        }
      });
    } on ApiException catch (e) { // tangkap pesan gagalnya kalau error
      if (!mounted) return; // pastikan halaman masih terbuka sebelum lanjut
      ScaffoldMessenger.of(context).showSnackBar( // munculkan pesan info singkat di bawah layar
        SnackBar(content: Text(e.message)), // tulisan yang tampil di layar
      );
    } finally { // tetap jalankan bagian ini setelah selesai
      if (mounted) setState(() => _sending = false); // cek kondisi sebelum lanjut
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final currentUser = state.currentUser; // siapkan variabel currentUser
    final isAdminViewer = currentUser?.role == UserRole.admin; // siapkan variabel isAdminViewer
    final partner = state.activeChatPartner; // siapkan variabel partner
    final threads = state.chatThreads; // siapkan variabel threads
    final messages = state.messages; // siapkan variabel messages
    final unrepliedTotal = state.unrepliedChatCount; // siapkan variabel unrepliedTotal

    return TaniSewaMobileShell( // tampilkan kerangka layar utama aplikasi
      header: TaniSewaTopBar( // bagian kepala halaman (judul & tombol atas)
        title: isAdminViewer ? 'Chat Konsultasi Penyewa' : 'Chat Admin', // judul utama
        subtitle: isAdminViewer // judul utama
            ? (partner != null // jalankan perintah ini
                ? '${partner.name} · ${partner.email}' // jalankan perintah ini
                : 'Pilih penyewa untuk membalas') // isi nilai untuk 
            : '${partner?.name ?? "Admin TaniSewa"} · Online', // isi nilai untuk 
        subtitleColor: TaniSewaColors.success, // isi nilai untuk subtitleColor
        onBack: () { // isi nilai untuk onBack
          if (Navigator.canPop(context)) { // cek kondisi sebelum lanjut
            Navigator.pop(context); // tutup halaman ini dan kembali
          } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
            Navigator.pushReplacementNamed( // pindah ke halaman baru dan tutup halaman ini
              context, // jalankan perintah ini
              isAdminViewer ? TaniSewaRoutes.admin : TaniSewaRoutes.katalog, // isi nilai untuk isAdminViewer ? TaniSewaRoutes.admin
            );
          }
        },
        actions: [ // isi nilai untuk actions
          if (unrepliedTotal > 0) // cek kondisi sebelum lanjut
            TaniSewaBadge( // label kecil penanda status
              label: '$unrepliedTotal Belum Dibalas', // tulisan pada tombol/label
              tone: BadgeTone.error, // isi nilai untuk tone
            )
          else // jalankan perintah ini
            const TaniSewaBadge( // siapkan variabel data
              label: 'Terbalas', // tulisan pada tombol/label
              tone: BadgeTone.success, // isi nilai untuk tone
            ),
        ],
      ),
      body: Column( // susun ke bawah (atas ke bawah)
        children: [ // isi komponen di dalamnya
          // Admin Tenant Switcher Bar with Unreplied Numeric Badge per Penyewa
          if (isAdminViewer && threads.isNotEmpty) // cek apakah yang masuk itu admin
            Container( // kotak pembungkus tampilan
              height: 52, // atur ukuran lebar atau tinggi
              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                vertical: 6, // isi nilai untuk vertical
              ),
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surfaceContainerLow, // atur warna
                border: Border( // garis pinggir kotak
                  bottom: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
                ),
              ),
              child: ListView.separated( // daftar yang bisa digeser naik-turun
                scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
                itemCount: threads.length, // isi nilai untuk itemCount
                separatorBuilder: (_, _) => const SizedBox(width: 8), // kasih jarak spasi antar elemen
                itemBuilder: (_, idx) { // isi nilai untuk itemBuilder
                  final t = threads[idx]; // siapkan variabel t
                  final active = t.idUser == state.selectedChatPartnerId; // siapkan variabel active
                  final label = t.unrepliedCount > 0 // siapkan variabel label
                      ? '${t.nama} (${t.unrepliedCount})' // jalankan perintah ini
                      : t.nama; // jalankan perintah ini
                  return ChoiceChip( // kirim hasil baliknya
                    label: Text(label), // tulisan yang tampil di layar
                    selected: active, // isi nilai untuk selected
                    selectedColor: TaniSewaColors.primary, // isi nilai untuk selectedColor
                    backgroundColor: t.unrepliedCount > 0 // isi nilai untuk backgroundColor
                        ? TaniSewaColors.errorContainer // jalankan perintah ini
                        : TaniSewaColors.surfaceContainerLowest, // isi nilai untuk 
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk labelStyle
                      color: active // atur warna
                          ? TaniSewaColors.onPrimary // jalankan perintah ini
                          : (t.unrepliedCount > 0 // isi nilai untuk 
                              ? TaniSewaColors.onErrorContainer // jalankan perintah ini
                              : TaniSewaColors.onSurface), // isi nilai untuk 
                    ),
                    onSelected: (_) => _refreshChat(partnerId: t.idUser), // isi nilai untuk onSelected
                  );
                },
              ),
            ),

          Expanded( // isi sisa ruang yang masih kosong
            child: messages.isEmpty // komponen tunggal di dalamnya
                ? Center( // jalankan perintah ini
                    child: Padding( // beri jarak di sekeliling isi
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl), // atur jarak di dalam kotak
                      child: Text( // tulisan yang tampil di layar
                        'Belum ada pesan percakapan. Tulis pesan di bawah untuk memulai konsultasi.', // teks yang dikirim atau ditampilkan
                        textAlign: TextAlign.center, // isi nilai untuk textAlign
                        style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                          color: TaniSewaColors.onSurfaceVariant, // atur warna
                        ),
                      ),
                    ),
                  )
                : ListView.separated( // daftar yang bisa digeser naik-turun
                    controller: _scrollCtrl, // sambungkan kotak ketik ke penampung teks
                    padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                      horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                      vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
                    ),
                    itemCount: messages.length, // isi nilai untuk itemCount
                    separatorBuilder: (_, _) => // isi nilai untuk separatorBuilder
                        const SizedBox(height: TaniSewaSpacing.gutterMd), // siapkan variabel data
                    itemBuilder: (_, idx) { // isi nilai untuk itemBuilder
                      final msg = messages[idx]; // siapkan variabel msg
                      final isMine = msg.idPengirim == currentUser?.idUser; // siapkan variabel isMine
                      return _ChatBubble(message: msg, alignRight: isMine); // kirim hasil baliknya
                    },
                  ),
          ),
        ],
      ),
      bottomBar: Container( // kotak pembungkus tampilan
        padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
          horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
          vertical: TaniSewaSpacing.gutterSm, // isi nilai untuk vertical
        ),
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          color: TaniSewaColors.surfaceContainerLowest, // atur warna
          border: Border( // garis pinggir kotak
            top: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
          ),
        ),
        child: Column( // susun ke bawah (atas ke bawah)
          mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
          children: [ // isi komponen di dalamnya
            SizedBox( // kasih jarak spasi antar elemen
              height: 30, // atur ukuran lebar atau tinggi
              child: ListView( // daftar yang bisa digeser naik-turun
                scrollDirection: Axis.horizontal, // isi nilai untuk scrollDirection
                children: [ // isi komponen di dalamnya
                  _QuickReplyChip( // jalankan perintah ini
                    label: isAdminViewer // tulisan pada tombol/label
                        ? 'Unit Siap Dikirim' // jalankan perintah ini
                        : 'Cek Ketersediaan Alat', // isi nilai untuk 
                    onTap: () => _send( // aksi saat tombol ditekan atau diubah
                      isAdminViewer // jalankan perintah ini
                          ? 'Unit sudah kami cek kondisinya dan siap diserahterimakan.' // jalankan perintah ini
                          : 'Halo Admin, apakah stok alat untuk minggu ini tersedia?', // isi nilai untuk 
                    ),
                  ),
                  const SizedBox(width: 6), // siapkan variabel data
                  _QuickReplyChip( // jalankan perintah ini
                    label: isAdminViewer // tulisan pada tombol/label
                        ? 'Pembayaran Diterima' // jalankan perintah ini
                        : 'Konfirmasi Pembayaran', // isi nilai untuk 
                    onTap: () => _send( // aksi saat tombol ditekan atau diubah
                      isAdminViewer // jalankan perintah ini
                          ? 'Bukti pembayaran sudah kami verifikasi. Terima kasih!' // jalankan perintah ini
                          : 'Halo Admin, saya sudah mengunggah bukti pembayaran sewa.', // isi nilai untuk 
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
            Row( // susun ke samping (kiri ke kanan)
              children: [ // isi komponen di dalamnya
                Expanded( // isi sisa ruang yang masih kosong
                  child: TextField( // kotak ketik isian user
                    controller: _inputCtrl, // sambungkan kotak ketik ke penampung teks
                    onSubmitted: _send, // isi nilai untuk onSubmitted
                    style: TaniSewaTextStyles.bodyMd, // atur bentuk, ukuran, dan warna tulisan
                    decoration: InputDecoration( // atur hiasan dan garis pinggir kotak
                      hintText: isAdminViewer // isi nilai untuk hintText
                          ? 'Tulis balasan untuk penyewa...' // jalankan perintah ini
                          : 'Tulis pesan untuk admin...', // isi nilai untuk 
                      contentPadding: const EdgeInsets.symmetric( // isi nilai untuk contentPadding
                        horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
                        vertical: 10, // isi nilai untuk vertical
                      ),
                      border: OutlineInputBorder( // garis pinggir kotak
                        borderRadius: // bikin sudut kotak agak melengkung
                            BorderRadius.circular(TaniSewaRadius.full), // jalankan perintah ini
                        borderSide: BorderSide( // isi nilai untuk borderSide
                          color: TaniSewaColors.outlineVariant, // atur warna
                        ),
                      ),
                      enabledBorder: OutlineInputBorder( // isi nilai untuk enabledBorder
                        borderRadius: // bikin sudut kotak agak melengkung
                            BorderRadius.circular(TaniSewaRadius.full), // jalankan perintah ini
                        borderSide: BorderSide( // isi nilai untuk borderSide
                          color: TaniSewaColors.outlineVariant, // atur warna
                        ),
                      ),
                      focusedBorder: OutlineInputBorder( // isi nilai untuk focusedBorder
                        borderRadius: // bikin sudut kotak agak melengkung
                            BorderRadius.circular(TaniSewaRadius.full), // jalankan perintah ini
                        borderSide: BorderSide( // isi nilai untuk borderSide
                          color: TaniSewaColors.primary, // atur warna
                          width: 1.5, // atur ukuran lebar atau tinggi
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Material( // jalankan perintah ini
                  color: TaniSewaColors.primary, // atur warna
                  shape: const CircleBorder(), // isi nilai untuk shape
                  child: InkWell( // komponen tunggal di dalamnya
                    customBorder: const CircleBorder(), // isi nilai untuk customBorder
                    onTap: _sending ? null : () => _send(_inputCtrl.text), // aksi saat tombol ditekan atau diubah
                    child: SizedBox( // kasih jarak spasi antar elemen
                      width: 40, // atur ukuran lebar atau tinggi
                      height: 40, // atur ukuran lebar atau tinggi
                      child: _sending // komponen tunggal di dalamnya
                          ? Padding( // beri jarak di sekeliling isi
                              padding: EdgeInsets.all(11), // atur jarak di dalam kotak
                              child: CircularProgressIndicator( // komponen tunggal di dalamnya
                                strokeWidth: 2, // isi nilai untuk strokeWidth
                                color: TaniSewaColors.onPrimary, // atur warna
                              ),
                            )
                          : Icon( // gambar ikon
                              Icons.send_rounded, // jalankan perintah ini
                              size: 19, // isi nilai untuk size
                              color: TaniSewaColors.onPrimary, // atur warna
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

class _ChatBubble extends StatelessWidget { // cetakan data _ChatBubble
  final ChatMessage message; // siapkan variabel data
  final bool alignRight; // siapkan variabel data

  const _ChatBubble({ // siapkan variabel data
    required this.message, // data wajib yang diterima bagian ini
    required this.alignRight, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Align( // kirim hasil baliknya
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft, // isi nilai untuk alignment
      child: ConstrainedBox( // komponen tunggal di dalamnya
        constraints: const BoxConstraints(maxWidth: 320), // isi nilai untuk constraints
        child: Container( // kotak pembungkus tampilan
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd), // atur jarak di dalam kotak
          decoration: BoxDecoration( // pengaturan warna dan sudut kotak
            color: alignRight // atur warna
                ? TaniSewaColors.primary // jalankan perintah ini
                : TaniSewaColors.surfaceContainerLowest, // isi nilai untuk 
            borderRadius: BorderRadius.circular(TaniSewaRadius.md), // bikin sudut kotak agak melengkung
            border: alignRight // garis pinggir kotak
                ? null // jalankan perintah ini
                : Border.all(color: TaniSewaColors.outlineVariant), // atur warna
          ),
          child: Column( // susun ke bawah (atas ke bawah)
            crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              if (!alignRight) ...[ // cek kondisi sebelum lanjut
                Text( // tulisan yang tampil di layar
                  message.senderName, // jalankan perintah ini
                  style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.primary, // atur warna
                  ),
                ),
                const SizedBox(height: 2), // siapkan variabel data
              ],
              Text( // tulisan yang tampil di layar
                message.text, // jalankan perintah ini
                style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  color: alignRight // atur warna
                      ? TaniSewaColors.onPrimary // jalankan perintah ini
                      : TaniSewaColors.onSurface, // isi nilai untuk 
                ),
              ),
              const SizedBox(height: 4), // siapkan variabel data
              Align( // jalankan perintah ini
                alignment: Alignment.centerRight, // isi nilai untuk alignment
                child: Text( // tulisan yang tampil di layar
                  message.timeLabel, // jalankan perintah ini
                  style: TaniSewaTextStyles.monoMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    fontSize: 12, // isi nilai untuk fontSize
                    color: alignRight // atur warna
                        ? TaniSewaColors.onPrimaryContainer // jalankan perintah ini
                        : TaniSewaColors.onSurfaceVariant, // isi nilai untuk 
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

class _QuickReplyChip extends StatelessWidget { // cetakan data _QuickReplyChip
  final String label; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _QuickReplyChip({required this.label, required this.onTap}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Material( // kirim hasil baliknya
      color: TaniSewaColors.surfaceContainerLow, // atur warna
      shape: StadiumBorder( // isi nilai untuk shape
        side: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
      ),
      child: InkWell( // komponen tunggal di dalamnya
        customBorder: const StadiumBorder(), // isi nilai untuk customBorder
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
            horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
            vertical: 5, // isi nilai untuk vertical
          ),
          child: Text(label, style: TaniSewaTextStyles.labelSm), // tulisan yang tampil di layar
        ),
      ),
    );
  }
}
