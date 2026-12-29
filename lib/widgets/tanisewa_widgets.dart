import 'dart:async'; // ambil modul dart:async
import 'dart:convert'; // ambil modul dart:convert

import 'package:flutter/material.dart'; // ambil modul material.dart
import 'package:flutter/services.dart'; // ambil modul services.dart

import '../models/tanisewa_models.dart'; // ambil modul tanisewa_models.dart
import '../routes/tanisewa_routes.dart'; // ambil modul tanisewa_routes.dart
import '../services/photo_picker.dart'; // ambil modul photo_picker.dart
import '../services/tanisewa_api.dart'; // ambil modul tanisewa_api.dart
import '../state/tanisewa_state.dart'; // ambil modul tanisewa_state.dart
import '../theme/tanisewa_theme.dart'; // ambil modul tanisewa_theme.dart

/// Responsive mobile viewport shell (`430px` centered frame on desktop/web,
/// full-bleed native screen on mobile devices).
class TaniSewaMobileShell extends StatefulWidget { // cetakan data TaniSewaMobileShell
  final Widget? header; // siapkan variabel data
  final Widget body; // siapkan variabel data
  final Widget? bottomBar; // siapkan variabel data
  final bool centerVertically; // siapkan variabel data

  const TaniSewaMobileShell({ // siapkan variabel data
    super.key, // jalankan perintah ini
    this.header, // data wajib yang diterima bagian ini
    required this.body, // data wajib yang diterima bagian ini
    this.bottomBar, // data wajib yang diterima bagian ini
    this.centerVertically = false, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  State<TaniSewaMobileShell> createState() => _TaniSewaMobileShellState(); // jalankan perintah ini
}

class _TaniSewaMobileShellState extends State<TaniSewaMobileShell> { // pengatur tampilan untuk TaniSewaMobileShell
  String? _liveBannerText; // jalankan perintah ini
  Timer? _bannerTimer; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // siapkan variabel scope
    final pending = scope?.notifier?.consumeNotification(); // siapkan variabel pending
    if (pending != null) { // cek kalau datanya sudah ada
      _bannerTimer?.cancel(); // jalankan perintah ini
      _liveBannerText = pending; // jalankan perintah ini
      _bannerTimer = Timer(const Duration(seconds: 4), () { // isi nilai untuk _bannerTimer = Timer(const Duration(seconds
        if (mounted && _liveBannerText == pending) { // cek kondisi sebelum lanjut
          setState(() => _liveBannerText = null); // perbarui tampilan layar dengan data baru
        }
      });
    }
  }

  @override // ubah fungsi bawaan
  void dispose() { // bersihkan memori pas halaman ditutup
    _bannerTimer?.cancel(); // jalankan perintah ini
    super.dispose(); // jalankan pembersihan halaman
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Scaffold( // tampilkan kerangka dasar halaman
      backgroundColor: TaniSewaColors.surfaceDim, // isi nilai untuk backgroundColor
      body: LayoutBuilder( // isi nilai untuk body
        builder: (context, constraints) { // isi nilai untuk builder
          final isWide = constraints.maxWidth > 500; // siapkan variabel isWide
          final content = ColoredBox( // siapkan variabel content
            color: TaniSewaColors.surface, // atur warna
            child: SafeArea( // komponen tunggal di dalamnya
              child: Column( // susun ke bawah (atas ke bawah)
                children: [ // isi komponen di dalamnya
                  ?widget.header, // jalankan perintah ini
                  if (_liveBannerText != null) // cek kalau datanya sudah ada
                    Container( // kotak pembungkus tampilan
                      width: double.infinity, // atur ukuran lebar atau tinggi
                      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                        horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                        vertical: 8, // isi nilai untuk vertical
                      ),
                      color: TaniSewaColors.tertiaryContainer, // atur warna
                      child: Row( // susun ke samping (kiri ke kanan)
                        children: [ // isi komponen di dalamnya
                          Icon( // gambar ikon
                            Icons.notifications_active_rounded, // jalankan perintah ini
                            size: 18, // isi nilai untuk size
                            color: TaniSewaColors.onTertiaryContainer, // atur warna
                          ),
                          const SizedBox(width: 8), // siapkan variabel data
                          Expanded( // isi sisa ruang yang masih kosong
                            child: Text( // tulisan yang tampil di layar
                              _liveBannerText!, // jalankan perintah ini
                              style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                                color: TaniSewaColors.onTertiaryContainer, // atur warna
                              ),
                            ),
                          ),
                          InkWell( // jalankan perintah ini
                            onTap: () => setState(() => _liveBannerText = null), // perbarui tampilan layar dengan data baru
                            child: Icon( // gambar ikon
                              Icons.close_rounded, // jalankan perintah ini
                              size: 16, // isi nilai untuk size
                              color: TaniSewaColors.onTertiaryContainer, // atur warna
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded( // isi sisa ruang yang masih kosong
                    child: widget.centerVertically // komponen tunggal di dalamnya
                        ? Center( // jalankan perintah ini
                            child: SingleChildScrollView( // komponen tunggal di dalamnya
                              padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
                                horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
                                vertical: TaniSewaSpacing.gutterXl, // isi nilai untuk vertical
                              ),
                              child: widget.body, // komponen tunggal di dalamnya
                            ),
                          )
                        : widget.body, // isi nilai untuk 
                  ),
                  ?widget.bottomBar, // jalankan perintah ini
                ],
              ),
            ),
          );

          if (!isWide) return content; // cek kondisi sebelum lanjut

          return Center( // kirim hasil baliknya
            child: Container( // kotak pembungkus tampilan
              constraints: const BoxConstraints(maxWidth: 430), // isi nilai untuk constraints
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.surface, // atur warna
                border: Border.symmetric( // garis pinggir kotak
                  vertical: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
                ),
                boxShadow: [ // isi nilai untuk boxShadow
                  BoxShadow( // jalankan perintah ini
                    color: Colors.black.withValues(alpha: 0.06), // atur warna
                    blurRadius: 24, // isi nilai untuk blurRadius
                    offset: const Offset(0, 4), // isi nilai untuk offset
                  ),
                ],
              ),
              child: content, // komponen tunggal di dalamnya
            ),
          );
        },
      ),
    );
  }
}

/// Brand logo matching the Stitch leaf vector + `TaniSewa` display title.
class TaniSewaBrandLogo extends StatelessWidget { // cetakan data TaniSewaBrandLogo
  const TaniSewaBrandLogo({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Row( // kirim hasil baliknya
      mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
      children: [ // isi komponen di dalamnya
        Container( // kotak pembungkus tampilan
          width: 44, // atur ukuran lebar atau tinggi
          height: 44, // atur ukuran lebar atau tinggi
          decoration: BoxDecoration( // pengaturan warna dan sudut kotak
            color: TaniSewaColors.primary, // atur warna
            borderRadius: BorderRadius.circular(12), // bikin sudut kotak agak melengkung
            boxShadow: [ // isi nilai untuk boxShadow
              BoxShadow( // jalankan perintah ini
                color: TaniSewaColors.primary.withValues(alpha: 0.18), // atur warna
                blurRadius: 6, // isi nilai untuk blurRadius
                offset: const Offset(0, 2), // isi nilai untuk offset
              ),
            ],
          ),
          alignment: Alignment.center, // isi nilai untuk alignment
          child: CustomPaint( // komponen tunggal di dalamnya
            size: const Size(24, 24), // isi nilai untuk size
            painter: _LeafLogoPainter(), // isi nilai untuk painter
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
        Text( // tulisan yang tampil di layar
          'TaniSewa', // teks yang dikirim atau ditampilkan
          style: TaniSewaTextStyles.displayLgMobile, // atur bentuk, ukuran, dan warna tulisan
        ),
      ],
    );
  }
}

class _LeafLogoPainter extends CustomPainter { // cetakan data _LeafLogoPainter
  @override // ubah fungsi bawaan
  void paint(Canvas canvas, Size size) { // jalankan perintah ini
    final paint = Paint() // siapkan variabel paint
      ..color = TaniSewaColors.onPrimary // jalankan perintah ini
      ..style = PaintingStyle.stroke // jalankan perintah ini
      ..strokeWidth = 2.0 // jalankan perintah ini
      ..strokeCap = StrokeCap.round // jalankan perintah ini
      ..strokeJoin = StrokeJoin.round; // jalankan perintah ini

    final sx = size.width / 24.0; // siapkan variabel sx
    final sy = size.height / 24.0; // siapkan variabel sy

    final leaf = Path() // siapkan variabel leaf
      ..moveTo(11 * sx, 20 * sy) // jalankan perintah ini
      ..cubicTo(6.5 * sx, 20 * sy, 4 * sx, 16.5 * sy, 4 * sx, 12.5 * sy) // jalankan perintah ini
      ..cubicTo(4 * sx, 8.8 * sy, 6.5 * sx, 6.7 * sy, 9.8 * sx, 6.1 * sy) // jalankan perintah ini
      ..cubicTo(15.5 * sx, 5 * sy, 17 * sx, 4.48 * sy, 19 * sx, 2 * sy) // jalankan perintah ini
      ..cubicTo(20 * sx, 4 * sy, 21 * sx, 6.18 * sy, 21 * sx, 10 * sy) // jalankan perintah ini
      ..cubicTo(21 * sx, 15.5 * sy, 16.22 * sx, 20 * sy, 11 * sx, 20 * sy); // jalankan perintah ini

    final stem = Path() // siapkan variabel stem
      ..moveTo(2 * sx, 21 * sy) // jalankan perintah ini
      ..cubicTo(2 * sx, 18 * sy, 3.85 * sx, 15.64 * sy, 7.08 * sx, 15 * sy) // jalankan perintah ini
      ..cubicTo(9.5 * sx, 14.52 * sy, 12 * sx, 13 * sy, 13 * sx, 12 * sy); // jalankan perintah ini

    canvas.drawPath(leaf, paint); // jalankan perintah ini
    canvas.drawPath(stem, paint); // jalankan perintah ini
  }

  @override // ubah fungsi bawaan
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false; // jalankan perintah ini
}

/// CORS-proof, memory-cached real photo renderer.
/// - Matches known master product photos directly to bundled `assets/images/` for instant display.
/// - Fetches dynamic XAMPP uploads (`uploads/bukti_bayar/...`, `uploads/kondisi/...`, `uploads/master/alat_...`)
///   via `media.php` bytes into an in-memory cache so real-time 2.5s polling never flickers.
/// - Uses real category photograph fallback if a custom product was saved without an image.
class TaniSewaSmartImage extends StatefulWidget { // cetakan data TaniSewaSmartImage
  final String source; // siapkan variabel data
  final String? fallbackCategory; // siapkan variabel data
  final double? width; // siapkan variabel data
  final double? height; // siapkan variabel data
  final double borderRadius; // siapkan variabel data
  final BoxFit fit; // siapkan variabel data
  final bool showBorder; // siapkan variabel data

  const TaniSewaSmartImage({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.source, // data wajib yang diterima bagian ini
    this.fallbackCategory, // data wajib yang diterima bagian ini
    this.width, // data wajib yang diterima bagian ini
    this.height, // data wajib yang diterima bagian ini
    this.borderRadius = 0, // data wajib yang diterima bagian ini
    this.fit = BoxFit.cover, // data wajib yang diterima bagian ini
    this.showBorder = false, // data wajib yang diterima bagian ini
  });

  static final Map<String, Uint8List> _byteCache = {}; // jalankan perintah ini

  static String categoryFallbackAsset(String? category) { // jalankan perintah ini
    final lower = (category ?? '').toLowerCase(); // siapkan variabel lower
    if (lower.contains('irigasi')) return TaniSewaAssets.pompaAir; // cek kondisi sebelum lanjut
    if (lower.contains('panen')) return TaniSewaAssets.perontokPadi; // cek kondisi sebelum lanjut
    if (lower.contains('perawatan')) return TaniSewaAssets.sprayer; // cek kondisi sebelum lanjut
    return TaniSewaAssets.traktor; // kirim hasil baliknya
  }

  @override // ubah fungsi bawaan
  State<TaniSewaSmartImage> createState() => _TaniSewaSmartImageState(); // tampilkan foto dari aset, base64, atau server
}

class _TaniSewaSmartImageState extends State<TaniSewaSmartImage> { // pengatur tampilan untuk TaniSewaSmartImage
  Uint8List? _networkBytes; // jalankan perintah ini
  bool _loadingNetwork = false; // jalankan perintah ini
  String? _loadedUrl; // jalankan perintah ini

  @override // ubah fungsi bawaan
  void didChangeDependencies() { // jalankan perintah ini
    super.didChangeDependencies(); // jalankan perintah ini
    _ensureLoaded(); // jalankan perintah ini
  }

  @override // ubah fungsi bawaan
  void didUpdateWidget(covariant TaniSewaSmartImage oldWidget) { // tampilkan foto dari aset, base64, atau server
    super.didUpdateWidget(oldWidget); // jalankan perintah ini
    if (oldWidget.source != widget.source) { // cek kondisi sebelum lanjut
      _ensureLoaded(); // jalankan perintah ini
    }
  }

  Uint8List? _decodeDataUri(String uri) { // jalankan perintah ini
    final comma = uri.indexOf(','); // siapkan variabel comma
    if (comma < 0) return null; // cek kondisi sebelum lanjut
    try { // coba jalankan proses berikut
      return base64Decode(uri.substring(comma + 1)); // kirim hasil baliknya
    } catch (_) { // tangkap pesan gagalnya kalau error
      return null; // kirim hasil baliknya
    }
  }

  void _ensureLoaded() { // jalankan perintah ini
    final raw = widget.source.trim(); // siapkan variabel raw
    if (raw.isEmpty || // cek kalau isiannya masih kosong
        raw.startsWith('data:image') || // isi nilai untuk raw.startsWith('data
        raw.startsWith('assets/') || // jalankan perintah ini
        TaniSewaAssets.matchBundledAsset(raw) != null) { // jalankan perintah ini
      return; // jalankan perintah ini
    }

    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // siapkan variabel scope
    final TaniSewaApiClient? api = scope?.notifier?.api; // siapkan variabel api
    final resolvedUrl = api != null ? api.resolveMediaUrl(raw) : raw; // siapkan variabel resolvedUrl
    if (resolvedUrl.isEmpty || !resolvedUrl.startsWith('http')) return; // cek kalau isiannya masih kosong

    final cached = TaniSewaSmartImage._byteCache[resolvedUrl]; // siapkan variabel cached
    if (cached != null) { // cek kalau datanya sudah ada
      if (_networkBytes != cached || _loadedUrl != resolvedUrl) { // cek kondisi sebelum lanjut
        setState(() { // perbarui tampilan layar dengan data baru
          _networkBytes = cached; // jalankan perintah ini
          _loadedUrl = resolvedUrl; // jalankan perintah ini
          _loadingNetwork = false; // jalankan perintah ini
        });
      }
      return; // jalankan perintah ini
    }

    if (_loadingNetwork && _loadedUrl == resolvedUrl) return; // cek kondisi sebelum lanjut
    _loadedUrl = resolvedUrl; // jalankan perintah ini
    _loadingNetwork = true; // jalankan perintah ini

    final client = api ?? TaniSewaApiClient(); // siapkan variabel client
    client.fetchImageBytes(resolvedUrl).then((bytes) { // jalankan perintah ini
      if (!mounted || _loadedUrl != resolvedUrl) return; // pastikan halaman masih terbuka sebelum lanjut
      if (bytes != null && bytes.isNotEmpty) { // cek kalau datanya sudah ada
        TaniSewaSmartImage._byteCache[resolvedUrl] = bytes; // tampilkan foto dari aset, base64, atau server
      }
      setState(() { // perbarui tampilan layar dengan data baru
        _networkBytes = bytes; // jalankan perintah ini
        _loadingNetwork = false; // jalankan perintah ini
      });
    });
  }

  Widget _buildRealFallback() { // bagian tampilan kecil
    final fallbackAsset = // siapkan variabel fallbackAsset
        TaniSewaSmartImage.categoryFallbackAsset(widget.fallbackCategory); // tampilkan foto dari aset, base64, atau server
    return Image.asset( // kirim hasil baliknya
      fallbackAsset, // jalankan perintah ini
      width: widget.width, // atur ukuran lebar atau tinggi
      height: widget.height, // atur ukuran lebar atau tinggi
      fit: widget.fit, // isi nilai untuk fit
      gaplessPlayback: true, // isi nilai untuk gaplessPlayback
    );
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final raw = widget.source.trim(); // siapkan variabel raw
    final matchedBundled = TaniSewaAssets.matchBundledAsset(raw); // siapkan variabel matchedBundled

    Widget img; // bagian tampilan kecil
    if (matchedBundled != null) { // cek kalau datanya sudah ada
      img = Image.asset( // jalankan perintah ini
        matchedBundled, // jalankan perintah ini
        width: widget.width, // atur ukuran lebar atau tinggi
        height: widget.height, // atur ukuran lebar atau tinggi
        fit: widget.fit, // isi nilai untuk fit
        gaplessPlayback: true, // isi nilai untuk gaplessPlayback
        errorBuilder: (_, _, _) => _buildRealFallback(), // isi nilai untuk errorBuilder
      );
    } else if (raw.startsWith('assets/')) { // cek kondisi sebelum lanjut
      img = Image.asset( // jalankan perintah ini
        raw, // jalankan perintah ini
        width: widget.width, // atur ukuran lebar atau tinggi
        height: widget.height, // atur ukuran lebar atau tinggi
        fit: widget.fit, // isi nilai untuk fit
        gaplessPlayback: true, // isi nilai untuk gaplessPlayback
        errorBuilder: (_, _, _) => _buildRealFallback(), // isi nilai untuk errorBuilder
      );
    } else if (raw.startsWith('data:image')) { // cek kondisi sebelum lanjut
      final bytes = _decodeDataUri(raw); // siapkan variabel bytes
      img = bytes != null // jalankan perintah ini
          ? Image.memory( // jalankan perintah ini
              bytes, // jalankan perintah ini
              width: widget.width, // atur ukuran lebar atau tinggi
              height: widget.height, // atur ukuran lebar atau tinggi
              fit: widget.fit, // isi nilai untuk fit
              gaplessPlayback: true, // isi nilai untuk gaplessPlayback
              errorBuilder: (_, _, _) => _buildRealFallback(), // isi nilai untuk errorBuilder
            )
          : _buildRealFallback(); // jalankan perintah ini
    } else if (_networkBytes != null) { // cek kalau datanya sudah ada
      img = Image.memory( // jalankan perintah ini
        _networkBytes!, // jalankan perintah ini
        width: widget.width, // atur ukuran lebar atau tinggi
        height: widget.height, // atur ukuran lebar atau tinggi
        fit: widget.fit, // isi nilai untuk fit
        gaplessPlayback: true, // isi nilai untuk gaplessPlayback
        errorBuilder: (_, _, _) => _buildRealFallback(), // isi nilai untuk errorBuilder
      );
    } else if (_loadingNetwork) { // cek kondisi sebelum lanjut
      img = Container( // kotak pembungkus tampilan
        width: widget.width, // atur ukuran lebar atau tinggi
        height: widget.height, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.surfaceContainerLow, // atur warna
        alignment: Alignment.center, // isi nilai untuk alignment
        child: SizedBox( // kasih jarak spasi antar elemen
          width: 20, // atur ukuran lebar atau tinggi
          height: 20, // atur ukuran lebar atau tinggi
          child: CircularProgressIndicator( // komponen tunggal di dalamnya
            strokeWidth: 2, // isi nilai untuk strokeWidth
            color: TaniSewaColors.primary, // atur warna
          ),
        ),
      );
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      img = _buildRealFallback(); // jalankan perintah ini
    }

    Widget clipped = ClipRRect( // bagian tampilan kecil
      borderRadius: BorderRadius.circular(widget.borderRadius), // bikin sudut kotak agak melengkung
      child: img, // komponen tunggal di dalamnya
    );

    if (widget.showBorder) { // cek kondisi sebelum lanjut
      clipped = Container( // kotak pembungkus tampilan
        width: widget.width, // atur ukuran lebar atau tinggi
        height: widget.height, // atur ukuran lebar atau tinggi
        decoration: BoxDecoration( // pengaturan warna dan sudut kotak
          borderRadius: BorderRadius.circular(widget.borderRadius), // bikin sudut kotak agak melengkung
          border: Border.all(color: TaniSewaColors.outlineVariant), // atur warna
        ),
        child: ClipRRect( // komponen tunggal di dalamnya
          borderRadius: BorderRadius.circular( // bikin sudut kotak agak melengkung
            widget.borderRadius > 1 ? widget.borderRadius - 1 : 0, // isi nilai untuk widget.borderRadius > 1 ? widget.borderRadius - 1
          ),
          child: img, // komponen tunggal di dalamnya
        ),
      );
    }

    return clipped; // kirim hasil baliknya
  }
}

class TaniSewaCircleIconButton extends StatelessWidget { // cetakan data TaniSewaCircleIconButton
  final IconData icon; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data
  final String tooltip; // siapkan variabel data
  final Color? iconColor; // siapkan variabel data
  final int badgeCount; // siapkan variabel data

  const TaniSewaCircleIconButton({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.icon, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
    required this.tooltip, // data wajib yang diterima bagian ini
    this.iconColor, // data wajib yang diterima bagian ini
    this.badgeCount = 0, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final effectiveColor = iconColor ?? TaniSewaColors.onSurface; // siapkan variabel effectiveColor
    final button = Tooltip( // siapkan variabel button
      message: tooltip, // isi nilai untuk message
      child: Material( // komponen tunggal di dalamnya
        color: TaniSewaColors.surfaceContainerLow, // atur warna
        shape: const CircleBorder(), // isi nilai untuk shape
        child: InkWell( // komponen tunggal di dalamnya
          customBorder: const CircleBorder(), // isi nilai untuk customBorder
          onTap: onTap, // aksi saat tombol ditekan atau diubah
          child: SizedBox( // kasih jarak spasi antar elemen
            width: 40, // atur ukuran lebar atau tinggi
            height: 40, // atur ukuran lebar atau tinggi
            child: Icon(icon, size: 20, color: effectiveColor), // gambar ikon
          ),
        ),
      ),
    );

    if (badgeCount <= 0) return button; // cek kondisi sebelum lanjut

    final badgeText = badgeCount > 99 ? '99+' : '$badgeCount'; // siapkan variabel badgeText
    return Stack( // kirim hasil baliknya
      clipBehavior: Clip.none, // isi nilai untuk clipBehavior
      children: [ // isi komponen di dalamnya
        button, // jalankan perintah ini
        Positioned( // jalankan perintah ini
          top: -2, // isi nilai untuk top
          right: -2, // isi nilai untuk right
          child: IgnorePointer( // komponen tunggal di dalamnya
            child: Container( // kotak pembungkus tampilan
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18), // isi nilai untuk constraints
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), // atur jarak di dalam kotak
              decoration: BoxDecoration( // pengaturan warna dan sudut kotak
                color: TaniSewaColors.error, // atur warna
                borderRadius: BorderRadius.circular(TaniSewaRadius.full), // bikin sudut kotak agak melengkung
                border: Border.all( // garis pinggir kotak
                  color: TaniSewaColors.surfaceContainerLowest, // atur warna
                  width: 1.5, // atur ukuran lebar atau tinggi
                ),
              ),
              alignment: Alignment.center, // isi nilai untuk alignment
              child: Text( // tulisan yang tampil di layar
                badgeText, // jalankan perintah ini
                style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
                  fontSize: 10, // isi nilai untuk fontSize
                  height: 1.1, // atur ukuran lebar atau tinggi
                  color: TaniSewaColors.onError, // atur warna
                  fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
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
class TaniSewaChatIconButton extends StatelessWidget { // cetakan data TaniSewaChatIconButton
  final String? tooltip; // siapkan variabel data
  final Object? routeArguments; // siapkan variabel data

  const TaniSewaChatIconButton({ // siapkan variabel data
    super.key, // jalankan perintah ini
    this.tooltip, // data wajib yang diterima bagian ini
    this.routeArguments, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final state = TaniSewaScope.of(context); // ambil data aplikasi yang aktif sekarang
    final unreplied = state.unrepliedChatCount; // siapkan variabel unreplied
    final defaultTip = state.currentUser?.role == UserRole.admin // siapkan variabel defaultTip
        ? 'Chat Konsultasi Penyewa' // jalankan perintah ini
        : 'Chat Admin'; // jalankan perintah ini

    return TaniSewaCircleIconButton( // kirim hasil baliknya
      icon: unreplied > 0 ? Icons.mark_chat_unread_rounded : Icons.chat_outlined, // ikon pendukung
      tooltip: unreplied > 0 // isi nilai untuk tooltip
          ? '${tooltip ?? defaultTip} ($unreplied belum dibalas)' // jalankan perintah ini
          : (tooltip ?? defaultTip), // isi nilai untuk 
      iconColor: TaniSewaColors.primary, // isi nilai untuk iconColor
      badgeCount: unreplied, // isi nilai untuk badgeCount
      onTap: () => Navigator.pushNamed( // buka halaman berikutnya
        context, // jalankan perintah ini
        TaniSewaRoutes.chat, // jalankan perintah ini
        arguments: routeArguments, // isi nilai untuk arguments
      ),
    );
  }
}

class TaniSewaProfileIconButton extends StatelessWidget { // cetakan data TaniSewaProfileIconButton
  const TaniSewaProfileIconButton({super.key}); // siapkan variabel data

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return TaniSewaCircleIconButton( // kirim hasil baliknya
      icon: Icons.person_outline_rounded, // ikon pendukung
      tooltip: 'Profil & Pengaturan', // isi nilai untuk tooltip
      onTap: () => Navigator.pushNamed(context, TaniSewaRoutes.profil), // buka halaman berikutnya
    );
  }
}

class TaniSewaTopBar extends StatelessWidget { // cetakan data TaniSewaTopBar
  final String title; // siapkan variabel data
  final String? subtitle; // siapkan variabel data
  final Color? subtitleColor; // siapkan variabel data
  final bool monoSubtitle; // siapkan variabel data
  final VoidCallback? onBack; // siapkan variabel data
  final List<Widget> actions; // siapkan variabel data

  const TaniSewaTopBar({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.title, // data wajib yang diterima bagian ini
    this.subtitle, // data wajib yang diterima bagian ini
    this.subtitleColor, // data wajib yang diterima bagian ini
    this.monoSubtitle = false, // data wajib yang diterima bagian ini
    this.onBack, // data wajib yang diterima bagian ini
    this.actions = const [], // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
        horizontal: TaniSewaSpacing.pageMargin, // isi nilai untuk horizontal
        vertical: TaniSewaSpacing.gutterMd, // isi nilai untuk vertical
      ),
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainerLowest, // atur warna
        border: Border( // garis pinggir kotak
          bottom: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
        ),
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          if (onBack != null) ...[ // cek kalau datanya sudah ada
            TaniSewaCircleIconButton( // jalankan perintah ini
              icon: Icons.arrow_back_rounded, // ikon pendukung
              tooltip: 'Kembali', // isi nilai untuk tooltip
              onTap: onBack!, // aksi saat tombol ditekan atau diubah
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm), // siapkan variabel data
          ],
          Expanded( // isi sisa ruang yang masih kosong
            child: Column( // susun ke bawah (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // atur posisi rata kiri/tengah/kanan
              mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
              children: [ // isi komponen di dalamnya
                Text(title, style: TaniSewaTextStyles.titleLg), // tulisan yang tampil di layar
                if (subtitle != null) // cek kalau datanya sudah ada
                  Text( // tulisan yang tampil di layar
                    subtitle!, // jalankan perintah ini
                    style: (monoSubtitle // atur bentuk, ukuran, dan warna tulisan
                            ? TaniSewaTextStyles.monoMd // jalankan perintah ini
                            : TaniSewaTextStyles.labelSm.copyWith( // isi nilai untuk 
                                fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
                              ))
                        .copyWith( // jalankan perintah ini
                      color: subtitleColor ?? TaniSewaColors.onSurfaceVariant, // atur warna
                    ),
                  ),
              ],
            ),
          ),
          for (int i = 0; i < actions.length; i++) ...[ // ulang untuk semua data di daftar
            if (i > 0) const SizedBox(width: TaniSewaSpacing.gutterXs), // cek kondisi sebelum lanjut
            actions[i], // jalankan perintah ini
          ],
        ],
      ),
    );
  }
}

enum BadgeTone { warning, active, success, error, neutral } // daftar pilihan BadgeTone

class TaniSewaBadge extends StatelessWidget { // cetakan data TaniSewaBadge
  final String label; // siapkan variabel data
  final BadgeTone tone; // siapkan variabel data

  const TaniSewaBadge({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.label, // data wajib yang diterima bagian ini
    required this.tone, // data wajib yang diterima bagian ini
  });

  factory TaniSewaBadge.forTxStatus(TxStatus status) { // label kecil penanda status
    switch (status) { // pilih jalur sesuai nilainya
      case TxStatus.belumBayar: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'Belum Bayar', // tulisan pada tombol/label
          tone: BadgeTone.warning, // isi nilai untuk tone
        );
      case TxStatus.menungguVerifikasi: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'Menunggu Verifikasi', // tulisan pada tombol/label
          tone: BadgeTone.warning, // isi nilai untuk tone
        );
      case TxStatus.dipesan: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge(label: 'dipesan', tone: BadgeTone.warning); // kirim hasil baliknya
      case TxStatus.disewa: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge(label: 'disewa', tone: BadgeTone.active); // kirim hasil baliknya
      case TxStatus.menungguDenda: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'Menunggu Bayar Denda', // tulisan pada tombol/label
          tone: BadgeTone.error, // isi nilai untuk tone
        );
      case TxStatus.verifikasiDenda: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'Verifikasi Denda', // tulisan pada tombol/label
          tone: BadgeTone.warning, // isi nilai untuk tone
        );
      case TxStatus.dikembalikan: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'dikembalikan', // tulisan pada tombol/label
          tone: BadgeTone.success, // isi nilai untuk tone
        );
      case TxStatus.ditolak: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge(label: 'Ditolak', tone: BadgeTone.error); // kirim hasil baliknya
      case TxStatus.dibatalkan: // kalau nilainya cocok dengan ini
        return const TaniSewaBadge( // kirim hasil baliknya
          label: 'Dibatalkan', // tulisan pada tombol/label
          tone: BadgeTone.neutral, // isi nilai untuk tone
        );
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    Color bg; // jalankan perintah ini
    Color fg; // jalankan perintah ini
    switch (tone) { // pilih jalur sesuai nilainya
      case BadgeTone.warning: // kalau nilainya cocok dengan ini
        bg = TaniSewaColors.warningContainer; // jalankan perintah ini
        fg = TaniSewaColors.onWarningContainer; // jalankan perintah ini
      case BadgeTone.active: // kalau nilainya cocok dengan ini
        bg = TaniSewaColors.tertiaryContainer; // jalankan perintah ini
        fg = TaniSewaColors.onTertiaryContainer; // jalankan perintah ini
      case BadgeTone.success: // kalau nilainya cocok dengan ini
        bg = TaniSewaColors.successContainer; // jalankan perintah ini
        fg = TaniSewaColors.onSuccessContainer; // jalankan perintah ini
      case BadgeTone.error: // kalau nilainya cocok dengan ini
        bg = TaniSewaColors.errorContainer; // jalankan perintah ini
        fg = TaniSewaColors.onErrorContainer; // jalankan perintah ini
      case BadgeTone.neutral: // kalau nilainya cocok dengan ini
        bg = TaniSewaColors.surfaceContainerLow; // jalankan perintah ini
        fg = TaniSewaColors.onSurfaceVariant; // jalankan perintah ini
    }

    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.symmetric( // atur jarak di dalam kotak
        horizontal: TaniSewaSpacing.gutterSm, // isi nilai untuk horizontal
        vertical: TaniSewaSpacing.gutterXs, // isi nilai untuk vertical
      ),
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: bg, // atur warna
        borderRadius: BorderRadius.circular(TaniSewaRadius.full), // bikin sudut kotak agak melengkung
      ),
      child: Text( // tulisan yang tampil di layar
        label, // jalankan perintah ini
        style: TaniSewaTextStyles.labelSm.copyWith( // atur bentuk, ukuran, dan warna tulisan
          color: fg, // atur warna
          fontFeatures: TaniSewaTextStyles.tabular, // isi nilai untuk fontFeatures
        ),
      ),
    );
  }
}

class TaniSewaStatusStepper extends StatelessWidget { // cetakan data TaniSewaStatusStepper
  final TxStatus status; // siapkan variabel data

  const TaniSewaStatusStepper({super.key, required this.status}); // siapkan variabel data

  int get _stageIndex { // jalankan perintah ini
    switch (status) { // pilih jalur sesuai nilainya
      case TxStatus.belumBayar: // kalau nilainya cocok dengan ini
      case TxStatus.menungguVerifikasi: // kalau nilainya cocok dengan ini
      case TxStatus.ditolak: // kalau nilainya cocok dengan ini
      case TxStatus.dibatalkan: // kalau nilainya cocok dengan ini
        return -1; // kirim hasil baliknya
      case TxStatus.dipesan: // kalau nilainya cocok dengan ini
        return 0; // kirim hasil baliknya
      case TxStatus.disewa: // kalau nilainya cocok dengan ini
      case TxStatus.menungguDenda: // kalau nilainya cocok dengan ini
      case TxStatus.verifikasiDenda: // kalau nilainya cocok dengan ini
        return 1; // kirim hasil baliknya
      case TxStatus.dikembalikan: // kalau nilainya cocok dengan ini
        return 2; // kirim hasil baliknya
    }
  }

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainerLow, // atur warna
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          Expanded(child: _buildStep(0, 'dipesan')), // isi sisa ruang yang masih kosong
          Expanded(child: _buildStep(1, 'disewa')), // isi sisa ruang yang masih kosong
          Expanded(child: _buildStep(2, 'dikembalikan')), // isi sisa ruang yang masih kosong
        ],
      ),
    );
  }

  Widget _buildStep(int index, String label) { // bagian tampilan kecil
    final currentIdx = _stageIndex; // siapkan variabel currentIdx
    final bool isCompleted = // siapkan variabel isCompleted
        currentIdx >= 0 && (index < currentIdx || status == TxStatus.dikembalikan); // jalankan perintah ini
    final bool isCurrent = // siapkan variabel isCurrent
        currentIdx >= 0 && index == currentIdx && status != TxStatus.dikembalikan; // jalankan perintah ini

    IconData icon; // jalankan perintah ini
    Color iconColor; // jalankan perintah ini
    Color textColor; // jalankan perintah ini

    if (isCompleted) { // cek kondisi sebelum lanjut
      icon = Icons.check_circle_rounded; // jalankan perintah ini
      iconColor = TaniSewaColors.success; // jalankan perintah ini
      textColor = TaniSewaColors.onSurface; // jalankan perintah ini
    } else if (isCurrent) { // cek kondisi sebelum lanjut
      icon = Icons.radio_button_checked_rounded; // jalankan perintah ini
      iconColor = TaniSewaColors.tertiary; // jalankan perintah ini
      textColor = TaniSewaColors.tertiary; // jalankan perintah ini
    } else { // kalau kondisi di atas gak terpenuhi, jalankan ini
      icon = Icons.radio_button_unchecked_rounded; // jalankan perintah ini
      iconColor = TaniSewaColors.onSurfaceVariant; // jalankan perintah ini
      textColor = TaniSewaColors.onSurfaceVariant; // jalankan perintah ini
    }

    return Column( // kirim hasil baliknya
      mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
      children: [ // isi komponen di dalamnya
        Icon(icon, size: 18, color: iconColor), // gambar ikon
        const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
        Text( // tulisan yang tampil di layar
          label, // jalankan perintah ini
          textAlign: TextAlign.center, // isi nilai untuk textAlign
          style: TaniSewaTextStyles.labelSm.copyWith(color: textColor), // atur bentuk, ukuran, dan warna tulisan
        ),
      ],
    );
  }
}

