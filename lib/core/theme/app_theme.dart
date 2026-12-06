import 'package:material_ui/material_ui.dart';

/// Sleep Sounds visual identity (rule 31: every app gets its own look).
/// Dark-first night palette with a light "dusk" variant.
class AppColors {
  // Identity palette.
  static const Color night = Color(0xFF0B1026); // deep night
  static const Color indigo = Color(0xFF2B2F77); // brand indigo
  static const Color moonGold = Color(0xFFE8D5A3); // moon / orb accent
  static const Color lilac = Color(0xFF9FA8DA); // soft lilac secondary
  static const Color dusk = Color(0xFFEEF0FB); // light surface
  static const Color success = Color(0xFF1F8A4C);

  // Legacy names kept for existing pages; mapped onto the identity palette.
  static const Color seed = indigo;
  static const Color accent = moonGold;
  static const Color moon = moonGold;
  static const Color nightTop = night;
  static const Color nightBottom = indigo;

  // High-contrast text/line colors (WCAG AA verified in contrast_test.dart).
  static const Color darkOnSurfaceVariant = Color(0xFFC3CBE8);
  static const Color darkOutline = Color(0xFF9AA3C6);
  static const Color lightOnSurfaceVariant = Color(0xFF3E4351);
  static const Color lightOutline = Color(0xFF5C6270);
  static const Color onNightBody = Color(0xFFE8ECF8);
}

class AppTheme {
  /// Latin renders in Quicksand (bundled, OFL); Arabic falls back to Almarai.
  static const String fontFamily = 'Quicksand';
  static const List<String> fontFallback = ['Almarai'];

  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.indigo,
          brightness: brightness,
        ).copyWith(
          // Identity surfaces.
          surface: isDark ? AppColors.night : AppColors.dusk,
          primary: isDark ? AppColors.lilac : AppColors.indigo,
          secondary: AppColors.moonGold,
          // Strengthen secondary text and outlines so every text/background
          // pair meets WCAG AA (4.5:1 body, 3:1 large) in both themes.
          onSurfaceVariant: isDark
              ? AppColors.darkOnSurfaceVariant
              : AppColors.lightOnSurfaceVariant,
          outline: isDark ? AppColors.darkOutline : AppColors.lightOutline,
          outlineVariant: isDark
              ? AppColors.darkOutline
              : AppColors.lightOutline,
        );
    final base = isDark ? ThemeData.dark() : ThemeData.light();
    final text = base.textTheme
        .apply(
          fontFamily: fontFamily,
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        )
        .copyWith(
          // Big headlines use the light cut; the night look stays airy.
          displayLarge: base.textTheme.displayLarge?.copyWith(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w300,
            color: scheme.onSurface,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w300,
            color: scheme.onSurface,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w500,
            color: scheme.onSurface,
          ),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outline, width: 1.2),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFallback,
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
