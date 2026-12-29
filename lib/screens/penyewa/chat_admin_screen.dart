part of 'riwayat_chat_screens.dart';

// ============================================================================
// Halaman Chat Konsultasi: percakapan langsung antara Penyewa dan Admin.
// ============================================================================

class ChatAdminScreen extends StatefulWidget {
  const ChatAdminScreen({super.key});

  @override
  State<ChatAdminScreen> createState() => _ChatAdminScreenState();
}

class _ChatAdminScreenState extends State<ChatAdminScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  Timer? _pollTimer;
  bool _prefilled = false;
  bool _sending = false;
  int _lastMsgCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = TaniSewaScope.of(context);
      _refreshChat();
      if (state.enableRealtimePolling) {
        _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
          if (mounted) _refreshChat();
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is String && arg.isNotEmpty) {
        _inputCtrl.text = arg;
      } else if (arg is int && arg > 0) {
        TaniSewaScope.of(context).selectedChatPartnerId = arg;
      }
      _prefilled = true;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshChat({int? partnerId}) async {
    try {
      final state = TaniSewaScope.of(context);
      await state.loadChat(partnerId: partnerId);
      if (!mounted) return;
      if (state.messages.length != _lastMsgCount) {
        _lastMsgCount = state.messages.length;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollCtrl.hasClients) {
            _scrollCtrl.animateTo(
              _scrollCtrl.position.maxScrollExtent + 120,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await TaniSewaScope.of(context).sendChatMessage(trimmed);
      _inputCtrl.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final currentUser = state.currentUser;
    final isAdminViewer = currentUser?.role == UserRole.admin;
    final partner = state.activeChatPartner;
    final threads = state.chatThreads;
    final messages = state.messages;
    final unrepliedTotal = state.unrepliedChatCount;

    return TaniSewaMobileShell(
      header: TaniSewaTopBar(
        title: isAdminViewer ? 'Chat Konsultasi Penyewa' : 'Chat Admin',
        subtitle: isAdminViewer
            ? (partner != null
                ? '${partner.name} · ${partner.email}'
                : 'Pilih penyewa untuk membalas')
            : '${partner?.name ?? "Admin TaniSewa"} · Online',
        subtitleColor: TaniSewaColors.success,
        onBack: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacementNamed(
              context,
              isAdminViewer ? TaniSewaRoutes.admin : TaniSewaRoutes.katalog,
            );
          }
        },
        actions: [
          if (unrepliedTotal > 0)
            TaniSewaBadge(
              label: '$unrepliedTotal Belum Dibalas',
              tone: BadgeTone.error,
            )
          else
            const TaniSewaBadge(
              label: 'Terbalas',
              tone: BadgeTone.success,
            ),
        ],
      ),
      body: Column(
        children: [
          // Admin Tenant Switcher Bar with Unreplied Numeric Badge per Penyewa
          if (isAdminViewer && threads.isNotEmpty)
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(
                horizontal: TaniSewaSpacing.pageMargin,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: TaniSewaColors.surfaceContainerLow,
                border: Border(
                  bottom: BorderSide(color: TaniSewaColors.outlineVariant),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: threads.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final t = threads[idx];
                  final active = t.idUser == state.selectedChatPartnerId;
                  final label = t.unrepliedCount > 0
                      ? '${t.nama} (${t.unrepliedCount})'
                      : t.nama;
                  return ChoiceChip(
                    label: Text(label),
                    selected: active,
                    selectedColor: TaniSewaColors.primary,
                    backgroundColor: t.unrepliedCount > 0
                        ? TaniSewaColors.errorContainer
                        : TaniSewaColors.surfaceContainerLowest,
                    labelStyle: TaniSewaTextStyles.labelSm.copyWith(
                      color: active
                          ? TaniSewaColors.onPrimary
                          : (t.unrepliedCount > 0
                              ? TaniSewaColors.onErrorContainer
                              : TaniSewaColors.onSurface),
                    ),
                    onSelected: (_) => _refreshChat(partnerId: t.idUser),
                  );
                },
              ),
            ),

          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(TaniSewaSpacing.gutterXl),
                      child: Text(
                        'Belum ada pesan percakapan. Tulis pesan di bawah untuk memulai konsultasi.',
                        textAlign: TextAlign.center,
                        style: TaniSewaTextStyles.bodyMd.copyWith(
                          color: TaniSewaColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                      horizontal: TaniSewaSpacing.pageMargin,
                      vertical: TaniSewaSpacing.gutterMd,
                    ),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: TaniSewaSpacing.gutterMd),
                    itemBuilder: (_, idx) {
                      final msg = messages[idx];
                      final isMine = msg.idPengirim == currentUser?.idUser;
                      return _ChatBubble(message: msg, alignRight: isMine);
                    },
                  ),
          ),
        ],
      ),
      bottomBar: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.pageMargin,
          vertical: TaniSewaSpacing.gutterSm,
        ),
        decoration: BoxDecoration(
          color: TaniSewaColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(color: TaniSewaColors.outlineVariant),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 30,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _QuickReplyChip(
                    label: isAdminViewer
                        ? 'Unit Siap Dikirim'
                        : 'Cek Ketersediaan Alat',
                    onTap: () => _send(
                      isAdminViewer
                          ? 'Unit sudah kami cek kondisinya dan siap diserahterimakan.'
                          : 'Halo Admin, apakah stok alat untuk minggu ini tersedia?',
                    ),
                  ),
                  const SizedBox(width: 6),
                  _QuickReplyChip(
                    label: isAdminViewer
                        ? 'Pembayaran Diterima'
                        : 'Konfirmasi Pembayaran',
                    onTap: () => _send(
                      isAdminViewer
                          ? 'Bukti pembayaran sudah kami verifikasi. Terima kasih!'
                          : 'Halo Admin, saya sudah mengunggah bukti pembayaran sewa.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TaniSewaSpacing.gutterSm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    onSubmitted: _send,
                    style: TaniSewaTextStyles.bodyMd,
                    decoration: InputDecoration(
                      hintText: isAdminViewer
                          ? 'Tulis balasan untuk penyewa...'
                          : 'Tulis pesan untuk admin...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.gutterMd,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.outlineVariant,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(TaniSewaRadius.full),
                        borderSide: BorderSide(
                          color: TaniSewaColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: TaniSewaSpacing.gutterSm),
                Material(
                  color: TaniSewaColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _sending ? null : () => _send(_inputCtrl.text),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: _sending
                          ? Padding(
                              padding: EdgeInsets.all(11),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: TaniSewaColors.onPrimary,
                              ),
                            )
                          : Icon(
                              Icons.send_rounded,
                              size: 19,
                              color: TaniSewaColors.onPrimary,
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

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool alignRight;

  const _ChatBubble({
    required this.message,
    required this.alignRight,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterMd),
          decoration: BoxDecoration(
            color: alignRight
                ? TaniSewaColors.primary
                : TaniSewaColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(TaniSewaRadius.md),
            border: alignRight
                ? null
                : Border.all(color: TaniSewaColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!alignRight) ...[
                Text(
                  message.senderName,
                  style: TaniSewaTextStyles.labelSm.copyWith(
                    color: TaniSewaColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                message.text,
                style: TaniSewaTextStyles.bodyMd.copyWith(
                  color: alignRight
                      ? TaniSewaColors.onPrimary
                      : TaniSewaColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  message.timeLabel,
                  style: TaniSewaTextStyles.monoMd.copyWith(
                    fontSize: 12,
                    color: alignRight
                        ? TaniSewaColors.onPrimaryContainer
                        : TaniSewaColors.onSurfaceVariant,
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

class _QuickReplyChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickReplyChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TaniSewaColors.surfaceContainerLow,
      shape: StadiumBorder(
        side: BorderSide(color: TaniSewaColors.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TaniSewaSpacing.gutterMd,
            vertical: 5,
          ),
          child: Text(label, style: TaniSewaTextStyles.labelSm),
        ),
      ),
    );
  }
}
