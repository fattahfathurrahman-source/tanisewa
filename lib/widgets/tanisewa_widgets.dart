import 'dart:async'; // Import pustaka/modul dart:async
import 'dart:convert'; // Import pustaka/modul dart:convert

import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart
import 'package:flutter/services.dart'; // Import pustaka/modul package:flutter/services.dart

import '../models/tanisewa_models.dart'; // Import pustaka/modul ../models/tanisewa_models.dart
import '../routes/tanisewa_routes.dart'; // Import pustaka/modul ../routes/tanisewa_routes.dart
import '../services/photo_picker.dart'; // Import pustaka/modul ../services/photo_picker.dart
import '../services/tanisewa_api.dart'; // Import pustaka/modul ../services/tanisewa_api.dart
import '../state/tanisewa_state.dart'; // Import pustaka/modul ../state/tanisewa_state.dart
import '../theme/tanisewa_theme.dart'; // Import pustaka/modul ../theme/tanisewa_theme.dart

/// Responsive mobile viewport shell (`430px` centered frame on desktop/web,
/// full-bleed native screen on mobile devices).
class TaniSewaMobileShell extends StatefulWidget { // Definisi class TaniSewaMobileShell
  final Widget? header; // Inisialisasi nilai variabel
  final Widget body; // Inisialisasi nilai variabel
  final Widget? bottomBar; // Inisialisasi nilai variabel
  final bool centerVertically; // Inisialisasi nilai variabel

  const TaniSewaMobileShell({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    this.header, // Parameter properti yang diterima oleh class ini
    required this.body, // Parameter properti yang diterima oleh class ini
    this.bottomBar, // Parameter properti yang diterima oleh class ini
    this.centerVertically = false, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  State<TaniSewaMobileShell> createState() => _TaniSewaMobileShellState(); // Eksekusi pernyataan/properti program
}

class _TaniSewaMobileShellState extends State<TaniSewaMobileShell> { // Definisi class _TaniSewaMobileShellState
  String? _liveBannerText; // Eksekusi pernyataan/properti program
  Timer? _bannerTimer; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // Inisialisasi nilai scope
    final pending = scope?.notifier?.consumeNotification(); // Inisialisasi nilai pending
    if (pending != null) { // Pengecekan kondisi percabangan
      _bannerTimer?.cancel(); // Eksekusi pernyataan/properti program
      _liveBannerText = pending; // Eksekusi pernyataan/properti program
      _bannerTimer = Timer(const Duration(seconds: 4), () { // Eksekusi pernyataan/properti program
        if (mounted && _liveBannerText == pending) { // Pengecekan kondisi percabangan
          setState(() => _liveBannerText = null); // Perbarui state lokal dan gambar ulang tampilan layar
        }
      });
    }
  }

  @override // Menimpa (override) method bawaan class induk
  void dispose() { // Membersihkan controller/timer saat halaman ditutup
    _bannerTimer?.cancel(); // Eksekusi pernyataan/properti program
    super.dispose(); // Jalankan pembersihan bawaan State
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Scaffold( // Kembalikan struktur halaman Scaffold
      backgroundColor: TaniSewaColors.surfaceDim, // Eksekusi pernyataan/properti program
      body: LayoutBuilder( // Eksekusi pernyataan/properti program
        builder: (context, constraints) { // Eksekusi pernyataan/properti program
          final isWide = constraints.maxWidth > 500; // Inisialisasi nilai isWide
          final content = ColoredBox( // Inisialisasi nilai content
            color: TaniSewaColors.surface, // Pengaturan warna elemen
            child: SafeArea( // Widget anak di dalam pembungkus ini
              child: Column( // Susun widget anak secara vertikal (atas ke bawah)
                children: [ // Daftar widget anak di dalam tata letak ini
                  ?widget.header, // Eksekusi pernyataan/properti program
                  if (_liveBannerText != null) // Pengecekan kondisi percabangan
                    Container( // Wadah pembungkus dengan padding, warna latar, atau border
                      width: double.infinity, // Pengaturan ukuran lebar/tinggi elemen
                      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                        horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                        vertical: 8, // Eksekusi pernyataan/properti program
                      ),
                      color: TaniSewaColors.tertiaryContainer, // Pengaturan warna elemen
                      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
                        children: [ // Daftar widget anak di dalam tata letak ini
                          Icon( // Tampilkan ikon Material di layar
                            Icons.notifications_active_rounded, // Eksekusi pernyataan/properti program
                            size: 18, // Eksekusi pernyataan/properti program
                            color: TaniSewaColors.onTertiaryContainer, // Pengaturan warna elemen
                          ),
                          const SizedBox(width: 8), // Inisialisasi nilai variabel
                          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                            child: Text( // Tampilkan widget teks di layar
                              _liveBannerText!, // Eksekusi pernyataan/properti program
                              style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                                color: TaniSewaColors.onTertiaryContainer, // Pengaturan warna elemen
                              ),
                            ),
                          ),
                          InkWell( // Eksekusi pernyataan/properti program
                            onTap: () => setState(() => _liveBannerText = null), // Perbarui state lokal dan gambar ulang tampilan layar
                            child: Icon( // Tampilkan ikon Material di layar
                              Icons.close_rounded, // Eksekusi pernyataan/properti program
                              size: 16, // Eksekusi pernyataan/properti program
                              color: TaniSewaColors.onTertiaryContainer, // Pengaturan warna elemen
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: widget.centerVertically // Widget anak di dalam pembungkus ini
                        ? Center( // Eksekusi pernyataan/properti program
                            child: SingleChildScrollView( // Widget anak di dalam pembungkus ini
                              padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
                                horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
                                vertical: TaniSewaSpacing.gutterXl, // Eksekusi pernyataan/properti program
                              ),
                              child: widget.body, // Widget anak di dalam pembungkus ini
                            ),
                          )
                        : widget.body, // Eksekusi pernyataan/properti program
                  ),
                  ?widget.bottomBar, // Eksekusi pernyataan/properti program
                ],
              ),
            ),
          );

          if (!isWide) return content; // Pengecekan kondisi percabangan

          return Center( // Kembalikan hasil widget/nilai dari fungsi ini
            child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
              constraints: const BoxConstraints(maxWidth: 430), // Eksekusi pernyataan/properti program
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.surface, // Pengaturan warna elemen
                border: Border.symmetric( // Garis tepi pembungkus
                  vertical: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
                ),
                boxShadow: [ // Eksekusi pernyataan/properti program
                  BoxShadow( // Eksekusi pernyataan/properti program
                    color: Colors.black.withValues(alpha: 0.06), // Pengaturan warna elemen
                    blurRadius: 24, // Eksekusi pernyataan/properti program
                    offset: const Offset(0, 4), // Eksekusi pernyataan/properti program
                  ),
                ],
              ),
              child: content, // Widget anak di dalam pembungkus ini
            ),
          );
        },
      ),
    );
  }
}

