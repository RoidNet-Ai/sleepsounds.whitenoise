import 'package:material_ui/material_ui.dart';

class AppColors {
  // Deep night palette: indigo night sky with a moonlit teal accent.
  static const Color seed = Color(0xFF2C3E70);
  static const Color accent = Color(0xFF7BD5F5);
  static const Color moon = Color(0xFFF5E9C9);
  static const Color nightTop = Color(0xFF0B1026);
  static const Color nightBottom = Color(0xFF1B2450);
  static const Color success = Color(0xFF1F8A4C);

  // High-contrast text/line colors (WCAG AA verified in contrast_test.dart).
  // Body text on dark surfaces.
  static const Color darkOnSurfaceVariant = Color(0xFFC3CBE8);
  // Outlines (chips, dividers) on dark surfaces.
  static const Color darkOutline = Color(0xFF9AA3C6);
  // Body text on light surfaces.
  static const Color lightOnSurfaceVariant = Color(0xFF3E4351);
  // Outlines on light surfaces.
  static const Color lightOutline = Color(0xFF5C6270);
  // Body text on the night gradient (onboarding / splash / frames).
  static const Color onNightBody = Color(0xFFE8ECF8);
}

class AppTheme {
  /// Arabic renders with the bundled Almarai family (declared in pubspec);
  /// Latin falls back to the platform default (Roboto on Android).
  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: brightness,
        ).copyWith(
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
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamilyFallback: const ['Almarai'],
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        // Unselected chips keep a clearly visible border and label.
        side: BorderSide(color: scheme.outline, width: 1.2),
        labelStyle: TextStyle(
          fontFamily: 'Roboto',
          fontFamilyFallback: const ['Almarai'],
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