class TaniSewaPenyewaBottomNav extends StatelessWidget { // cetakan data TaniSewaPenyewaBottomNav
  final int currentIndex; // siapkan variabel data
  final int cartCount; // siapkan variabel data
  final ValueChanged<int> onSelect; // siapkan variabel data

  const TaniSewaPenyewaBottomNav({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.currentIndex, // data wajib yang diterima bagian ini
    required this.cartCount, // data wajib yang diterima bagian ini
    required this.onSelect, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainerLowest, // atur warna
        border: Border( // garis pinggir kotak
          top: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
        ),
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 0 // ikon pendukung
                  ? Icons.storefront_rounded // jalankan perintah ini
                  : Icons.storefront_outlined, // isi nilai untuk 
              label: 'Katalog', // tulisan pada tombol/label
              selected: currentIndex == 0, // isi nilai untuk selected
              onTap: () => onSelect(0), // aksi saat tombol ditekan atau diubah
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 1 // ikon pendukung
                  ? Icons.shopping_cart_rounded // jalankan perintah ini
                  : Icons.shopping_cart_outlined, // isi nilai untuk 
              label: 'Sewa ($cartCount)', // tulisan pada tombol/label
              selected: currentIndex == 1, // isi nilai untuk selected
              onTap: () => onSelect(1), // aksi saat tombol ditekan atau diubah
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 2 // ikon pendukung
                  ? Icons.receipt_long_rounded // jalankan perintah ini
                  : Icons.receipt_long_outlined, // isi nilai untuk 
              label: 'Riwayat', // tulisan pada tombol/label
              selected: currentIndex == 2, // isi nilai untuk selected
              onTap: () => onSelect(2), // aksi saat tombol ditekan atau diubah
            ),
          ),
        ],
      ),
    );
  }
}