/// Brand logo matching the Stitch leaf vector + `TaniSewa` display title.
class TaniSewaBrandLogo extends StatelessWidget { // Definisi class TaniSewaBrandLogo
  const TaniSewaBrandLogo({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Row( // Kembalikan hasil widget/nilai dari fungsi ini
      mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
      children: [ // Daftar widget anak di dalam tata letak ini
        Container( // Wadah pembungkus dengan padding, warna latar, atau border
          width: 44, // Pengaturan ukuran lebar/tinggi elemen
          height: 44, // Pengaturan ukuran lebar/tinggi elemen
          decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
            color: TaniSewaColors.primary, // Pengaturan warna elemen
            borderRadius: BorderRadius.circular(12), // Pembulatan sudut kotak
            boxShadow: [ // Eksekusi pernyataan/properti program
              BoxShadow( // Eksekusi pernyataan/properti program
                color: TaniSewaColors.primary.withValues(alpha: 0.18), // Pengaturan warna elemen
                blurRadius: 6, // Eksekusi pernyataan/properti program
                offset: const Offset(0, 2), // Eksekusi pernyataan/properti program
              ),
            ],
          ),
          alignment: Alignment.center, // Eksekusi pernyataan/properti program
          child: CustomPaint( // Widget anak di dalam pembungkus ini
            size: const Size(24, 24), // Eksekusi pernyataan/properti program
            painter: _LeafLogoPainter(), // Eksekusi pernyataan/properti program
          ),
        ),
        const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
        Text( // Tampilkan widget teks di layar
          'TaniSewa', // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.displayLgMobile, // Pengaturan gaya huruf, ukuran, dan warna teks
        ),
      ],
    );
  }
}

