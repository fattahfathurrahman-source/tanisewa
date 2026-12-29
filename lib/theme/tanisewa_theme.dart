import 'package:flutter/material.dart'; // ambil modul material.dart
import 'package:intl/intl.dart'; // ambil modul intl.dart

/// Design tokens and theme configuration for **TaniSewa Modern** (Light).
class TaniSewaColors { // cetakan data TaniSewaColors
  TaniSewaColors._(); // jalankan perintah ini

  // Semantic status colors
  static const Color success = Color(0xFF1B6E35); // jalankan perintah ini
  static const Color onSuccess = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color successContainer = Color(0xFFD3F4DC); // jalankan perintah ini
  static const Color onSuccessContainer = Color(0xFF0B3D1B); // jalankan perintah ini

  static const Color warning = Color(0xFF8F4E00); // jalankan perintah ini
  static const Color onWarning = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color warningContainer = Color(0xFFFFE4C2); // jalankan perintah ini
  static const Color onWarningContainer = Color(0xFF472400); // jalankan perintah ini

  // Light tokens from tanisewa_modern_design_system.md
  static const Color primary = Color(0xFF7E2400); // jalankan perintah ini
  static const Color onPrimary = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color primaryContainer = Color(0xFF9E3B16); // jalankan perintah ini
  static const Color onPrimaryContainer = Color(0xFFFFC7B5); // jalankan perintah ini

  static const Color secondary = Color(0xFF87503E); // jalankan perintah ini
  static const Color onSecondary = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color secondaryContainer = Color(0xFFFDB69F); // jalankan perintah ini
  static const Color onSecondaryContainer = Color(0xFF4F2214); // jalankan perintah ini

  static const Color tertiary = Color(0xFF004772); // jalankan perintah ini
  static const Color onTertiary = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color tertiaryContainer = Color(0xFF005F97); // jalankan perintah ini
  static const Color onTertiaryContainer = Color(0xFFCFE5FF); // jalankan perintah ini

  static const Color error = Color(0xFFBA1A1A); // jalankan perintah ini
  static const Color onError = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color errorContainer = Color(0xFFFFDAD6); // jalankan perintah ini
  static const Color onErrorContainer = Color(0xFF93000A); // jalankan perintah ini

  static const Color background = Color(0xFFFFF8F6); // jalankan perintah ini
  static const Color onBackground = Color(0xFF241916); // jalankan perintah ini
  static const Color surface = Color(0xFFFFF8F6); // jalankan perintah ini
  static const Color surfaceDim = Color(0xFFEAD6D0); // jalankan perintah ini
  static const Color surfaceBright = Color(0xFFFFF8F6); // jalankan perintah ini
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF); // jalankan perintah ini
  static const Color surfaceContainerLow = Color(0xFFFFF1ED); // jalankan perintah ini
  static const Color surfaceContainer = Color(0xFFFFE9E3); // jalankan perintah ini
  static const Color surfaceContainerHigh = Color(0xFFF9E4DE); // jalankan perintah ini
  static const Color surfaceContainerHighest = Color(0xFFF3DED8); // jalankan perintah ini
  static const Color onSurface = Color(0xFF241916); // jalankan perintah ini
  static const Color surfaceVariant = Color(0xFFFBDCD3); // jalankan perintah ini
  static const Color onSurfaceVariant = Color(0xFF57423B); // jalankan perintah ini
  static const Color outline = Color(0xFF705952); // jalankan perintah ini
  static const Color outlineVariant = Color(0xFFDEC0B7); // jalankan perintah ini
}

class TaniSewaSpacing { // cetakan data TaniSewaSpacing
  TaniSewaSpacing._(); // jalankan perintah ini

  static const double gutterXs = 4.0; // jalankan perintah ini
  static const double gutterSm = 8.0; // jalankan perintah ini
  static const double gutterMd = 12.0; // jalankan perintah ini
  static const double gutterLg = 16.0; // jalankan perintah ini
  static const double gutterXl = 24.0; // jalankan perintah ini
  static const double section = 32.0; // jalankan perintah ini
  static const double pageMargin = 16.0; // jalankan perintah ini
}

class TaniSewaRadius { // cetakan data TaniSewaRadius
  TaniSewaRadius._(); // jalankan perintah ini

