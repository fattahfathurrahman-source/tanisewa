import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tanisewa_models.dart';
import '../routes/tanisewa_routes.dart';
import '../services/photo_picker.dart';
import '../services/tanisewa_api.dart';
import '../state/tanisewa_state.dart';
import '../theme/tanisewa_theme.dart';

/// Responsive mobile viewport shell (`430px` centered frame on desktop/web,
/// full-bleed native screen on mobile devices).
class TaniSewaMobileShell extends StatefulWidget {
  final Widget? header;
  final Widget body;
  final Widget? bottomBar;
  final bool centerVertically;

  const TaniSewaMobileShell({
    super.key,
    this.header,
    required this.body,
    this.bottomBar,
    this.centerVertically = false,
  });

  @override
  State<TaniSewaMobileShell> createState() => _TaniSewaMobileShellState();
}

class _TaniSewaMobileShellState extends State<TaniSewaMobileShell> {
  String? _liveBannerText;
  Timer? _bannerTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>();
    final pending = scope?.notifier?.consumeNotification();
    if (pending != null) {
      _bannerTimer?.cancel();
      _liveBannerText = pending;
      _bannerTimer = Timer(const Duration(seconds: 4), () {
        if (mounted && _liveBannerText == pending) {
          setState(() => _liveBannerText = null);
        }
      });
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TaniSewaColors.surfaceDim,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 500;
          final content = ColoredBox(
            color: TaniSewaColors.surface,
            child: SafeArea(
              child: Column(
                children: [
                  ?widget.header,
                  if (_liveBannerText != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: TaniSewaSpacing.pageMargin,
                        vertical: 8,
                      ),
                      color: TaniSewaColors.tertiaryContainer,
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            size: 18,
                            color: TaniSewaColors.onTertiaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _liveBannerText!,
                              style: TaniSewaTextStyles.labelSm.copyWith(
                                color: TaniSewaColors.onTertiaryContainer,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _liveBannerText = null),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: TaniSewaColors.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: widget.centerVertically
                        ? Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TaniSewaSpacing.pageMargin,
                                vertical: TaniSewaSpacing.gutterXl,
                              ),
                              child: widget.body,
                            ),
                          )
                        : widget.body,
                  ),
                  ?widget.bottomBar,
                ],
              ),
            ),
          );

          if (!isWide) return content;

          return Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 430),
              decoration: BoxDecoration(
                color: TaniSewaColors.surface,
                border: Border.symmetric(
                  vertical: BorderSide(color: TaniSewaColors.outlineVariant),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: content,
            ),
          );
        },
      ),
    );
  }
}

/// Brand logo matching the Stitch leaf vector + `TaniSewa` display title.
class TaniSewaBrandLogo extends StatelessWidget {
  const TaniSewaBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: TaniSewaColors.primary,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: TaniSewaColors.primary.withValues(alpha: 0.18),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(24, 24),
            painter: _LeafLogoPainter(),
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm),
        Text(
          'TaniSewa',
          style: TaniSewaTextStyles.displayLgMobile,
        ),
      ],
    );
  }
}

