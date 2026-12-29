import 'package:flutter/material.dart'; // Import pustaka/modul package:flutter/material.dart
import 'package:intl/intl.dart'; // Import pustaka/modul package:intl/intl.dart

/// Design tokens and theme configuration for **TaniSewa Modern** (Light).
class TaniSewaColors { // Definisi class TaniSewaColors
  TaniSewaColors._(); // Eksekusi pernyataan/properti program

  // Semantic status colors
  static const Color success = Color(0xFF1B6E35); // Eksekusi pernyataan/properti program
  static const Color onSuccess = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color successContainer = Color(0xFFD3F4DC); // Eksekusi pernyataan/properti program
  static const Color onSuccessContainer = Color(0xFF0B3D1B); // Eksekusi pernyataan/properti program

  static const Color warning = Color(0xFF8F4E00); // Eksekusi pernyataan/properti program
  static const Color onWarning = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color warningContainer = Color(0xFFFFE4C2); // Eksekusi pernyataan/properti program
  static const Color onWarningContainer = Color(0xFF472400); // Eksekusi pernyataan/properti program

  // Light tokens from tanisewa_modern_design_system.md
  static const Color primary = Color(0xFF7E2400); // Eksekusi pernyataan/properti program
  static const Color onPrimary = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color primaryContainer = Color(0xFF9E3B16); // Eksekusi pernyataan/properti program
  static const Color onPrimaryContainer = Color(0xFFFFC7B5); // Eksekusi pernyataan/properti program

  static const Color secondary = Color(0xFF87503E); // Eksekusi pernyataan/properti program
  static const Color onSecondary = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color secondaryContainer = Color(0xFFFDB69F); // Eksekusi pernyataan/properti program
  static const Color onSecondaryContainer = Color(0xFF4F2214); // Eksekusi pernyataan/properti program

  static const Color tertiary = Color(0xFF004772); // Eksekusi pernyataan/properti program
  static const Color onTertiary = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color tertiaryContainer = Color(0xFF005F97); // Eksekusi pernyataan/properti program
  static const Color onTertiaryContainer = Color(0xFFCFE5FF); // Eksekusi pernyataan/properti program

  static const Color error = Color(0xFFBA1A1A); // Eksekusi pernyataan/properti program
  static const Color onError = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color errorContainer = Color(0xFFFFDAD6); // Eksekusi pernyataan/properti program
  static const Color onErrorContainer = Color(0xFF93000A); // Eksekusi pernyataan/properti program

  static const Color background = Color(0xFFFFF8F6); // Eksekusi pernyataan/properti program
  static const Color onBackground = Color(0xFF241916); // Eksekusi pernyataan/properti program
  static const Color surface = Color(0xFFFFF8F6); // Eksekusi pernyataan/properti program
  static const Color surfaceDim = Color(0xFFEAD6D0); // Eksekusi pernyataan/properti program
  static const Color surfaceBright = Color(0xFFFFF8F6); // Eksekusi pernyataan/properti program
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF); // Eksekusi pernyataan/properti program
  static const Color surfaceContainerLow = Color(0xFFFFF1ED); // Eksekusi pernyataan/properti program
  static const Color surfaceContainer = Color(0xFFFFE9E3); // Eksekusi pernyataan/properti program
  static const Color surfaceContainerHigh = Color(0xFFF9E4DE); // Eksekusi pernyataan/properti program
  static const Color surfaceContainerHighest = Color(0xFFF3DED8); // Eksekusi pernyataan/properti program
  static const Color onSurface = Color(0xFF241916); // Eksekusi pernyataan/properti program
  static const Color surfaceVariant = Color(0xFFFBDCD3); // Eksekusi pernyataan/properti program
  static const Color onSurfaceVariant = Color(0xFF57423B); // Eksekusi pernyataan/properti program
  static const Color outline = Color(0xFF705952); // Eksekusi pernyataan/properti program
  static const Color outlineVariant = Color(0xFFDEC0B7); // Eksekusi pernyataan/properti program
}

class TaniSewaSpacing { // Definisi class TaniSewaSpacing
  TaniSewaSpacing._(); // Eksekusi pernyataan/properti program

  static const double gutterXs = 4.0; // Eksekusi pernyataan/properti program
  static const double gutterSm = 8.0; // Eksekusi pernyataan/properti program
  static const double gutterMd = 12.0; // Eksekusi pernyataan/properti program
  static const double gutterLg = 16.0; // Eksekusi pernyataan/properti program
  static const double gutterXl = 24.0; // Eksekusi pernyataan/properti program
  static const double section = 32.0; // Eksekusi pernyataan/properti program
  static const double pageMargin = 16.0; // Eksekusi pernyataan/properti program
}