  static const double sm = 6.0; // jalankan perintah ini
  static const double def = 10.0; // jalankan perintah ini
  static const double md = 14.0; // jalankan perintah ini
  static const double lg = 18.0; // jalankan perintah ini
  static const double xl = 24.0; // jalankan perintah ini
  static const double full = 9999.0; // jalankan perintah ini
}

class TaniSewaTextStyles { // cetakan data TaniSewaTextStyles
  TaniSewaTextStyles._(); // jalankan perintah ini

  static const String fontInstrument = 'Instrument Sans'; // jalankan perintah ini
  static const String fontAlata = 'Alata'; // jalankan perintah ini
  static const String fontMono = 'Red Hat Mono'; // jalankan perintah ini

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()]; // jalankan perintah ini

  static TextStyle get displayLg => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 36, // isi nilai untuk fontSize
        fontWeight: FontWeight.w700, // isi nilai untuk fontWeight
        height: 42 / 36, // atur ukuran lebar atau tinggi
        letterSpacing: -0.5, // isi nilai untuk letterSpacing
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get displayLgMobile => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 28, // isi nilai untuk fontSize
        fontWeight: FontWeight.w700, // isi nilai untuk fontWeight
        height: 34 / 28, // atur ukuran lebar atau tinggi
        letterSpacing: -0.25, // isi nilai untuk letterSpacing
        color: TaniSewaColors.primary, // atur warna
      );

  static TextStyle get headlineLg => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 24, // isi nilai untuk fontSize
        fontWeight: FontWeight.w700, // isi nilai untuk fontWeight
        height: 30 / 24, // atur ukuran lebar atau tinggi
        letterSpacing: -0.25, // isi nilai untuk letterSpacing
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get headlineMd => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 20, // isi nilai untuk fontSize
        fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
        height: 26 / 20, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get titleLg => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 18, // isi nilai untuk fontSize
        fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
        height: 24 / 18, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get titleMd => TextStyle( // jalankan perintah ini
        fontFamily: fontAlata, // isi nilai untuk fontFamily
        fontSize: 16, // isi nilai untuk fontSize
        fontWeight: FontWeight.w400, // isi nilai untuk fontWeight
        height: 22 / 16, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get bodyLg => TextStyle( // jalankan perintah ini
        fontFamily: fontAlata, // isi nilai untuk fontFamily
        fontSize: 16, // isi nilai untuk fontSize
        fontWeight: FontWeight.w400, // isi nilai untuk fontWeight
        height: 24 / 16, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get bodyMd => TextStyle( // jalankan perintah ini
        fontFamily: fontAlata, // isi nilai untuk fontFamily
        fontSize: 14, // isi nilai untuk fontSize
        fontWeight: FontWeight.w400, // isi nilai untuk fontWeight
        height: 20 / 14, // atur ukuran lebar atau tinggi
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get labelLg => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 14, // isi nilai untuk fontSize
        fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
        height: 20 / 14, // atur ukuran lebar atau tinggi
        letterSpacing: 0.1, // isi nilai untuk letterSpacing
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get labelSm => TextStyle( // jalankan perintah ini
        fontFamily: fontInstrument, // isi nilai untuk fontFamily
        fontSize: 12, // isi nilai untuk fontSize
        fontWeight: FontWeight.w600, // isi nilai untuk fontWeight
        height: 16 / 12, // atur ukuran lebar atau tinggi
        letterSpacing: 0.2, // isi nilai untuk letterSpacing
        color: TaniSewaColors.onSurface, // atur warna
      );

  static TextStyle get monoMd => TextStyle( // jalankan perintah ini
        fontFamily: fontMono, // isi nilai untuk fontFamily
        fontSize: 13, // isi nilai untuk fontSize
        fontWeight: FontWeight.w500, // isi nilai untuk fontWeight
        height: 18 / 13, // atur ukuran lebar atau tinggi
        fontFeatures: tabular, // isi nilai untuk fontFeatures
        color: TaniSewaColors.onSurface, // atur warna
      );
}

class TaniSewaFormatters { // cetakan data TaniSewaFormatters
  TaniSewaFormatters._(); // rapikan format tanggalnya

  static final NumberFormat _rupiahNumber = NumberFormat.decimalPattern('id_ID'); // jalankan perintah ini

  static const List<String> _bulanPendek = [ // jalankan perintah ini
    'Jan', // teks yang dikirim atau ditampilkan
    'Feb', // teks yang dikirim atau ditampilkan
    'Mar', // teks yang dikirim atau ditampilkan
    'Apr', // teks yang dikirim atau ditampilkan
    'Mei', // teks yang dikirim atau ditampilkan
    'Jun', // teks yang dikirim atau ditampilkan
    'Jul', // teks yang dikirim atau ditampilkan
    'Agu', // teks yang dikirim atau ditampilkan
    'Sep', // teks yang dikirim atau ditampilkan
    'Okt', // teks yang dikirim atau ditampilkan
    'Nov', // teks yang dikirim atau ditampilkan
    'Des', // teks yang dikirim atau ditampilkan
  ];

  static String rupiah(int amount) { // jalankan perintah ini
    return 'Rp ${_rupiahNumber.format(amount)}'; // kirim hasil baliknya
  }

  static String tanggalPendek(DateTime dt) { // jalankan perintah ini
    final day = dt.day.toString().padLeft(2, '0'); // siapkan variabel day
    final mon = _bulanPendek[dt.month - 1]; // siapkan variabel mon
    return '$day $mon ${dt.year}'; // kirim hasil baliknya
  }

  static String rentangTanggal(DateTime start, DateTime end) { // jalankan perintah ini
    final sDay = start.day.toString().padLeft(2, '0'); // siapkan variabel sDay
    final eDay = end.day.toString().padLeft(2, '0'); // siapkan variabel eDay
    if (start.year == end.year && start.month == end.month) { // cek kondisi sebelum lanjut
      if (start.day == end.day) { // cek kondisi sebelum lanjut
        return tanggalPendek(start); // kirim hasil baliknya
      }
      final mon = _bulanPendek[start.month - 1]; // siapkan variabel mon
      return '$sDay–$eDay $mon ${start.year}'; // kirim hasil baliknya
    }
    return '${tanggalPendek(start)} – ${tanggalPendek(end)}'; // kirim hasil baliknya
  }

  static String waktuSekarangWib() { // jalankan perintah ini
    final now = DateTime.now(); // siapkan variabel now
    final hh = now.hour.toString().padLeft(2, '0'); // siapkan variabel hh
    final mm = now.minute.toString().padLeft(2, '0'); // siapkan variabel mm
    return '${tanggalPendek(now)} · $hh:$mm WIB'; // kirim hasil baliknya
  }

  static String jamMenitSekarang() { // jalankan perintah ini
    final now = DateTime.now(); // siapkan variabel now
    final hh = now.hour.toString().padLeft(2, '0'); // siapkan variabel hh
    final mm = now.minute.toString().padLeft(2, '0'); // siapkan variabel mm
    return '$hh:$mm'; // kirim hasil baliknya
  }
}

class TaniSewaTheme { // cetakan data TaniSewaTheme
  TaniSewaTheme._(); // jalankan perintah ini

  static ThemeData light() { // jalankan perintah ini
    const colorScheme = ColorScheme( // siapkan variabel colorScheme
      brightness: Brightness.light, // isi nilai untuk brightness
      primary: TaniSewaColors.primary, // isi nilai untuk primary
      onPrimary: TaniSewaColors.onPrimary, // isi nilai untuk onPrimary
      primaryContainer: TaniSewaColors.primaryContainer, // isi nilai untuk primaryContainer
      onPrimaryContainer: TaniSewaColors.onPrimaryContainer, // isi nilai untuk onPrimaryContainer
      secondary: TaniSewaColors.secondary, // isi nilai untuk secondary
      onSecondary: TaniSewaColors.onSecondary, // isi nilai untuk onSecondary
      secondaryContainer: TaniSewaColors.secondaryContainer, // isi nilai untuk secondaryContainer
      onSecondaryContainer: TaniSewaColors.onSecondaryContainer, // isi nilai untuk onSecondaryContainer
      tertiary: TaniSewaColors.tertiary, // isi nilai untuk tertiary
      onTertiary: TaniSewaColors.onTertiary, // isi nilai untuk onTertiary
      tertiaryContainer: TaniSewaColors.tertiaryContainer, // isi nilai untuk tertiaryContainer
      onTertiaryContainer: TaniSewaColors.onTertiaryContainer, // isi nilai untuk onTertiaryContainer
      error: TaniSewaColors.error, // isi nilai untuk error
      onError: TaniSewaColors.onError, // isi nilai untuk onError
      errorContainer: TaniSewaColors.errorContainer, // isi nilai untuk errorContainer
      onErrorContainer: TaniSewaColors.onErrorContainer, // isi nilai untuk onErrorContainer
      surface: TaniSewaColors.surface, // isi nilai untuk surface
      onSurface: TaniSewaColors.onSurface, // isi nilai untuk onSurface
      surfaceContainerHighest: TaniSewaColors.surfaceContainerHighest, // isi nilai untuk surfaceContainerHighest
      onSurfaceVariant: TaniSewaColors.onSurfaceVariant, // isi nilai untuk onSurfaceVariant
      outline: TaniSewaColors.outline, // isi nilai untuk outline
      outlineVariant: TaniSewaColors.outlineVariant, // isi nilai untuk outlineVariant
    );

    return ThemeData( // kirim hasil baliknya
      useMaterial3: true, // isi nilai untuk useMaterial3
      colorScheme: colorScheme, // isi nilai untuk colorScheme
      scaffoldBackgroundColor: TaniSewaColors.surface, // isi nilai untuk scaffoldBackgroundColor
      fontFamily: TaniSewaTextStyles.fontAlata, // isi nilai untuk fontFamily
      dividerColor: TaniSewaColors.outlineVariant, // isi nilai untuk dividerColor
      checkboxTheme: CheckboxThemeData( // isi nilai untuk checkboxTheme
        fillColor: WidgetStateProperty.resolveWith((states) { // isi nilai untuk fillColor
          if (states.contains(WidgetState.selected)) { // cek kondisi sebelum lanjut
            return TaniSewaColors.primary; // kirim hasil baliknya
          }
          return TaniSewaColors.surfaceContainerLowest; // kirim hasil baliknya
        }),
        side: BorderSide(color: TaniSewaColors.outlineVariant, width: 1.5), // atur warna
        shape: RoundedRectangleBorder( // isi nilai untuk shape
          borderRadius: BorderRadius.circular(4), // bikin sudut kotak agak melengkung
        ),
      ),
      radioTheme: RadioThemeData( // isi nilai untuk radioTheme
        fillColor: WidgetStateProperty.resolveWith((states) { // isi nilai untuk fillColor
          if (states.contains(WidgetState.selected)) { // cek kondisi sebelum lanjut
            return TaniSewaColors.primary; // kirim hasil baliknya
          }
          return TaniSewaColors.outline; // kirim hasil baliknya
        }),
      ),
      inputDecorationTheme: InputDecorationTheme( // isi nilai untuk inputDecorationTheme
        filled: true, // isi nilai untuk filled
        fillColor: TaniSewaColors.surfaceContainerLow, // isi nilai untuk fillColor
        isDense: true, // isi nilai untuk isDense
        contentPadding: const EdgeInsets.symmetric( // isi nilai untuk contentPadding
          horizontal: TaniSewaSpacing.gutterMd, // isi nilai untuk horizontal
          vertical: 10, // isi nilai untuk vertical
        ),
        hintStyle: TaniSewaTextStyles.bodyMd.copyWith( // isi nilai untuk hintStyle
          color: TaniSewaColors.outline, // atur warna
        ),
        border: OutlineInputBorder( // garis pinggir kotak
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
        ),
        enabledBorder: OutlineInputBorder( // isi nilai untuk enabledBorder
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant), // atur warna
        ),
        focusedBorder: OutlineInputBorder( // isi nilai untuk focusedBorder
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
          borderSide: BorderSide(color: TaniSewaColors.primary, width: 1.5), // atur warna
        ),
      ),
      snackBarTheme: SnackBarThemeData( // isi nilai untuk snackBarTheme
        backgroundColor: const Color(0xFF3A2E2A), // isi nilai untuk backgroundColor
        contentTextStyle: TaniSewaTextStyles.bodyMd.copyWith( // isi nilai untuk contentTextStyle
          color: const Color(0xFFFFEDE8), // atur warna
        ),
        behavior: SnackBarBehavior.floating, // isi nilai untuk behavior
        shape: RoundedRectangleBorder( // isi nilai untuk shape
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // bikin sudut kotak agak melengkung
        ),
      ),
    );
  }
}