class _LeafLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = TaniSewaColors.onPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final sx = size.width / 24.0;
    final sy = size.height / 24.0;

    final leaf = Path()
      ..moveTo(11 * sx, 20 * sy)
      ..cubicTo(6.5 * sx, 20 * sy, 4 * sx, 16.5 * sy, 4 * sx, 12.5 * sy)
      ..cubicTo(4 * sx, 8.8 * sy, 6.5 * sx, 6.7 * sy, 9.8 * sx, 6.1 * sy)
      ..cubicTo(15.5 * sx, 5 * sy, 17 * sx, 4.48 * sy, 19 * sx, 2 * sy)
      ..cubicTo(20 * sx, 4 * sy, 21 * sx, 6.18 * sy, 21 * sx, 10 * sy)
      ..cubicTo(21 * sx, 15.5 * sy, 16.22 * sx, 20 * sy, 11 * sx, 20 * sy);

    final stem = Path()
      ..moveTo(2 * sx, 21 * sy)
      ..cubicTo(2 * sx, 18 * sy, 3.85 * sx, 15.64 * sy, 7.08 * sx, 15 * sy)
      ..cubicTo(9.5 * sx, 14.52 * sy, 12 * sx, 13 * sy, 13 * sx, 12 * sy);

    canvas.drawPath(leaf, paint);
    canvas.drawPath(stem, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// CORS-proof, memory-cached real photo renderer.
/// - Matches known master product photos directly to bundled `assets/images/` for instant display.
/// - Fetches dynamic XAMPP uploads (`uploads/bukti_bayar/...`, `uploads/kondisi/...`, `uploads/master/alat_...`)
///   via `media.php` bytes into an in-memory cache so real-time 2.5s polling never flickers.
/// - Uses real category photograph fallback if a custom product was saved without an image.
class TaniSewaSmartImage extends StatefulWidget {
  final String source;
  final String? fallbackCategory;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final bool showBorder;

  const TaniSewaSmartImage({
    super.key,
    required this.source,
    this.fallbackCategory,
    this.width,
    this.height,
    this.borderRadius = 0,
    this.fit = BoxFit.cover,
    this.showBorder = false,
  });

  static final Map<String, Uint8List> _byteCache = {};

  static String categoryFallbackAsset(String? category) {
    final lower = (category ?? '').toLowerCase();
    if (lower.contains('irigasi')) return TaniSewaAssets.pompaAir;
    if (lower.contains('panen')) return TaniSewaAssets.perontokPadi;
    if (lower.contains('perawatan')) return TaniSewaAssets.sprayer;
    return TaniSewaAssets.traktor;
  }

  @override
  State<TaniSewaSmartImage> createState() => _TaniSewaSmartImageState();
}

class _TaniSewaSmartImageState extends State<TaniSewaSmartImage> {
  Uint8List? _networkBytes;
  bool _loadingNetwork = false;
  String? _loadedUrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureLoaded();
  }

  @override
  void didUpdateWidget(covariant TaniSewaSmartImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _ensureLoaded();
    }
  }

  Uint8List? _decodeDataUri(String uri) {
    final comma = uri.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(uri.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  void _ensureLoaded() {
    final raw = widget.source.trim();
    if (raw.isEmpty ||
        raw.startsWith('data:image') ||
        raw.startsWith('assets/') ||
        TaniSewaAssets.matchBundledAsset(raw) != null) {
      return;
    }

    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>();
    final TaniSewaApiClient? api = scope?.notifier?.api;
    final resolvedUrl = api != null ? api.resolveMediaUrl(raw) : raw;
    if (resolvedUrl.isEmpty || !resolvedUrl.startsWith('http')) return;

    final cached = TaniSewaSmartImage._byteCache[resolvedUrl];
    if (cached != null) {
      if (_networkBytes != cached || _loadedUrl != resolvedUrl) {
        setState(() {
          _networkBytes = cached;
          _loadedUrl = resolvedUrl;
          _loadingNetwork = false;
        });
      }
      return;
    }

    if (_loadingNetwork && _loadedUrl == resolvedUrl) return;
    _loadedUrl = resolvedUrl;
    _loadingNetwork = true;

    final client = api ?? TaniSewaApiClient();
    client.fetchImageBytes(resolvedUrl).then((bytes) {
      if (!mounted || _loadedUrl != resolvedUrl) return;
      if (bytes != null && bytes.isNotEmpty) {
        TaniSewaSmartImage._byteCache[resolvedUrl] = bytes;
      }
      setState(() {
        _networkBytes = bytes;
        _loadingNetwork = false;
      });
    });
  }

  Widget _buildRealFallback() {
    final fallbackAsset =
        TaniSewaSmartImage.categoryFallbackAsset(widget.fallbackCategory);
    return Image.asset(
      fallbackAsset,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      gaplessPlayback: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final raw = widget.source.trim();
    final matchedBundled = TaniSewaAssets.matchBundledAsset(raw);

    Widget img;
    if (matchedBundled != null) {
      img = Image.asset(
        matchedBundled,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildRealFallback(),
      );
    } else if (raw.startsWith('assets/')) {
      img = Image.asset(
        raw,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildRealFallback(),
      );
    } else if (raw.startsWith('data:image')) {
      final bytes = _decodeDataUri(raw);
      img = bytes != null
          ? Image.memory(
              bytes,
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _buildRealFallback(),
            )
          : _buildRealFallback();
    } else if (_networkBytes != null) {
      img = Image.memory(
        _networkBytes!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildRealFallback(),
      );
    } else if (_loadingNetwork) {
      img = Container(
        width: widget.width,
        height: widget.height,
        color: TaniSewaColors.surfaceContainerLow,
        alignment: Alignment.center,
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: TaniSewaColors.primary,
          ),
        ),
      );
    } else {
      img = _buildRealFallback();
    }

    Widget clipped = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: img,
    );

    if (widget.showBorder) {
      clipped = Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: TaniSewaColors.outlineVariant),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            widget.borderRadius > 1 ? widget.borderRadius - 1 : 0,
          ),
          child: img,
        ),
      );
    }

    return clipped;
  }
}

class TaniSewaCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? iconColor;
  final int badgeCount;

  const TaniSewaCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = iconColor ?? TaniSewaColors.onSurface;
    final button = Tooltip(
      message: tooltip,
      child: Material(
        color: TaniSewaColors.surfaceContainerLow,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: effectiveColor),
          ),
        ),
      ),
    );

    if (badgeCount <= 0) return button;

    final badgeText = badgeCount > 99 ? '99+' : '$badgeCount';
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -2,
          right: -2,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: TaniSewaColors.error,
                borderRadius: BorderRadius.circular(TaniSewaRadius.full),
                border: Border.all(
                  color: TaniSewaColors.surfaceContainerLowest,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeText,
                style: TaniSewaTextStyles.labelSm.copyWith(
                  fontSize: 10,
                  height: 1.1,
                  color: TaniSewaColors.onError,
                  fontFeatures: TaniSewaTextStyles.tabular,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Topbar Chat button with live unreplied incoming message counter badge (`1`, `2`, ...).
/// Automatically hides the numeric badge once the user replies to the incoming chat!
class TaniSewaChatIconButton extends StatelessWidget {
  final String? tooltip;
  final Object? routeArguments;

  const TaniSewaChatIconButton({
    super.key,
    this.tooltip,
    this.routeArguments,
  });

  @override
  Widget build(BuildContext context) {
    final state = TaniSewaScope.of(context);
    final unreplied = state.unrepliedChatCount;
    final defaultTip = state.currentUser?.role == UserRole.admin
        ? 'Chat Konsultasi Penyewa'
        : 'Chat Admin';

    return TaniSewaCircleIconButton(
      icon: unreplied > 0 ? Icons.mark_chat_unread_rounded : Icons.chat_outlined,
      tooltip: unreplied > 0
          ? '${tooltip ?? defaultTip} ($unreplied belum dibalas)'
          : (tooltip ?? defaultTip),
      iconColor: TaniSewaColors.primary,
      badgeCount: unreplied,
      onTap: () => Navigator.pushNamed(
        context,
        TaniSewaRoutes.chat,
        arguments: routeArguments,
      ),
    );
  }
}

class TaniSewaProfileIconButton extends StatelessWidget {
  const TaniSewaProfileIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TaniSewaCircleIconButton(
      icon: Icons.person_outline_rounded,
      tooltip: 'Profil & Pengaturan',
      onTap: () => Navigator.pushNamed(context, TaniSewaRoutes.profil),
    );
  }
}

class TaniSewaTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final bool monoSubtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;

  const TaniSewaTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.monoSubtitle = false,
    this.onBack,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TaniSewaSpacing.pageMargin,
        vertical: TaniSewaSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: TaniSewaColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            TaniSewaCircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Kembali',
              onTap: onBack!,
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: TaniSewaTextStyles.titleLg),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: (monoSubtitle
                            ? TaniSewaTextStyles.monoMd
                            : TaniSewaTextStyles.labelSm.copyWith(
                                fontWeight: FontWeight.w500,
                              ))
                        .copyWith(
                      color: subtitleColor ?? TaniSewaColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          for (int i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: TaniSewaSpacing.gutterXs),
            actions[i],
          ],
        ],
      ),
    );
  }
}

enum BadgeTone { warning, active, success, error, neutral }

class TaniSewaBadge extends StatelessWidget {
  final String label;
  final BadgeTone tone;

  const TaniSewaBadge({
    super.key,
    required this.label,
    required this.tone,
  });