class TaniSewaRadius { // Definisi class TaniSewaRadius
  TaniSewaRadius._(); // Eksekusi pernyataan/properti program

  static const double sm = 6.0; // Eksekusi pernyataan/properti program
  static const double def = 10.0; // Eksekusi pernyataan/properti program
  static const double md = 14.0; // Eksekusi pernyataan/properti program
  static const double lg = 18.0; // Eksekusi pernyataan/properti program
  static const double xl = 24.0; // Eksekusi pernyataan/properti program
  static const double full = 9999.0; // Eksekusi pernyataan/properti program
}

class TaniSewaTextStyles { // Definisi class TaniSewaTextStyles
  TaniSewaTextStyles._(); // Eksekusi pernyataan/properti program

  static const String fontInstrument = 'Instrument Sans'; // Eksekusi pernyataan/properti program
  static const String fontAlata = 'Alata'; // Eksekusi pernyataan/properti program
  static const String fontMono = 'Red Hat Mono'; // Eksekusi pernyataan/properti program

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()]; // Eksekusi pernyataan/properti program

  static TextStyle get displayLg => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 36, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w700, // Eksekusi pernyataan/properti program
        height: 42 / 36, // Pengaturan ukuran lebar/tinggi elemen
        letterSpacing: -0.5, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get displayLgMobile => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 28, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w700, // Eksekusi pernyataan/properti program
        height: 34 / 28, // Pengaturan ukuran lebar/tinggi elemen
        letterSpacing: -0.25, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.primary, // Pengaturan warna elemen
      );

  static TextStyle get headlineLg => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 24, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w700, // Eksekusi pernyataan/properti program
        height: 30 / 24, // Pengaturan ukuran lebar/tinggi elemen
        letterSpacing: -0.25, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get headlineMd => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 20, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
        height: 26 / 20, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get titleLg => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 18, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
        height: 24 / 18, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get titleMd => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontAlata, // Eksekusi pernyataan/properti program
        fontSize: 16, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w400, // Eksekusi pernyataan/properti program
        height: 22 / 16, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get bodyLg => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontAlata, // Eksekusi pernyataan/properti program
        fontSize: 16, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w400, // Eksekusi pernyataan/properti program
        height: 24 / 16, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get bodyMd => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontAlata, // Eksekusi pernyataan/properti program
        fontSize: 14, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w400, // Eksekusi pernyataan/properti program
        height: 20 / 14, // Pengaturan ukuran lebar/tinggi elemen
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get labelLg => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 14, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
        height: 20 / 14, // Pengaturan ukuran lebar/tinggi elemen
        letterSpacing: 0.1, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get labelSm => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontInstrument, // Eksekusi pernyataan/properti program
        fontSize: 12, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w600, // Eksekusi pernyataan/properti program
        height: 16 / 12, // Pengaturan ukuran lebar/tinggi elemen
        letterSpacing: 0.2, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );

  static TextStyle get monoMd => TextStyle( // Eksekusi pernyataan/properti program
        fontFamily: fontMono, // Eksekusi pernyataan/properti program
        fontSize: 13, // Eksekusi pernyataan/properti program
        fontWeight: FontWeight.w500, // Eksekusi pernyataan/properti program
        height: 18 / 13, // Pengaturan ukuran lebar/tinggi elemen
        fontFeatures: tabular, // Eksekusi pernyataan/properti program
        color: TaniSewaColors.onSurface, // Pengaturan warna elemen
      );
}

class TaniSewaFormatters { // Definisi class TaniSewaFormatters
  TaniSewaFormatters._(); // Format tanggal/waktu ke format Indonesia

  static final NumberFormat _rupiahNumber = NumberFormat.decimalPattern('id_ID'); // Eksekusi pernyataan/properti program

  static const List<String> _bulanPendek = [ // Eksekusi pernyataan/properti program
    'Jan', // Eksekusi pernyataan/properti program
    'Feb', // Eksekusi pernyataan/properti program
    'Mar', // Eksekusi pernyataan/properti program
    'Apr', // Eksekusi pernyataan/properti program
    'Mei', // Eksekusi pernyataan/properti program
    'Jun', // Eksekusi pernyataan/properti program
    'Jul', // Eksekusi pernyataan/properti program
    'Agu', // Eksekusi pernyataan/properti program
    'Sep', // Eksekusi pernyataan/properti program
    'Okt', // Eksekusi pernyataan/properti program
    'Nov', // Eksekusi pernyataan/properti program
    'Des', // Eksekusi pernyataan/properti program
  ];

