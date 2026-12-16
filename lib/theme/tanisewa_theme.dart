import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Design tokens and theme configuration for **TaniSewa Modern** (Light).
class TaniSewaColors {
  TaniSewaColors._();

  // Semantic status colors
  static const Color success = Color(0xFF1B6E35);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD3F4DC);
  static const Color onSuccessContainer = Color(0xFF0B3D1B);

  static const Color warning = Color(0xFF8F4E00);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE4C2);
  static const Color onWarningContainer = Color(0xFF472400);

  // Light tokens from tanisewa_modern_design_system.md
  static const Color primary = Color(0xFF7E2400);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF9E3B16);
  static const Color onPrimaryContainer = Color(0xFFFFC7B5);

  static const Color secondary = Color(0xFF87503E);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFDB69F);
  static const Color onSecondaryContainer = Color(0xFF4F2214);

  static const Color tertiary = Color(0xFF004772);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF005F97);
  static const Color onTertiaryContainer = Color(0xFFCFE5FF);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFFFF8F6);
  static const Color onBackground = Color(0xFF241916);
  static const Color surface = Color(0xFFFFF8F6);
  static const Color surfaceDim = Color(0xFFEAD6D0);
  static const Color surfaceBright = Color(0xFFFFF8F6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFFF1ED);
  static const Color surfaceContainer = Color(0xFFFFE9E3);
  static const Color surfaceContainerHigh = Color(0xFFF9E4DE);
  static const Color surfaceContainerHighest = Color(0xFFF3DED8);
  static const Color onSurface = Color(0xFF241916);
  static const Color surfaceVariant = Color(0xFFFBDCD3);
  static const Color onSurfaceVariant = Color(0xFF57423B);
  static const Color outline = Color(0xFF705952);
  static const Color outlineVariant = Color(0xFFDEC0B7);
}

class TaniSewaSpacing {
  TaniSewaSpacing._();

  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 32.0;
  static const double pageMargin = 16.0;
}

class TaniSewaRadius {
  TaniSewaRadius._();

  static const double sm = 6.0;
  static const double def = 10.0;
  static const double md = 14.0;
  static const double lg = 18.0;
  static const double xl = 24.0;
  static const double full = 9999.0;
}

class TaniSewaTextStyles {
  TaniSewaTextStyles._();

  static const String fontInstrument = 'Instrument Sans';
  static const String fontAlata = 'Alata';
  static const String fontMono = 'Red Hat Mono';

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle get displayLg => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 42 / 36,
        letterSpacing: -0.5,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get displayLgMobile => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.25,
        color: TaniSewaColors.primary,
      );

  static TextStyle get headlineLg => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.25,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get headlineMd => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get titleLg => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get titleMd => TextStyle(
        fontFamily: fontAlata,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 22 / 16,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get bodyLg => TextStyle(
        fontFamily: fontAlata,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get bodyMd => TextStyle(
        fontFamily: fontAlata,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get labelLg => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get labelSm => TextStyle(
        fontFamily: fontInstrument,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: TaniSewaColors.onSurface,
      );

  static TextStyle get monoMd => TextStyle(
        fontFamily: fontMono,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 18 / 13,
        fontFeatures: tabular,
        color: TaniSewaColors.onSurface,
      );
}

class TaniSewaFormatters {
  TaniSewaFormatters._();

  static final NumberFormat _rupiahNumber = NumberFormat.decimalPattern('id_ID');

  static const List<String> _bulanPendek = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String rupiah(int amount) {
    return 'Rp ${_rupiahNumber.format(amount)}';
  }

  static String tanggalPendek(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final mon = _bulanPendek[dt.month - 1];
    return '$day $mon ${dt.year}';
  }

  static String rentangTanggal(DateTime start, DateTime end) {
    final sDay = start.day.toString().padLeft(2, '0');
    final eDay = end.day.toString().padLeft(2, '0');
    if (start.year == end.year && start.month == end.month) {
      if (start.day == end.day) {
        return tanggalPendek(start);
      }
      final mon = _bulanPendek[start.month - 1];
      return '$sDay–$eDay $mon ${start.year}';
    }
    return '${tanggalPendek(start)} – ${tanggalPendek(end)}';
  }

  static String waktuSekarangWib() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '${tanggalPendek(now)} · $hh:$mm WIB';
  }

  static String jamMenitSekarang() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class TaniSewaTheme {
  TaniSewaTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: TaniSewaColors.primary,
      onPrimary: TaniSewaColors.onPrimary,
      primaryContainer: TaniSewaColors.primaryContainer,
      onPrimaryContainer: TaniSewaColors.onPrimaryContainer,
      secondary: TaniSewaColors.secondary,
      onSecondary: TaniSewaColors.onSecondary,
      secondaryContainer: TaniSewaColors.secondaryContainer,
      onSecondaryContainer: TaniSewaColors.onSecondaryContainer,
      tertiary: TaniSewaColors.tertiary,
      onTertiary: TaniSewaColors.onTertiary,
      tertiaryContainer: TaniSewaColors.tertiaryContainer,
      onTertiaryContainer: TaniSewaColors.onTertiaryContainer,
      error: TaniSewaColors.error,
      onError: TaniSewaColors.onError,
      errorContainer: TaniSewaColors.errorContainer,
      onErrorContainer: TaniSewaColors.onErrorContainer,
      surface: TaniSewaColors.surface,
      onSurface: TaniSewaColors.onSurface,
      surfaceContainerHighest: TaniSewaColors.surfaceContainerHighest,
      onSurfaceVariant: TaniSewaColors.onSurfaceVariant,
      outline: TaniSewaColors.outline,
      outlineVariant: TaniSewaColors.outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: TaniSewaColors.surface,
      fontFamily: TaniSewaTextStyles.fontAlata,
      dividerColor: TaniSewaColors.outlineVariant,
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TaniSewaColors.primary;
          }
          return TaniSewaColors.surfaceContainerLowest;
        }),
        side: BorderSide(color: TaniSewaColors.outlineVariant, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TaniSewaColors.primary;
          }
          return TaniSewaColors.outline;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: TaniSewaColors.surfaceContainerLow,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: TaniSewaSpacing.gutterMd,
          vertical: 10,
        ),
        hintStyle: TaniSewaTextStyles.bodyMd.copyWith(
          color: TaniSewaColors.outline,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TaniSewaRadius.def),
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TaniSewaRadius.def),
          borderSide: BorderSide(color: TaniSewaColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(TaniSewaRadius.def),
          borderSide: BorderSide(color: TaniSewaColors.primary, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF3A2E2A),
        contentTextStyle: TaniSewaTextStyles.bodyMd.copyWith(
          color: const Color(0xFFFFEDE8),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TaniSewaRadius.def),
        ),
      ),
    );
  }
}