class _LeafLogoPainter extends CustomPainter { // Definisi class _LeafLogoPainter
  @override // Menimpa (override) method bawaan class induk
  void paint(Canvas canvas, Size size) { // Eksekusi pernyataan/properti program
    final paint = Paint() // Inisialisasi nilai paint
      ..color = TaniSewaColors.onPrimary // Eksekusi pernyataan/properti program
      ..style = PaintingStyle.stroke // Eksekusi pernyataan/properti program
      ..strokeWidth = 2.0 // Eksekusi pernyataan/properti program
      ..strokeCap = StrokeCap.round // Eksekusi pernyataan/properti program
      ..strokeJoin = StrokeJoin.round; // Eksekusi pernyataan/properti program

    final sx = size.width / 24.0; // Inisialisasi nilai sx
    final sy = size.height / 24.0; // Inisialisasi nilai sy

    final leaf = Path() // Inisialisasi nilai leaf
      ..moveTo(11 * sx, 20 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(6.5 * sx, 20 * sy, 4 * sx, 16.5 * sy, 4 * sx, 12.5 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(4 * sx, 8.8 * sy, 6.5 * sx, 6.7 * sy, 9.8 * sx, 6.1 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(15.5 * sx, 5 * sy, 17 * sx, 4.48 * sy, 19 * sx, 2 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(20 * sx, 4 * sy, 21 * sx, 6.18 * sy, 21 * sx, 10 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(21 * sx, 15.5 * sy, 16.22 * sx, 20 * sy, 11 * sx, 20 * sy); // Eksekusi pernyataan/properti program

    final stem = Path() // Inisialisasi nilai stem
      ..moveTo(2 * sx, 21 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(2 * sx, 18 * sy, 3.85 * sx, 15.64 * sy, 7.08 * sx, 15 * sy) // Eksekusi pernyataan/properti program
      ..cubicTo(9.5 * sx, 14.52 * sy, 12 * sx, 13 * sy, 13 * sx, 12 * sy); // Eksekusi pernyataan/properti program

    canvas.drawPath(leaf, paint); // Eksekusi pernyataan/properti program
    canvas.drawPath(stem, paint); // Eksekusi pernyataan/properti program
  }

  @override // Menimpa (override) method bawaan class induk
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false; // Eksekusi pernyataan/properti program
}

/// CORS-proof, memory-cached real photo renderer.
/// - Matches known master product photos directly to bundled `assets/images/` for instant display.
/// - Fetches dynamic XAMPP uploads (`uploads/bukti_bayar/...`, `uploads/kondisi/...`, `uploads/master/alat_...`)
///   via `media.php` bytes into an in-memory cache so real-time 2.5s polling never flickers.
/// - Uses real category photograph fallback if a custom product was saved without an image.
class TaniSewaSmartImage extends StatefulWidget { // Definisi class TaniSewaSmartImage
  final String source; // Inisialisasi nilai variabel
  final String? fallbackCategory; // Inisialisasi nilai variabel
  final double? width; // Inisialisasi nilai variabel
  final double? height; // Inisialisasi nilai variabel
  final double borderRadius; // Inisialisasi nilai variabel
  final BoxFit fit; // Inisialisasi nilai variabel
  final bool showBorder; // Inisialisasi nilai variabel

  const TaniSewaSmartImage({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.source, // Parameter properti yang diterima oleh class ini
    this.fallbackCategory, // Parameter properti yang diterima oleh class ini
    this.width, // Parameter properti yang diterima oleh class ini
    this.height, // Parameter properti yang diterima oleh class ini
    this.borderRadius = 0, // Parameter properti yang diterima oleh class ini
    this.fit = BoxFit.cover, // Parameter properti yang diterima oleh class ini
    this.showBorder = false, // Parameter properti yang diterima oleh class ini
  });

  static final Map<String, Uint8List> _byteCache = {}; // Eksekusi pernyataan/properti program

  static String categoryFallbackAsset(String? category) { // Eksekusi pernyataan/properti program
    final lower = (category ?? '').toLowerCase(); // Inisialisasi nilai lower
    if (lower.contains('irigasi')) return TaniSewaAssets.pompaAir; // Pengecekan kondisi percabangan
    if (lower.contains('panen')) return TaniSewaAssets.perontokPadi; // Pengecekan kondisi percabangan
    if (lower.contains('perawatan')) return TaniSewaAssets.sprayer; // Pengecekan kondisi percabangan
    return TaniSewaAssets.traktor; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  @override // Menimpa (override) method bawaan class induk
  State<TaniSewaSmartImage> createState() => _TaniSewaSmartImageState(); // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
}

class _TaniSewaSmartImageState extends State<TaniSewaSmartImage> { // Definisi class _TaniSewaSmartImageState
  Uint8List? _networkBytes; // Eksekusi pernyataan/properti program
  bool _loadingNetwork = false; // Eksekusi pernyataan/properti program
  String? _loadedUrl; // Eksekusi pernyataan/properti program

  @override // Menimpa (override) method bawaan class induk
  void didChangeDependencies() { // Eksekusi pernyataan/properti program
    super.didChangeDependencies(); // Eksekusi pernyataan/properti program
    _ensureLoaded(); // Eksekusi pernyataan/properti program
  }

  @override // Menimpa (override) method bawaan class induk
  void didUpdateWidget(covariant TaniSewaSmartImage oldWidget) { // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
    super.didUpdateWidget(oldWidget); // Eksekusi pernyataan/properti program
    if (oldWidget.source != widget.source) { // Pengecekan kondisi percabangan
      _ensureLoaded(); // Eksekusi pernyataan/properti program
    }
  }

  Uint8List? _decodeDataUri(String uri) { // Eksekusi pernyataan/properti program
    final comma = uri.indexOf(','); // Inisialisasi nilai comma
    if (comma < 0) return null; // Pengecekan kondisi percabangan
    try { // Blok eksekusi yang dijaga agar error bisa ditangani
      return base64Decode(uri.substring(comma + 1)); // Kembalikan hasil widget/nilai dari fungsi ini
    } catch (_) { // Tangani error jika proses di dalam try gagal
      return null; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  void _ensureLoaded() { // Eksekusi pernyataan/properti program
    final raw = widget.source.trim(); // Inisialisasi nilai raw
    if (raw.isEmpty || // Pengecekan kondisi percabangan
        raw.startsWith('data:image') || // Eksekusi pernyataan/properti program
        raw.startsWith('assets/') || // Eksekusi pernyataan/properti program
        TaniSewaAssets.matchBundledAsset(raw) != null) { // Eksekusi pernyataan/properti program
      return; // Eksekusi pernyataan/properti program
    }

    final scope = context.dependOnInheritedWidgetOfExactType<TaniSewaScope>(); // Inisialisasi nilai scope
    final TaniSewaApiClient? api = scope?.notifier?.api; // Inisialisasi nilai api
    final resolvedUrl = api != null ? api.resolveMediaUrl(raw) : raw; // Inisialisasi nilai resolvedUrl
    if (resolvedUrl.isEmpty || !resolvedUrl.startsWith('http')) return; // Pengecekan kondisi percabangan

    final cached = TaniSewaSmartImage._byteCache[resolvedUrl]; // Inisialisasi nilai cached
    if (cached != null) { // Pengecekan kondisi percabangan
      if (_networkBytes != cached || _loadedUrl != resolvedUrl) { // Pengecekan kondisi percabangan
        setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
          _networkBytes = cached; // Eksekusi pernyataan/properti program
          _loadedUrl = resolvedUrl; // Eksekusi pernyataan/properti program
          _loadingNetwork = false; // Eksekusi pernyataan/properti program
        });
      }
      return; // Eksekusi pernyataan/properti program
    }

    if (_loadingNetwork && _loadedUrl == resolvedUrl) return; // Pengecekan kondisi percabangan
    _loadedUrl = resolvedUrl; // Eksekusi pernyataan/properti program
    _loadingNetwork = true; // Eksekusi pernyataan/properti program

    final client = api ?? TaniSewaApiClient(); // Inisialisasi nilai client
    client.fetchImageBytes(resolvedUrl).then((bytes) { // Eksekusi pernyataan/properti program
      if (!mounted || _loadedUrl != resolvedUrl) return; // Pengecekan kondisi percabangan
      if (bytes != null && bytes.isNotEmpty) { // Pengecekan kondisi percabangan
        TaniSewaSmartImage._byteCache[resolvedUrl] = bytes; // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
      }
      setState(() { // Perbarui state lokal dan gambar ulang tampilan layar
        _networkBytes = bytes; // Eksekusi pernyataan/properti program
        _loadingNetwork = false; // Eksekusi pernyataan/properti program
      });
    });
  }

  Widget _buildRealFallback() { // Fungsi pembangun komponen UI
    final fallbackAsset = // Inisialisasi nilai fallbackAsset
        TaniSewaSmartImage.categoryFallbackAsset(widget.fallbackCategory); // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
    return Image.asset( // Kembalikan hasil widget/nilai dari fungsi ini
      fallbackAsset, // Eksekusi pernyataan/properti program
      width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
      height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
      fit: widget.fit, // Eksekusi pernyataan/properti program
      gaplessPlayback: true, // Eksekusi pernyataan/properti program
    );
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final raw = widget.source.trim(); // Inisialisasi nilai raw
    final matchedBundled = TaniSewaAssets.matchBundledAsset(raw); // Inisialisasi nilai matchedBundled

    Widget img; // Fungsi pembangun komponen UI
    if (matchedBundled != null) { // Pengecekan kondisi percabangan
      img = Image.asset( // Eksekusi pernyataan/properti program
        matchedBundled, // Eksekusi pernyataan/properti program
        width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
        height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
        fit: widget.fit, // Eksekusi pernyataan/properti program
        gaplessPlayback: true, // Eksekusi pernyataan/properti program
        errorBuilder: (_, _, _) => _buildRealFallback(), // Eksekusi pernyataan/properti program
      );
    } else if (raw.startsWith('assets/')) { // Pengecekan kondisi percabangan
      img = Image.asset( // Eksekusi pernyataan/properti program
        raw, // Eksekusi pernyataan/properti program
        width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
        height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
        fit: widget.fit, // Eksekusi pernyataan/properti program
        gaplessPlayback: true, // Eksekusi pernyataan/properti program
        errorBuilder: (_, _, _) => _buildRealFallback(), // Eksekusi pernyataan/properti program
      );
    } else if (raw.startsWith('data:image')) { // Pengecekan kondisi percabangan
      final bytes = _decodeDataUri(raw); // Inisialisasi nilai bytes
      img = bytes != null // Eksekusi pernyataan/properti program
          ? Image.memory( // Eksekusi pernyataan/properti program
              bytes, // Eksekusi pernyataan/properti program
              width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
              height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
              fit: widget.fit, // Eksekusi pernyataan/properti program
              gaplessPlayback: true, // Eksekusi pernyataan/properti program
              errorBuilder: (_, _, _) => _buildRealFallback(), // Eksekusi pernyataan/properti program
            )
          : _buildRealFallback(); // Eksekusi pernyataan/properti program
    } else if (_networkBytes != null) { // Pengecekan kondisi percabangan
      img = Image.memory( // Eksekusi pernyataan/properti program
        _networkBytes!, // Eksekusi pernyataan/properti program
        width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
        height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
        fit: widget.fit, // Eksekusi pernyataan/properti program
        gaplessPlayback: true, // Eksekusi pernyataan/properti program
        errorBuilder: (_, _, _) => _buildRealFallback(), // Eksekusi pernyataan/properti program
      );
    } else if (_loadingNetwork) { // Pengecekan kondisi percabangan
      img = Container( // Wadah pembungkus dengan padding, warna latar, atau border
        width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
        height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
        alignment: Alignment.center, // Eksekusi pernyataan/properti program
        child: SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
          width: 20, // Pengaturan ukuran lebar/tinggi elemen
          height: 20, // Pengaturan ukuran lebar/tinggi elemen
          child: CircularProgressIndicator( // Widget anak di dalam pembungkus ini
            strokeWidth: 2, // Eksekusi pernyataan/properti program
            color: TaniSewaColors.primary, // Pengaturan warna elemen
          ),
        ),
      );
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      img = _buildRealFallback(); // Eksekusi pernyataan/properti program
    }

    Widget clipped = ClipRRect( // Fungsi pembangun komponen UI
      borderRadius: BorderRadius.circular(widget.borderRadius), // Pembulatan sudut kotak
      child: img, // Widget anak di dalam pembungkus ini
    );

    if (widget.showBorder) { // Pengecekan kondisi percabangan
      clipped = Container( // Wadah pembungkus dengan padding, warna latar, atau border
        width: widget.width, // Pengaturan ukuran lebar/tinggi elemen
        height: widget.height, // Pengaturan ukuran lebar/tinggi elemen
        decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
          borderRadius: BorderRadius.circular(widget.borderRadius), // Pembulatan sudut kotak
          border: Border.all(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
        child: ClipRRect( // Widget anak di dalam pembungkus ini
          borderRadius: BorderRadius.circular( // Pembulatan sudut kotak
            widget.borderRadius > 1 ? widget.borderRadius - 1 : 0, // Eksekusi pernyataan/properti program
          ),
          child: img, // Widget anak di dalam pembungkus ini
        ),
      );
    }

    return clipped; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

class TaniSewaCircleIconButton extends StatelessWidget { // Definisi class TaniSewaCircleIconButton
  final IconData icon; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel
  final String tooltip; // Inisialisasi nilai variabel
  final Color? iconColor; // Inisialisasi nilai variabel
  final int badgeCount; // Inisialisasi nilai variabel

  const TaniSewaCircleIconButton({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.icon, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
    required this.tooltip, // Parameter properti yang diterima oleh class ini
    this.iconColor, // Parameter properti yang diterima oleh class ini
    this.badgeCount = 0, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final effectiveColor = iconColor ?? TaniSewaColors.onSurface; // Inisialisasi nilai effectiveColor
    final button = Tooltip( // Inisialisasi nilai button
      message: tooltip, // Eksekusi pernyataan/properti program
      child: Material( // Widget anak di dalam pembungkus ini
        color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
        shape: const CircleBorder(), // Eksekusi pernyataan/properti program
        child: InkWell( // Widget anak di dalam pembungkus ini
          customBorder: const CircleBorder(), // Eksekusi pernyataan/properti program
          onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
          child: SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
            width: 40, // Pengaturan ukuran lebar/tinggi elemen
            height: 40, // Pengaturan ukuran lebar/tinggi elemen
            child: Icon(icon, size: 20, color: effectiveColor), // Tampilkan ikon Material di layar
          ),
        ),
      ),
    );

    if (badgeCount <= 0) return button; // Pengecekan kondisi percabangan

    final badgeText = badgeCount > 99 ? '99+' : '$badgeCount'; // Inisialisasi nilai badgeText
    return Stack( // Kembalikan hasil widget/nilai dari fungsi ini
      clipBehavior: Clip.none, // Eksekusi pernyataan/properti program
      children: [ // Daftar widget anak di dalam tata letak ini
        button, // Eksekusi pernyataan/properti program
        Positioned( // Eksekusi pernyataan/properti program
          top: -2, // Eksekusi pernyataan/properti program
          right: -2, // Eksekusi pernyataan/properti program
          child: IgnorePointer( // Widget anak di dalam pembungkus ini
            child: Container( // Wadah pembungkus dengan padding, warna latar, atau border
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18), // Eksekusi pernyataan/properti program
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), // Pengaturan jarak isi di dalam elemen
              decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
                color: TaniSewaColors.error, // Pengaturan warna elemen
                borderRadius: BorderRadius.circular(TaniSewaRadius.full), // Pembulatan sudut kotak
                border: Border.all( // Garis tepi pembungkus
                  color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
                  width: 1.5, // Pengaturan ukuran lebar/tinggi elemen
                ),
              ),
              alignment: Alignment.center, // Eksekusi pernyataan/properti program
              child: Text( // Tampilkan widget teks di layar
                badgeText, // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                  fontSize: 10, // Eksekusi pernyataan/properti program
                  height: 1.1, // Pengaturan ukuran lebar/tinggi elemen
                  color: TaniSewaColors.onError, // Pengaturan warna elemen
                  fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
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
class TaniSewaChatIconButton extends StatelessWidget { // Definisi class TaniSewaChatIconButton
  final String? tooltip; // Inisialisasi nilai variabel
  final Object? routeArguments; // Inisialisasi nilai variabel

  const TaniSewaChatIconButton({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    this.tooltip, // Parameter properti yang diterima oleh class ini
    this.routeArguments, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final state = TaniSewaScope.of(context); // Ambil akses state global TaniSewaState
    final unreplied = state.unrepliedChatCount; // Inisialisasi nilai unreplied
    final defaultTip = state.currentUser?.role == UserRole.admin // Inisialisasi nilai defaultTip
        ? 'Chat Konsultasi Penyewa' // Eksekusi pernyataan/properti program
        : 'Chat Admin'; // Eksekusi pernyataan/properti program

    return TaniSewaCircleIconButton( // Kembalikan hasil widget/nilai dari fungsi ini
      icon: unreplied > 0 ? Icons.mark_chat_unread_rounded : Icons.chat_outlined, // Ikon pendukung pada komponen
      tooltip: unreplied > 0 // Eksekusi pernyataan/properti program
          ? '${tooltip ?? defaultTip} ($unreplied belum dibalas)' // Eksekusi pernyataan/properti program
          : (tooltip ?? defaultTip), // Eksekusi pernyataan/properti program
      iconColor: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
      badgeCount: unreplied, // Eksekusi pernyataan/properti program
      onTap: () => Navigator.pushNamed( // Navigasi berpindah ke halaman tujuan
        context, // Eksekusi pernyataan/properti program
        TaniSewaRoutes.chat, // Eksekusi pernyataan/properti program
        arguments: routeArguments, // Eksekusi pernyataan/properti program
      ),
    );
  }
}

class TaniSewaProfileIconButton extends StatelessWidget { // Definisi class TaniSewaProfileIconButton
  const TaniSewaProfileIconButton({super.key}); // Inisialisasi nilai variabel

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return TaniSewaCircleIconButton( // Kembalikan hasil widget/nilai dari fungsi ini
      icon: Icons.person_outline_rounded, // Ikon pendukung pada komponen
      tooltip: 'Profil & Pengaturan', // Eksekusi pernyataan/properti program
      onTap: () => Navigator.pushNamed(context, TaniSewaRoutes.profil), // Navigasi berpindah ke halaman tujuan
    );
  }
}

class TaniSewaTopBar extends StatelessWidget { // Definisi class TaniSewaTopBar
  final String title; // Inisialisasi nilai variabel
  final String? subtitle; // Inisialisasi nilai variabel
  final Color? subtitleColor; // Inisialisasi nilai variabel
  final bool monoSubtitle; // Inisialisasi nilai variabel
  final VoidCallback? onBack; // Inisialisasi nilai variabel
  final List<Widget> actions; // Inisialisasi nilai variabel

  const TaniSewaTopBar({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.title, // Parameter properti yang diterima oleh class ini
    this.subtitle, // Parameter properti yang diterima oleh class ini
    this.subtitleColor, // Parameter properti yang diterima oleh class ini
    this.monoSubtitle = false, // Parameter properti yang diterima oleh class ini
    this.onBack, // Parameter properti yang diterima oleh class ini
    this.actions = const [], // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
        horizontal: TaniSewaSpacing.pageMargin, // Eksekusi pernyataan/properti program
        vertical: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
      ),
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
        border: Border( // Garis tepi pembungkus
          bottom: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          if (onBack != null) ...[ // Pengecekan kondisi percabangan
            TaniSewaCircleIconButton( // Eksekusi pernyataan/properti program
              icon: Icons.arrow_back_rounded, // Ikon pendukung pada komponen
              tooltip: 'Kembali', // Eksekusi pernyataan/properti program
              onTap: onBack!, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
            const SizedBox(width: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
          ],
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: Column( // Susun widget anak secara vertikal (atas ke bawah)
              crossAxisAlignment: CrossAxisAlignment.start, // Pengaturan perataan posisi elemen anak
              mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
              children: [ // Daftar widget anak di dalam tata letak ini
                Text(title, style: TaniSewaTextStyles.titleLg), // Tampilkan widget teks di layar
                if (subtitle != null) // Pengecekan kondisi percabangan
                  Text( // Tampilkan widget teks di layar
                    subtitle!, // Eksekusi pernyataan/properti program
                    style: (monoSubtitle // Pengaturan gaya huruf, ukuran, dan warna teks
                            ? TaniSewaTextStyles.monoMd // Eksekusi pernyataan/properti program
                            : TaniSewaTextStyles.labelSm.copyWith( // Eksekusi pernyataan/properti program
                                fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
                              ))
                        .copyWith( // Eksekusi pernyataan/properti program
                      color: subtitleColor ?? TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
                    ),
                  ),
              ],
            ),
          ),
          for (int i = 0; i < actions.length; i++) ...[ // Perulangan untuk memproses setiap item dalam daftar
            if (i > 0) const SizedBox(width: TaniSewaSpacing.gutterXs), // Pengecekan kondisi percabangan
            actions[i], // Eksekusi pernyataan/properti program
          ],
        ],
      ),
    );
  }
}

enum BadgeTone { warning, active, success, error, neutral } // Definisi enum pilihan BadgeTone

class TaniSewaBadge extends StatelessWidget { // Definisi class TaniSewaBadge
  final String label; // Inisialisasi nilai variabel
  final BadgeTone tone; // Inisialisasi nilai variabel

  const TaniSewaBadge({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.tone, // Parameter properti yang diterima oleh class ini
  });

  factory TaniSewaBadge.forTxStatus(TxStatus status) { // Label badge status berwarna
    switch (status) { // Percabangan nilai menggunakan switch
      case TxStatus.belumBayar: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'Belum Bayar', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.warning, // Eksekusi pernyataan/properti program
        );
      case TxStatus.menungguVerifikasi: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'Menunggu Verifikasi', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.warning, // Eksekusi pernyataan/properti program
        );
      case TxStatus.dipesan: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge(label: 'dipesan', tone: BadgeTone.warning); // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.disewa: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge(label: 'disewa', tone: BadgeTone.active); // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.menungguDenda: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'Menunggu Bayar Denda', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.error, // Eksekusi pernyataan/properti program
        );
      case TxStatus.verifikasiDenda: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'Verifikasi Denda', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.warning, // Eksekusi pernyataan/properti program
        );
      case TxStatus.dikembalikan: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'dikembalikan', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.success, // Eksekusi pernyataan/properti program
        );
      case TxStatus.ditolak: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge(label: 'Ditolak', tone: BadgeTone.error); // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dibatalkan: // Kasus nilai yang diperiksa pada switch
        return const TaniSewaBadge( // Kembalikan hasil widget/nilai dari fungsi ini
          label: 'Dibatalkan', // Teks label yang ditampilkan pada komponen
          tone: BadgeTone.neutral, // Eksekusi pernyataan/properti program
        );
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    Color bg; // Eksekusi pernyataan/properti program
    Color fg; // Eksekusi pernyataan/properti program
    switch (tone) { // Percabangan nilai menggunakan switch
      case BadgeTone.warning: // Kasus nilai yang diperiksa pada switch
        bg = TaniSewaColors.warningContainer; // Eksekusi pernyataan/properti program
        fg = TaniSewaColors.onWarningContainer; // Eksekusi pernyataan/properti program
      case BadgeTone.active: // Kasus nilai yang diperiksa pada switch
        bg = TaniSewaColors.tertiaryContainer; // Eksekusi pernyataan/properti program
        fg = TaniSewaColors.onTertiaryContainer; // Eksekusi pernyataan/properti program
      case BadgeTone.success: // Kasus nilai yang diperiksa pada switch
        bg = TaniSewaColors.successContainer; // Eksekusi pernyataan/properti program
        fg = TaniSewaColors.onSuccessContainer; // Eksekusi pernyataan/properti program
      case BadgeTone.error: // Kasus nilai yang diperiksa pada switch
        bg = TaniSewaColors.errorContainer; // Eksekusi pernyataan/properti program
        fg = TaniSewaColors.onErrorContainer; // Eksekusi pernyataan/properti program
      case BadgeTone.neutral: // Kasus nilai yang diperiksa pada switch
        bg = TaniSewaColors.surfaceContainerLow; // Eksekusi pernyataan/properti program
        fg = TaniSewaColors.onSurfaceVariant; // Eksekusi pernyataan/properti program
    }

    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.symmetric( // Pengaturan jarak isi di dalam elemen
        horizontal: TaniSewaSpacing.gutterSm, // Eksekusi pernyataan/properti program
        vertical: TaniSewaSpacing.gutterXs, // Eksekusi pernyataan/properti program
      ),
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: bg, // Pengaturan warna elemen
        borderRadius: BorderRadius.circular(TaniSewaRadius.full), // Pembulatan sudut kotak
      ),
      child: Text( // Tampilkan widget teks di layar
        label, // Eksekusi pernyataan/properti program
        style: TaniSewaTextStyles.labelSm.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
          color: fg, // Pengaturan warna elemen
          fontFeatures: TaniSewaTextStyles.tabular, // Eksekusi pernyataan/properti program
        ),
      ),
    );
  }
}

class TaniSewaStatusStepper extends StatelessWidget { // Definisi class TaniSewaStatusStepper
  final TxStatus status; // Inisialisasi nilai variabel

  const TaniSewaStatusStepper({super.key, required this.status}); // Inisialisasi nilai variabel

  int get _stageIndex { // Eksekusi pernyataan/properti program
    switch (status) { // Percabangan nilai menggunakan switch
      case TxStatus.belumBayar: // Kasus nilai yang diperiksa pada switch
      case TxStatus.menungguVerifikasi: // Kasus nilai yang diperiksa pada switch
      case TxStatus.ditolak: // Kasus nilai yang diperiksa pada switch
      case TxStatus.dibatalkan: // Kasus nilai yang diperiksa pada switch
        return -1; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dipesan: // Kasus nilai yang diperiksa pada switch
        return 0; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.disewa: // Kasus nilai yang diperiksa pada switch
      case TxStatus.menungguDenda: // Kasus nilai yang diperiksa pada switch
      case TxStatus.verifikasiDenda: // Kasus nilai yang diperiksa pada switch
        return 1; // Kembalikan hasil widget/nilai dari fungsi ini
      case TxStatus.dikembalikan: // Kasus nilai yang diperiksa pada switch
        return 2; // Kembalikan hasil widget/nilai dari fungsi ini
    }
  }

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          Expanded(child: _buildStep(0, 'dipesan')), // Perluas widget anak mengisi sisa ruang yang tersedia
          Expanded(child: _buildStep(1, 'disewa')), // Perluas widget anak mengisi sisa ruang yang tersedia
          Expanded(child: _buildStep(2, 'dikembalikan')), // Perluas widget anak mengisi sisa ruang yang tersedia
        ],
      ),
    );
  }

  Widget _buildStep(int index, String label) { // Fungsi pembangun komponen UI
    final currentIdx = _stageIndex; // Inisialisasi nilai currentIdx
    final bool isCompleted = // Inisialisasi nilai isCompleted
        currentIdx >= 0 && (index < currentIdx || status == TxStatus.dikembalikan); // Eksekusi pernyataan/properti program
    final bool isCurrent = // Inisialisasi nilai isCurrent
        currentIdx >= 0 && index == currentIdx && status != TxStatus.dikembalikan; // Eksekusi pernyataan/properti program

    IconData icon; // Eksekusi pernyataan/properti program
    Color iconColor; // Eksekusi pernyataan/properti program
    Color textColor; // Eksekusi pernyataan/properti program

    if (isCompleted) { // Pengecekan kondisi percabangan
      icon = Icons.check_circle_rounded; // Eksekusi pernyataan/properti program
      iconColor = TaniSewaColors.success; // Eksekusi pernyataan/properti program
      textColor = TaniSewaColors.onSurface; // Eksekusi pernyataan/properti program
    } else if (isCurrent) { // Pengecekan kondisi percabangan
      icon = Icons.radio_button_checked_rounded; // Eksekusi pernyataan/properti program
      iconColor = TaniSewaColors.tertiary; // Eksekusi pernyataan/properti program
      textColor = TaniSewaColors.tertiary; // Eksekusi pernyataan/properti program
    } else { // Cabang alternatif jika kondisi di atas tidak terpenuhi
      icon = Icons.radio_button_unchecked_rounded; // Eksekusi pernyataan/properti program
      iconColor = TaniSewaColors.onSurfaceVariant; // Eksekusi pernyataan/properti program
      textColor = TaniSewaColors.onSurfaceVariant; // Eksekusi pernyataan/properti program
    }

    return Column( // Kembalikan hasil widget/nilai dari fungsi ini
      mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
      children: [ // Daftar widget anak di dalam tata letak ini
        Icon(icon, size: 18, color: iconColor), // Tampilkan ikon Material di layar
        const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
        Text( // Tampilkan widget teks di layar
          label, // Eksekusi pernyataan/properti program
          textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
          style: TaniSewaTextStyles.labelSm.copyWith(color: textColor), // Pengaturan gaya huruf, ukuran, dan warna teks
        ),
      ],
    );
  }
}

class TaniSewaPenyewaBottomNav extends StatelessWidget { // Definisi class TaniSewaPenyewaBottomNav
  final int currentIndex; // Inisialisasi nilai variabel
  final int cartCount; // Inisialisasi nilai variabel
  final ValueChanged<int> onSelect; // Inisialisasi nilai variabel

  const TaniSewaPenyewaBottomNav({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.currentIndex, // Parameter properti yang diterima oleh class ini
    required this.cartCount, // Parameter properti yang diterima oleh class ini
    required this.onSelect, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
        border: Border( // Garis tepi pembungkus
          top: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 0 // Ikon pendukung pada komponen
                  ? Icons.storefront_rounded // Eksekusi pernyataan/properti program
                  : Icons.storefront_outlined, // Eksekusi pernyataan/properti program
              label: 'Katalog', // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 0, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(0), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 1 // Ikon pendukung pada komponen
                  ? Icons.shopping_cart_rounded // Eksekusi pernyataan/properti program
                  : Icons.shopping_cart_outlined, // Eksekusi pernyataan/properti program
              label: 'Sewa ($cartCount)', // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 1, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(1), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 2 // Ikon pendukung pada komponen
                  ? Icons.receipt_long_rounded // Eksekusi pernyataan/properti program
                  : Icons.receipt_long_outlined, // Eksekusi pernyataan/properti program
              label: 'Riwayat', // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 2, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(2), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
        ],
      ),
    );
  }
}

class TaniSewaAdminBottomNav extends StatelessWidget { // Definisi class TaniSewaAdminBottomNav
  final int currentIndex; // Inisialisasi nilai variabel
  final int badgeCount; // Inisialisasi nilai variabel
  final ValueChanged<int> onSelect; // Inisialisasi nilai variabel

