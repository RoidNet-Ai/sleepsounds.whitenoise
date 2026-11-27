import 'package:material_ui/material_ui.dart';

class AppColors {
  // Deep night palette: indigo night sky with a moonlit teal accent.
  static const Color seed = Color(0xFF2C3E70);
  static const Color accent = Color(0xFF7BD5F5);
  static const Color moon = Color(0xFFF5E9C9);
  static const Color nightTop = Color(0xFF0B1026);
  static const Color nightBottom = Color(0xFF1B2450);
  static const Color success = Color(0xFF1F8A4C);
}

class AppTheme {
  /// Arabic renders with the bundled Almarai family (declared in pubspec);
  /// Latin falls back to the platform default (Roboto on Android).
  static ThemeData build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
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
      appBarTheme: const AppBarTheme(centerTitle: false),
      snackBarTheme:
          const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