class TaniSewaAdminBottomNav extends StatelessWidget { // cetakan data TaniSewaAdminBottomNav
  final int currentIndex; // siapkan variabel data
  final int badgeCount; // siapkan variabel data
  final ValueChanged<int> onSelect; // siapkan variabel data

  const TaniSewaAdminBottomNav({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.currentIndex, // data wajib yang diterima bagian ini
    this.badgeCount = 0, // data wajib yang diterima bagian ini
    required this.onSelect, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final verifLabel = // siapkan variabel verifLabel
        badgeCount > 0 ? 'Verifikasi ($badgeCount)' : 'Verifikasi'; // jalankan perintah ini
    return Container( // kirim hasil baliknya
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // atur jarak di dalam kotak
      decoration: BoxDecoration( // pengaturan warna dan sudut kotak
        color: TaniSewaColors.surfaceContainerLowest, // atur warna
        border: Border( // garis pinggir kotak
          top: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
        ),
      ),
      child: Row( // susun ke samping (kiri ke kanan)
        children: [ // isi komponen di dalamnya
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 0 // ikon pendukung
                  ? Icons.dashboard_rounded // jalankan perintah ini
                  : Icons.dashboard_outlined, // isi nilai untuk 
              label: 'Ringkasan', // tulisan pada tombol/label
              selected: currentIndex == 0, // isi nilai untuk selected
              onTap: () => onSelect(0), // aksi saat tombol ditekan atau diubah
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 1 // ikon pendukung
                  ? Icons.handyman_rounded // jalankan perintah ini
                  : Icons.handyman_outlined, // isi nilai untuk 
              label: 'Master Data', // tulisan pada tombol/label
              selected: currentIndex == 1, // isi nilai untuk selected
              onTap: () => onSelect(1), // aksi saat tombol ditekan atau diubah
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // siapkan variabel data
          Expanded( // isi sisa ruang yang masih kosong
            child: _NavTile( // komponen tunggal di dalamnya
              icon: currentIndex == 2 // ikon pendukung
                  ? Icons.verified_user_rounded // jalankan perintah ini
                  : Icons.verified_user_outlined, // isi nilai untuk 
              label: verifLabel, // tulisan pada tombol/label
              selected: currentIndex == 2, // isi nilai untuk selected
              onTap: () => onSelect(2), // aksi saat tombol ditekan atau diubah
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget { // cetakan data _NavTile
  final IconData icon; // siapkan variabel data
  final String label; // siapkan variabel data
  final bool selected; // siapkan variabel data
  final VoidCallback onTap; // siapkan variabel data

  const _NavTile({ // siapkan variabel data
    required this.icon, // data wajib yang diterima bagian ini
    required this.label, // data wajib yang diterima bagian ini
    required this.selected, // data wajib yang diterima bagian ini
    required this.onTap, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final fg = selected ? TaniSewaColors.primary : TaniSewaColors.onSurfaceVariant; // siapkan variabel fg
    final bg = selected ? TaniSewaColors.surfaceVariant : Colors.transparent; // siapkan variabel bg

    return Material( // kirim hasil baliknya
      color: bg, // atur warna
      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.symmetric(vertical: 6), // atur jarak di dalam kotak
          child: Column( // susun ke bawah (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
            children: [ // isi komponen di dalamnya
              Icon(icon, size: 22, color: fg), // gambar ikon
              const SizedBox(height: TaniSewaSpacing.gutterXs), // siapkan variabel data
              Text( // tulisan yang tampil di layar
                label, // jalankan perintah ini
                maxLines: 1, // isi nilai untuk maxLines
                overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                style: TaniSewaTextStyles.labelSm.copyWith(color: fg), // atur bentuk, ukuran, dan warna tulisan
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaniSewaPrimaryButton extends StatelessWidget { // cetakan data TaniSewaPrimaryButton
  final String label; // siapkan variabel data
  final IconData? icon; // siapkan variabel data
  final VoidCallback? onTap; // siapkan variabel data
  final bool expand; // siapkan variabel data
  final bool loading; // siapkan variabel data
  final EdgeInsetsGeometry padding; // siapkan variabel data
  final TextStyle? textStyle; // siapkan variabel data

  const TaniSewaPrimaryButton({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.label, // data wajib yang diterima bagian ini
    this.icon, // data wajib yang diterima bagian ini
    this.onTap, // data wajib yang diterima bagian ini
    this.expand = true, // data wajib yang diterima bagian ini
    this.loading = false, // data wajib yang diterima bagian ini
    this.padding = const EdgeInsets.symmetric( // data wajib yang diterima bagian ini
      horizontal: TaniSewaSpacing.gutterLg, // isi nilai untuk horizontal
      vertical: 12, // isi nilai untuk vertical
    ),
    this.textStyle, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final effectiveTap = loading ? null : onTap; // siapkan variabel effectiveTap
    final btn = Material( // siapkan variabel btn
      color: effectiveTap == null // atur warna
          ? TaniSewaColors.outlineVariant // jalankan perintah ini
          : TaniSewaColors.primary, // isi nilai untuk 
      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        onTap: effectiveTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: padding, // atur jarak di dalam kotak
          child: Row( // susun ke samping (kiri ke kanan)
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, // isi nilai untuk mainAxisSize
            mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              if (loading) ...[ // cek kondisi sebelum lanjut
                SizedBox( // kasih jarak spasi antar elemen
                  width: 16, // atur ukuran lebar atau tinggi
                  height: 16, // atur ukuran lebar atau tinggi
                  child: CircularProgressIndicator( // komponen tunggal di dalamnya
                    strokeWidth: 2, // isi nilai untuk strokeWidth
                    color: TaniSewaColors.onPrimary, // atur warna
                  ),
                ),
                const SizedBox(width: 8), // siapkan variabel data
              ] else if (icon != null) ...[ // jalankan perintah ini
                Icon(icon, size: 18, color: TaniSewaColors.onPrimary), // gambar ikon
                const SizedBox(width: 6), // siapkan variabel data
              ],
              if (expand) // cek kondisi sebelum lanjut
                Flexible( // biar teksnya gak kepotong di layar
                  child: Text( // tulisan yang tampil di layar
                    label, // jalankan perintah ini
                    textAlign: TextAlign.center, // isi nilai untuk textAlign
                    overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: TaniSewaColors.onPrimary, // atur warna
                    ),
                  ),
                )
              else // jalankan perintah ini
                Text( // tulisan yang tampil di layar
                  label, // jalankan perintah ini
                  textAlign: TextAlign.center, // isi nilai untuk textAlign
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onPrimary, // atur warna
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn; // kirim hasil baliknya
  }
}

class TaniSewaSecondaryButton extends StatelessWidget { // cetakan data TaniSewaSecondaryButton
  final String label; // siapkan variabel data
  final IconData? icon; // siapkan variabel data
  final IconData? trailingIcon; // siapkan variabel data
  final VoidCallback? onTap; // siapkan variabel data
  final bool expand; // siapkan variabel data
  final Color? textColor; // siapkan variabel data
  final EdgeInsetsGeometry padding; // siapkan variabel data
  final TextStyle? textStyle; // siapkan variabel data

  const TaniSewaSecondaryButton({ // siapkan variabel data
    super.key, // jalankan perintah ini
    required this.label, // data wajib yang diterima bagian ini
    this.icon, // data wajib yang diterima bagian ini
    this.trailingIcon, // data wajib yang diterima bagian ini
    this.onTap, // data wajib yang diterima bagian ini
    this.expand = true, // data wajib yang diterima bagian ini
    this.textColor, // data wajib yang diterima bagian ini
    this.padding = const EdgeInsets.symmetric( // data wajib yang diterima bagian ini
      horizontal: TaniSewaSpacing.gutterLg, // isi nilai untuk horizontal
      vertical: 10, // isi nilai untuk vertical
    ),
    this.textStyle, // data wajib yang diterima bagian ini
  });

  @override // ubah fungsi bawaan
  Widget build(BuildContext context) { // susun tampilan halaman ini
    final effectiveTextColor = textColor ?? TaniSewaColors.primary; // siapkan variabel effectiveTextColor
    final btn = Material( // siapkan variabel btn
      color: TaniSewaColors.surfaceContainerLow, // atur warna
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        side: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
      ),
      child: InkWell( // komponen tunggal di dalamnya
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        onTap: onTap, // aksi saat tombol ditekan atau diubah
        child: Padding( // beri jarak di sekeliling isi
          padding: padding, // atur jarak di dalam kotak
          child: Row( // susun ke samping (kiri ke kanan)
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, // isi nilai untuk mainAxisSize
            mainAxisAlignment: MainAxisAlignment.center, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              if (icon != null) ...[ // cek kalau datanya sudah ada
                Icon(icon, size: 18, color: effectiveTextColor), // gambar ikon
                const SizedBox(width: 6), // siapkan variabel data
              ],
              if (expand) // cek kondisi sebelum lanjut
                Flexible( // biar teksnya gak kepotong di layar
                  child: Text( // tulisan yang tampil di layar
                    label, // jalankan perintah ini
                    textAlign: TextAlign.center, // isi nilai untuk textAlign
                    overflow: TextOverflow.ellipsis, // isi nilai untuk overflow
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // atur bentuk, ukuran, dan warna tulisan
                      color: effectiveTextColor, // atur warna
                    ),
                  ),
                )
              else // jalankan perintah ini
                Text( // tulisan yang tampil di layar
                  label, // jalankan perintah ini
                  textAlign: TextAlign.center, // isi nilai untuk textAlign
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: effectiveTextColor, // atur warna
                  ),
                ),
              if (trailingIcon != null) ...[ // cek kalau datanya sudah ada
                const SizedBox(width: 4), // siapkan variabel data
                Icon(trailingIcon, size: 18, color: effectiveTextColor), // gambar ikon
              ],
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn; // kirim hasil baliknya
  }
}

Future<String> loadAssetAsBase64DataUri(String assetPath) async { // proses yang menunggu hasil dari server atau perangkat
  final byteData = await rootBundle.load(assetPath); // siapkan variabel byteData
  final bytes = byteData.buffer.asUint8List(); // siapkan variabel bytes
  return 'data:image/jpeg;base64,${base64Encode(bytes)}'; // kirim hasil baliknya
}

Future<String?> pickDevicePhotoAsDataUri( // proses yang menunggu hasil dari server atau perangkat
  BuildContext context, { // jalankan perintah ini
  bool preferCamera = false, // jalankan perintah ini
}) async { // jalankan perintah ini
  if (preferCamera) { // cek kondisi sebelum lanjut
    return openLiveCameraCapture(context); // kirim hasil baliknya
  }
  return pickSystemImageDataUri(preferCamera: false); // kirim hasil baliknya
}

Future<void> showFullImagePreviewDialog( // proses yang menunggu hasil dari server atau perangkat
  BuildContext context, { // jalankan perintah ini
  required String title, // data wajib yang diterima bagian ini
  required String imageSource, // data wajib yang diterima bagian ini
  String? caption, // jalankan perintah ini
}) { // jalankan perintah ini
  return showDialog<void>( // munculkan jendela pop-up
    context: context, // isi nilai untuk context
    builder: (ctx) => Dialog( // isi nilai untuk builder
      backgroundColor: TaniSewaColors.surfaceContainerLowest, // isi nilai untuk backgroundColor
      shape: RoundedRectangleBorder( // isi nilai untuk shape
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // bikin sudut kotak agak melengkung
      ),
      child: ConstrainedBox( // komponen tunggal di dalamnya
        constraints: const BoxConstraints(maxWidth: 420), // isi nilai untuk constraints
        child: Padding( // beri jarak di sekeliling isi
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // atur jarak di dalam kotak
          child: Column( // susun ke bawah (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // isi nilai untuk mainAxisSize
            crossAxisAlignment: CrossAxisAlignment.stretch, // atur posisi rata kiri/tengah/kanan
            children: [ // isi komponen di dalamnya
              Row( // susun ke samping (kiri ke kanan)
                children: [ // isi komponen di dalamnya
                  Expanded( // isi sisa ruang yang masih kosong
                    child: Text(title, style: TaniSewaTextStyles.titleLg), // tulisan yang tampil di layar
                  ),
                  IconButton( // jalankan perintah ini
                    icon: const Icon(Icons.close_rounded), // gambar ikon
                    onPressed: () => Navigator.pop(ctx), // tutup halaman ini dan kembali
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
              TaniSewaSmartImage( // tampilkan foto dari aset, base64, atau server
                source: imageSource, // isi nilai untuk source
                height: 300, // atur ukuran lebar atau tinggi
                borderRadius: TaniSewaRadius.md, // bikin sudut kotak agak melengkung
                fit: BoxFit.contain, // isi nilai untuk fit
                showBorder: true, // isi nilai untuk showBorder
              ),
              if (caption != null && caption.isNotEmpty) ...[ // cek kalau datanya sudah ada
                const SizedBox(height: TaniSewaSpacing.gutterSm), // siapkan variabel data
                Text( // tulisan yang tampil di layar
                  caption, // jalankan perintah ini
                  style: TaniSewaTextStyles.bodyMd.copyWith( // atur bentuk, ukuran, dan warna tulisan
                    color: TaniSewaColors.onSurfaceVariant, // atur warna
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