  const TaniSewaAdminBottomNav({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.currentIndex, // Parameter properti yang diterima oleh class ini
    this.badgeCount = 0, // Parameter properti yang diterima oleh class ini
    required this.onSelect, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final verifLabel = // Inisialisasi nilai verifLabel
        badgeCount > 0 ? 'Verifikasi ($badgeCount)' : 'Verifikasi'; // Eksekusi pernyataan/properti program
    return Container( // Kembalikan hasil widget/nilai dari fungsi ini
      padding: const EdgeInsets.all(TaniSewaSpacing.gutterSm), // Pengaturan jarak isi di dalam elemen
      decoration: BoxDecoration( // Dekorasi kotak (warna latar, sudut melengkung, garis tepi)
        color: TaniSewaColors.surfaceContainerLowest, // Pengaturan warna elemen
        border: Border( // Garis tepi pembungkus
          top: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
      ),
      child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
        children: [ // Daftar widget anak di dalam tata letak ini
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 0 // Ikon pendukung pada komponen
                  ? Icons.dashboard_rounded // Eksekusi pernyataan/properti program
                  : Icons.dashboard_outlined, // Eksekusi pernyataan/properti program
              label: 'Ringkasan', // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 0, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(0), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 1 // Ikon pendukung pada komponen
                  ? Icons.handyman_rounded // Eksekusi pernyataan/properti program
                  : Icons.handyman_outlined, // Eksekusi pernyataan/properti program
              label: 'Master Data', // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 1, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(1), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
          const SizedBox(width: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
          Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
            child: _NavTile( // Widget anak di dalam pembungkus ini
              icon: currentIndex == 2 // Ikon pendukung pada komponen
                  ? Icons.verified_user_rounded // Eksekusi pernyataan/properti program
                  : Icons.verified_user_outlined, // Eksekusi pernyataan/properti program
              label: verifLabel, // Teks label yang ditampilkan pada komponen
              selected: currentIndex == 2, // Eksekusi pernyataan/properti program
              onTap: () => onSelect(2), // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget { // Definisi class _NavTile
  final IconData icon; // Inisialisasi nilai variabel
  final String label; // Inisialisasi nilai variabel
  final bool selected; // Inisialisasi nilai variabel
  final VoidCallback onTap; // Inisialisasi nilai variabel

  const _NavTile({ // Inisialisasi nilai variabel
    required this.icon, // Parameter properti yang diterima oleh class ini
    required this.label, // Parameter properti yang diterima oleh class ini
    required this.selected, // Parameter properti yang diterima oleh class ini
    required this.onTap, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final fg = selected ? TaniSewaColors.primary : TaniSewaColors.onSurfaceVariant; // Inisialisasi nilai fg
    final bg = selected ? TaniSewaColors.surfaceVariant : Colors.transparent; // Inisialisasi nilai bg

    return Material( // Kembalikan hasil widget/nilai dari fungsi ini
      color: bg, // Pengaturan warna elemen
      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.symmetric(vertical: 6), // Pengaturan jarak isi di dalam elemen
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
            children: [ // Daftar widget anak di dalam tata letak ini
              Icon(icon, size: 22, color: fg), // Tampilkan ikon Material di layar
              const SizedBox(height: TaniSewaSpacing.gutterXs), // Inisialisasi nilai variabel
              Text( // Tampilkan widget teks di layar
                label, // Eksekusi pernyataan/properti program
                maxLines: 1, // Eksekusi pernyataan/properti program
                overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                style: TaniSewaTextStyles.labelSm.copyWith(color: fg), // Pengaturan gaya huruf, ukuran, dan warna teks
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaniSewaPrimaryButton extends StatelessWidget { // Definisi class TaniSewaPrimaryButton
  final String label; // Inisialisasi nilai variabel
  final IconData? icon; // Inisialisasi nilai variabel
  final VoidCallback? onTap; // Inisialisasi nilai variabel
  final bool expand; // Inisialisasi nilai variabel
  final bool loading; // Inisialisasi nilai variabel
  final EdgeInsetsGeometry padding; // Inisialisasi nilai variabel
  final TextStyle? textStyle; // Inisialisasi nilai variabel

  const TaniSewaPrimaryButton({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.label, // Parameter properti yang diterima oleh class ini
    this.icon, // Parameter properti yang diterima oleh class ini
    this.onTap, // Parameter properti yang diterima oleh class ini
    this.expand = true, // Parameter properti yang diterima oleh class ini
    this.loading = false, // Parameter properti yang diterima oleh class ini
    this.padding = const EdgeInsets.symmetric( // Parameter properti yang diterima oleh class ini
      horizontal: TaniSewaSpacing.gutterLg, // Eksekusi pernyataan/properti program
      vertical: 12, // Eksekusi pernyataan/properti program
    ),
    this.textStyle, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final effectiveTap = loading ? null : onTap; // Inisialisasi nilai effectiveTap
    final btn = Material( // Inisialisasi nilai btn
      color: effectiveTap == null // Pengaturan warna elemen
          ? TaniSewaColors.outlineVariant // Eksekusi pernyataan/properti program
          : TaniSewaColors.primary, // Eksekusi pernyataan/properti program
      borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        onTap: effectiveTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: padding, // Pengaturan jarak isi di dalam elemen
          child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, // Eksekusi pernyataan/properti program
            mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              if (loading) ...[ // Pengecekan kondisi percabangan
                SizedBox( // Beri jarak/ukuran spasi tetap antar elemen
                  width: 16, // Pengaturan ukuran lebar/tinggi elemen
                  height: 16, // Pengaturan ukuran lebar/tinggi elemen
                  child: CircularProgressIndicator( // Widget anak di dalam pembungkus ini
                    strokeWidth: 2, // Eksekusi pernyataan/properti program
                    color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                  ),
                ),
                const SizedBox(width: 8), // Inisialisasi nilai variabel
              ] else if (icon != null) ...[ // Eksekusi pernyataan/properti program
                Icon(icon, size: 18, color: TaniSewaColors.onPrimary), // Tampilkan ikon Material di layar
                const SizedBox(width: 6), // Inisialisasi nilai variabel
              ],
              if (expand) // Pengecekan kondisi percabangan
                Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
                  child: Text( // Tampilkan widget teks di layar
                    label, // Eksekusi pernyataan/properti program
                    textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                    overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                    ),
                  ),
                )
              else // Eksekusi pernyataan/properti program
                Text( // Tampilkan widget teks di layar
                  label, // Eksekusi pernyataan/properti program
                  textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onPrimary, // Pengaturan warna elemen
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

class TaniSewaSecondaryButton extends StatelessWidget { // Definisi class TaniSewaSecondaryButton
  final String label; // Inisialisasi nilai variabel
  final IconData? icon; // Inisialisasi nilai variabel
  final IconData? trailingIcon; // Inisialisasi nilai variabel
  final VoidCallback? onTap; // Inisialisasi nilai variabel
  final bool expand; // Inisialisasi nilai variabel
  final Color? textColor; // Inisialisasi nilai variabel
  final EdgeInsetsGeometry padding; // Inisialisasi nilai variabel
  final TextStyle? textStyle; // Inisialisasi nilai variabel

  const TaniSewaSecondaryButton({ // Inisialisasi nilai variabel
    super.key, // Eksekusi pernyataan/properti program
    required this.label, // Parameter properti yang diterima oleh class ini
    this.icon, // Parameter properti yang diterima oleh class ini
    this.trailingIcon, // Parameter properti yang diterima oleh class ini
    this.onTap, // Parameter properti yang diterima oleh class ini
    this.expand = true, // Parameter properti yang diterima oleh class ini
    this.textColor, // Parameter properti yang diterima oleh class ini
    this.padding = const EdgeInsets.symmetric( // Parameter properti yang diterima oleh class ini
      horizontal: TaniSewaSpacing.gutterLg, // Eksekusi pernyataan/properti program
      vertical: 10, // Eksekusi pernyataan/properti program
    ),
    this.textStyle, // Parameter properti yang diterima oleh class ini
  });

  @override // Menimpa (override) method bawaan class induk
  Widget build(BuildContext context) { // Membangun tampilan antarmuka (UI) widget ini
    final effectiveTextColor = textColor ?? TaniSewaColors.primary; // Inisialisasi nilai effectiveTextColor
    final btn = Material( // Inisialisasi nilai btn
      color: TaniSewaColors.surfaceContainerLow, // Pengaturan warna elemen
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        side: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
      ),
      child: InkWell( // Widget anak di dalam pembungkus ini
        borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        onTap: onTap, // Aksi yang dijalankan saat pengguna menekan/mengubah elemen
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: padding, // Pengaturan jarak isi di dalam elemen
          child: Row( // Susun widget anak secara horizontal (kiri ke kanan)
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, // Eksekusi pernyataan/properti program
            mainAxisAlignment: MainAxisAlignment.center, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              if (icon != null) ...[ // Pengecekan kondisi percabangan
                Icon(icon, size: 18, color: effectiveTextColor), // Tampilkan ikon Material di layar
                const SizedBox(width: 6), // Inisialisasi nilai variabel
              ],
              if (expand) // Pengecekan kondisi percabangan
                Flexible( // Beri ruang fleksibel agar teks/widget tidak meluber
                  child: Text( // Tampilkan widget teks di layar
                    label, // Eksekusi pernyataan/properti program
                    textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                    overflow: TextOverflow.ellipsis, // Eksekusi pernyataan/properti program
                    style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                      color: effectiveTextColor, // Pengaturan warna elemen
                    ),
                  ),
                )
              else // Eksekusi pernyataan/properti program
                Text( // Tampilkan widget teks di layar
                  label, // Eksekusi pernyataan/properti program
                  textAlign: TextAlign.center, // Eksekusi pernyataan/properti program
                  style: (textStyle ?? TaniSewaTextStyles.labelLg).copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: effectiveTextColor, // Pengaturan warna elemen
                  ),
                ),
              if (trailingIcon != null) ...[ // Pengecekan kondisi percabangan
                const SizedBox(width: 4), // Inisialisasi nilai variabel
                Icon(trailingIcon, size: 18, color: effectiveTextColor), // Tampilkan ikon Material di layar
              ],
            ],
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

Future<String> loadAssetAsBase64DataUri(String assetPath) async { // Fungsi asynchronous yang mengembalikan Future
  final byteData = await rootBundle.load(assetPath); // Inisialisasi nilai byteData
  final bytes = byteData.buffer.asUint8List(); // Inisialisasi nilai bytes
  return 'data:image/jpeg;base64,${base64Encode(bytes)}'; // Kembalikan hasil widget/nilai dari fungsi ini
}

Future<String?> pickDevicePhotoAsDataUri( // Fungsi asynchronous yang mengembalikan Future
  BuildContext context, { // Eksekusi pernyataan/properti program
  bool preferCamera = false, // Eksekusi pernyataan/properti program
}) async { // Eksekusi pernyataan/properti program
  if (preferCamera) { // Pengecekan kondisi percabangan
    return openLiveCameraCapture(context); // Kembalikan hasil widget/nilai dari fungsi ini
  }
  return pickSystemImageDataUri(preferCamera: false); // Kembalikan hasil widget/nilai dari fungsi ini
}

Future<void> showFullImagePreviewDialog( // Fungsi asynchronous yang mengembalikan Future
  BuildContext context, { // Eksekusi pernyataan/properti program
  required String title, // Parameter properti yang diterima oleh class ini
  required String imageSource, // Parameter properti yang diterima oleh class ini
  String? caption, // Eksekusi pernyataan/properti program
}) { // Eksekusi pernyataan/properti program
  return showDialog<void>( // Tampilkan jendela pop-up dialog konfirmasi/input
    context: context, // Eksekusi pernyataan/properti program
    builder: (ctx) => Dialog( // Eksekusi pernyataan/properti program
      backgroundColor: TaniSewaColors.surfaceContainerLowest, // Eksekusi pernyataan/properti program
      shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
        borderRadius: BorderRadius.circular(TaniSewaRadius.lg), // Pembulatan sudut kotak
      ),
      child: ConstrainedBox( // Widget anak di dalam pembungkus ini
        constraints: const BoxConstraints(maxWidth: 420), // Eksekusi pernyataan/properti program
        child: Padding( // Beri jarak ruang di sekeliling widget anak
          padding: const EdgeInsets.all(TaniSewaSpacing.gutterLg), // Pengaturan jarak isi di dalam elemen
          child: Column( // Susun widget anak secara vertikal (atas ke bawah)
            mainAxisSize: MainAxisSize.min, // Eksekusi pernyataan/properti program
            crossAxisAlignment: CrossAxisAlignment.stretch, // Pengaturan perataan posisi elemen anak
            children: [ // Daftar widget anak di dalam tata letak ini
              Row( // Susun widget anak secara horizontal (kiri ke kanan)
                children: [ // Daftar widget anak di dalam tata letak ini
                  Expanded( // Perluas widget anak mengisi sisa ruang yang tersedia
                    child: Text(title, style: TaniSewaTextStyles.titleLg), // Tampilkan widget teks di layar
                  ),
                  IconButton( // Eksekusi pernyataan/properti program
                    icon: const Icon(Icons.close_rounded), // Tampilkan ikon Material di layar
                    onPressed: () => Navigator.pop(ctx), // Tutup halaman/dialog ini dan kembali ke halaman sebelumnya
                  ),
                ],
              ),
              const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
              TaniSewaSmartImage( // Tampilkan gambar otomatis dari aset lokal, Base64, atau URL
                source: imageSource, // Eksekusi pernyataan/properti program
                height: 300, // Pengaturan ukuran lebar/tinggi elemen
                borderRadius: TaniSewaRadius.md, // Pembulatan sudut kotak
                fit: BoxFit.contain, // Eksekusi pernyataan/properti program
                showBorder: true, // Eksekusi pernyataan/properti program
              ),
              if (caption != null && caption.isNotEmpty) ...[ // Pengecekan kondisi percabangan
                const SizedBox(height: TaniSewaSpacing.gutterSm), // Inisialisasi nilai variabel
                Text( // Tampilkan widget teks di layar
                  caption, // Eksekusi pernyataan/properti program
                  style: TaniSewaTextStyles.bodyMd.copyWith( // Pengaturan gaya huruf, ukuran, dan warna teks
                    color: TaniSewaColors.onSurfaceVariant, // Pengaturan warna elemen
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