  factory TaniSewaBadge.forTxStatus(TxStatus status) {
    switch (status) {
      case TxStatus.belumBayar:
        return const TaniSewaBadge(
          label: 'Belum Bayar',
          tone: BadgeTone.warning,
        );
      case TxStatus.menungguVerifikasi:
        return const TaniSewaBadge(
          label: 'Menunggu Verifikasi',
          tone: BadgeTone.warning,
        );
      case TxStatus.dipesan:
        return const TaniSewaBadge(label: 'dipesan', tone: BadgeTone.warning);
      case TxStatus.disewa:
        return const TaniSewaBadge(label: 'disewa', tone: BadgeTone.active);
      case TxStatus.menungguDenda:
        return const TaniSewaBadge(
          label: 'Menunggu Bayar Denda',
          tone: BadgeTone.error,
        );
      case TxStatus.verifikasiDenda:
        return const TaniSewaBadge(
          label: 'Verifikasi Denda',
          tone: BadgeTone.warning,
        );
      case TxStatus.dikembalikan:
        return const TaniSewaBadge(
          label: 'dikembalikan',
          tone: BadgeTone.success,
        );
      case TxStatus.ditolak:
        return const TaniSewaBadge(label: 'Ditolak', tone: BadgeTone.error);
      case TxStatus.dibatalkan:
        return const TaniSewaBadge(
          label: 'Dibatalkan',
          tone: BadgeTone.neutral,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (tone) {
      case BadgeTone.warning:
        bg = TaniSewaColors.warningContainer;
        fg = TaniSewaColors.onWarningContainer;
      case BadgeTone.active:
        bg = TaniSewaColors.tertiaryContainer;
        fg = TaniSewaColors.onTertiaryContainer;
      case BadgeTone.success:
        bg = TaniSewaColors.successContainer;
        fg = TaniSewaColors.onSuccessContainer;
      case BadgeTone.error:
        bg = TaniSewaColors.errorContainer;
        fg = TaniSewaColors.onErrorContainer;
      case BadgeTone.neutral:
        bg = TaniSewaColors.surfaceContainerLow;
        fg = TaniSewaColors.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TaniSewaSpacing.gutterSm,
        vertical: TaniSewaSpacing.gutterXs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(TaniSewaRadius.full),
      ),
      child: Text(
        label,
        style: TaniSewaTextStyles.labelSm.copyWith(
          color: fg,
          fontFeatures: TaniSewaTextStyles.tabular,
        ),
      ),
    );
  }
}

class TaniSewaStatusStepper extends StatelessWidget {
  final TxStatus status;

  const TaniSewaStatusStepper({super.key, required this.status});

  int get _stageIndex {
    switch (status) {
      case TxStatus.belumBayar:
      case TxStatus.menungguVerifikasi:
      case TxStatus.ditolak:
      case TxStatus.dibatalkan:
        return -1;
      case TxStatus.dipesan:
        return 0;
      case TxStatus.disewa:
      case TxStatus.menungguDenda:
      case TxStatus.verifikasiDenda:
        return 1;
      case TxStatus.dikembalikan:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
      ),
      child: Row(
        children: [
          Expanded(child: _buildStep(0, 'dipesan')),
          Expanded(child: _buildStep(1, 'disewa')),
          Expanded(child: _buildStep(2, 'dikembalikan')),
        ],
      ),
    );
  }

  Widget _buildStep(int index, String label) {
    final currentIdx = _stageIndex;
    final bool isCompleted =
        currentIdx >= 0 && (index < currentIdx || status == TxStatus.dikembalikan);
    final bool isCurrent =
        currentIdx >= 0 && index == currentIdx && status != TxStatus.dikembalikan;

    IconData icon;
    Color iconColor;
    Color textColor;

    if (isCompleted) {
      icon = Icons.check_circle_rounded;
      iconColor = TaniSewaColors.success;
      textColor = TaniSewaColors.onSurface;
    } else if (isCurrent) {
      icon = Icons.radio_button_checked_rounded;
      iconColor = TaniSewaColors.tertiary;
      textColor = TaniSewaColors.tertiary;
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      iconColor = TaniSewaColors.onSurfaceVariant;
      textColor = TaniSewaColors.onSurfaceVariant;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: TaniSewaSpacing.gutterXs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TaniSewaTextStyles.labelSm.copyWith(color: textColor),
        ),
      ],
    );
  }
}

class TaniSewaPenyewaBottomNav extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onSelect;

  const TaniSewaPenyewaBottomNav({
    super.key,
    required this.currentIndex,
    required this.cartCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: TaniSewaColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _NavTile(
              icon: currentIndex == 0
                  ? Icons.storefront_rounded
                  : Icons.storefront_outlined,
              label: 'Katalog',
              selected: currentIndex == 0,
              onTap: () => onSelect(0),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs),
          Expanded(
            child: _NavTile(
              icon: currentIndex == 1
                  ? Icons.shopping_cart_rounded
                  : Icons.shopping_cart_outlined,
              label: 'Sewa ($cartCount)',
              selected: currentIndex == 1,
              onTap: () => onSelect(1),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs),
          Expanded(
            child: _NavTile(
              icon: currentIndex == 2
                  ? Icons.receipt_long_rounded
                  : Icons.receipt_long_outlined,
              label: 'Riwayat',
              selected: currentIndex == 2,
              onTap: () => onSelect(2),
            ),
          ),
        ],
      ),
    );
  }
}