  static String rupiah(int amount) { // Eksekusi pernyataan/properti program
    return 'Rp ${_rupiahNumber.format(amount)}'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  static String tanggalPendek(DateTime dt) { // Eksekusi pernyataan/properti program
    final day = dt.day.toString().padLeft(2, '0'); // Inisialisasi nilai day
    final mon = _bulanPendek[dt.month - 1]; // Inisialisasi nilai mon
    return '$day $mon ${dt.year}'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  static String rentangTanggal(DateTime start, DateTime end) { // Eksekusi pernyataan/properti program
    final sDay = start.day.toString().padLeft(2, '0'); // Inisialisasi nilai sDay
    final eDay = end.day.toString().padLeft(2, '0'); // Inisialisasi nilai eDay
    if (start.year == end.year && start.month == end.month) { // Pengecekan kondisi percabangan
      if (start.day == end.day) { // Pengecekan kondisi percabangan
        return tanggalPendek(start); // Kembalikan hasil widget/nilai dari fungsi ini
      }
      final mon = _bulanPendek[start.month - 1]; // Inisialisasi nilai mon
      return '$sDay–$eDay $mon ${start.year}'; // Kembalikan hasil widget/nilai dari fungsi ini
    }
    return '${tanggalPendek(start)} – ${tanggalPendek(end)}'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  static String waktuSekarangWib() { // Eksekusi pernyataan/properti program
    final now = DateTime.now(); // Inisialisasi nilai now
    final hh = now.hour.toString().padLeft(2, '0'); // Inisialisasi nilai hh
    final mm = now.minute.toString().padLeft(2, '0'); // Inisialisasi nilai mm
    return '${tanggalPendek(now)} · $hh:$mm WIB'; // Kembalikan hasil widget/nilai dari fungsi ini
  }

  static String jamMenitSekarang() { // Eksekusi pernyataan/properti program
    final now = DateTime.now(); // Inisialisasi nilai now
    final hh = now.hour.toString().padLeft(2, '0'); // Inisialisasi nilai hh
    final mm = now.minute.toString().padLeft(2, '0'); // Inisialisasi nilai mm
    return '$hh:$mm'; // Kembalikan hasil widget/nilai dari fungsi ini
  }
}

class TaniSewaTheme { // Definisi class TaniSewaTheme
  TaniSewaTheme._(); // Eksekusi pernyataan/properti program

  static ThemeData light() { // Eksekusi pernyataan/properti program
    const colorScheme = ColorScheme( // Inisialisasi nilai colorScheme
      brightness: Brightness.light, // Eksekusi pernyataan/properti program
      primary: TaniSewaColors.primary, // Eksekusi pernyataan/properti program
      onPrimary: TaniSewaColors.onPrimary, // Eksekusi pernyataan/properti program
      primaryContainer: TaniSewaColors.primaryContainer, // Eksekusi pernyataan/properti program
      onPrimaryContainer: TaniSewaColors.onPrimaryContainer, // Eksekusi pernyataan/properti program
      secondary: TaniSewaColors.secondary, // Eksekusi pernyataan/properti program
      onSecondary: TaniSewaColors.onSecondary, // Eksekusi pernyataan/properti program
      secondaryContainer: TaniSewaColors.secondaryContainer, // Eksekusi pernyataan/properti program
      onSecondaryContainer: TaniSewaColors.onSecondaryContainer, // Eksekusi pernyataan/properti program
      tertiary: TaniSewaColors.tertiary, // Eksekusi pernyataan/properti program
      onTertiary: TaniSewaColors.onTertiary, // Eksekusi pernyataan/properti program
      tertiaryContainer: TaniSewaColors.tertiaryContainer, // Eksekusi pernyataan/properti program
      onTertiaryContainer: TaniSewaColors.onTertiaryContainer, // Eksekusi pernyataan/properti program
      error: TaniSewaColors.error, // Eksekusi pernyataan/properti program
      onError: TaniSewaColors.onError, // Eksekusi pernyataan/properti program
      errorContainer: TaniSewaColors.errorContainer, // Eksekusi pernyataan/properti program
      onErrorContainer: TaniSewaColors.onErrorContainer, // Eksekusi pernyataan/properti program
      surface: TaniSewaColors.surface, // Eksekusi pernyataan/properti program
      onSurface: TaniSewaColors.onSurface, // Eksekusi pernyataan/properti program
      surfaceContainerHighest: TaniSewaColors.surfaceContainerHighest, // Eksekusi pernyataan/properti program
      onSurfaceVariant: TaniSewaColors.onSurfaceVariant, // Eksekusi pernyataan/properti program
      outline: TaniSewaColors.outline, // Eksekusi pernyataan/properti program
      outlineVariant: TaniSewaColors.outlineVariant, // Eksekusi pernyataan/properti program
    );

    return ThemeData( // Kembalikan hasil widget/nilai dari fungsi ini
      useMaterial3: true, // Eksekusi pernyataan/properti program
      colorScheme: colorScheme, // Eksekusi pernyataan/properti program
      scaffoldBackgroundColor: TaniSewaColors.surface, // Eksekusi pernyataan/properti program
      fontFamily: TaniSewaTextStyles.fontAlata, // Eksekusi pernyataan/properti program
      dividerColor: TaniSewaColors.outlineVariant, // Eksekusi pernyataan/properti program
      checkboxTheme: CheckboxThemeData( // Eksekusi pernyataan/properti program
        fillColor: WidgetStateProperty.resolveWith((states) { // Eksekusi pernyataan/properti program
          if (states.contains(WidgetState.selected)) { // Pengecekan kondisi percabangan
            return TaniSewaColors.primary; // Kembalikan hasil widget/nilai dari fungsi ini
          }
          return TaniSewaColors.surfaceContainerLowest; // Kembalikan hasil widget/nilai dari fungsi ini
        }),
        side: BorderSide(color: TaniSewaColors.outlineVariant, width: 1.5), // Pengaturan warna elemen
        shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
          borderRadius: BorderRadius.circular(4), // Pembulatan sudut kotak
        ),
      ),
      radioTheme: RadioThemeData( // Eksekusi pernyataan/properti program
        fillColor: WidgetStateProperty.resolveWith((states) { // Eksekusi pernyataan/properti program
          if (states.contains(WidgetState.selected)) { // Pengecekan kondisi percabangan
            return TaniSewaColors.primary; // Kembalikan hasil widget/nilai dari fungsi ini
          }
          return TaniSewaColors.outline; // Kembalikan hasil widget/nilai dari fungsi ini
        }),
      ),
      inputDecorationTheme: InputDecorationTheme( // Eksekusi pernyataan/properti program
        filled: true, // Eksekusi pernyataan/properti program
        fillColor: TaniSewaColors.surfaceContainerLow, // Eksekusi pernyataan/properti program
        isDense: true, // Eksekusi pernyataan/properti program
        contentPadding: const EdgeInsets.symmetric( // Eksekusi pernyataan/properti program
          horizontal: TaniSewaSpacing.gutterMd, // Eksekusi pernyataan/properti program
          vertical: 10, // Eksekusi pernyataan/properti program
        ),
        hintStyle: TaniSewaTextStyles.bodyMd.copyWith( // Eksekusi pernyataan/properti program
          color: TaniSewaColors.outline, // Pengaturan warna elemen
        ),
        border: OutlineInputBorder( // Garis tepi pembungkus
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
        enabledBorder: OutlineInputBorder( // Eksekusi pernyataan/properti program
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant), // Pengaturan warna elemen
        ),
        focusedBorder: OutlineInputBorder( // Eksekusi pernyataan/properti program
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
          borderSide: BorderSide(color: TaniSewaColors.primary, width: 1.5), // Pengaturan warna elemen
        ),
      ),
      snackBarTheme: SnackBarThemeData( // Eksekusi pernyataan/properti program
        backgroundColor: const Color(0xFF3A2E2A), // Eksekusi pernyataan/properti program
        contentTextStyle: TaniSewaTextStyles.bodyMd.copyWith( // Eksekusi pernyataan/properti program
          color: const Color(0xFFFFEDE8), // Pengaturan warna elemen
        ),
        behavior: SnackBarBehavior.floating, // Eksekusi pernyataan/properti program
        shape: RoundedRectangleBorder( // Eksekusi pernyataan/properti program
          borderRadius: BorderRadius.circular(TaniSewaRadius.def), // Pembulatan sudut kotak
        ),
      ),
    );
  }
}