class TaniSewaAdminBottomNav extends StatelessWidget {
  final int currentIndex;
  final int badgeCount;
  final ValueChanged<int> onSelect;

  const TaniSewaAdminBottomNav({
    super.key,
    required this.currentIndex,
    this.badgeCount = 0,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final verifLabel =
        badgeCount > 0 ? 'Verifikasi ($badgeCount)' : 'Verifikasi';
    return Container(
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm),
      decoration: BoxDecoration(
        color: TaniSewaColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: TaniSewaColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _NavTile(
              icon: currentIndex == 0
                  ? Icons.dashboard_rounded
                  : Icons.dashboard_outlined,
              label: 'Ringkasan',
              selected: currentIndex == 0,
              onTap: () => onSelect(0),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs),
          Expanded(
            child: _NavTile(
              icon: currentIndex == 1
                  ? Icons.handyman_rounded
                  : Icons.handyman_outlined,
              label: 'Master Data',
              selected: currentIndex == 1,
              onTap: () => onSelect(1),
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs),
          Expanded(
            child: _NavTile(
              icon: currentIndex == 2
                  ? Icons.verified_user_rounded
                  : Icons.verified_user_outlined,
              label: verifLabel,
              selected: currentIndex == 2,
              onTap: () => onSelect(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? TaniSewaColors.primary : TaniSewaColors.onSurfaceVariant;
    final bg = selected ? TaniSewaColors.surfaceVariant : Colors.transparent;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: TaniSewaSpacing.gutterXs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TaniSewaTextStyles.labelSm.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaniSewaPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;
  final bool loading;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;

  const TaniSewaPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.expand = true,
    this.loading = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: TaniSewaSpacing.gutterLg,
      vertical: 12,
    ),
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTap = loading ? null : onTap;
    final btn = Material(
      color: effectiveTap == null
          ? TaniSewaColors.outlineVariant
          : TaniSewaColors.primary,
      borderRadius: BorderRadius.circular(TaniSewaRadius.def),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        onTap: effectiveTap,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) ...[
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: TaniSewaColors.onPrimary,
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                Icon(icon, size: 18, color: TaniSewaColors.onPrimary),
                const SizedBox(width: 6),
              ],
              if (expand)
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith(
                      color: TaniSewaColors.onPrimary,
                    ),
                  ),
                )
              else
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith(
                    color: TaniSewaColors.onPrimary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class TaniSewaSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final bool expand;
  final Color? textColor;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;

  const TaniSewaSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onTap,
    this.expand = true,
    this.textColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: TaniSewaSpacing.gutterLg,
      vertical: 10,
    ),
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? TaniSewaColors.primary;
    final btn = Material(
      color: TaniSewaColors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        side: BorderSide(color: TaniSewaColors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: effectiveTextColor),
                const SizedBox(width: 6),
              ],
              if (expand)
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith(
                      color: effectiveTextColor,
                    ),
                  ),
                )
              else
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith(
                    color: effectiveTextColor,
                  ),
                ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(trailingIcon, size: 18, color: effectiveTextColor),
              ],
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

Future<String> loadAssetAsBase64DataUri(String assetPath) async {
  final byteData = await rootBundle.load(assetPath);
  final bytes = byteData.buffer.asUint8List();
  return 'data:image/jpeg;base64,${base64Encode(bytes)}';
}

Future<String?> pickDevicePhotoAsDataUri(
  BuildContext context, {
  bool preferCamera = false,
}) async {
  if (preferCamera) {
    return openLiveCameraCapture(context);
  }
  return pickSystemImageDataUri(preferCamera: false);
}

Future<void> showFullImagePreviewDialog(
  BuildContext context, {
  required String title,
  required String imageSource,
  String? caption,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: TaniSewaColors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: TaniSewaTextStyles.titleLg),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm),
              TaniSewaSmartImage(
                source: imageSource,
                height: 300,
                borderRadius: TaniSewaRadius.md,
                fit: BoxFit.contain,
                showBorder: true,
              ),
              if (caption != null && caption.isNotEmpty) ...[
                const SizedBox(height: TaniSewaSpacing.gutterSm),
                Text(
                  caption,
                  style: TaniSewaTextStyles.bodyMd.copyWith(
                    color: TaniSewaColors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
