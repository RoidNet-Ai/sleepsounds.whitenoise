import 'dart:math' show pow;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sleep_sounds/core/theme/app_theme.dart';

/// WCAG contrast ratio between two colors.
double contrastRatio(Color a, Color b) {
  double lum(Color c) {
    double chan(double v) =>
        v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * chan(c.r) + 0.7152 * chan(c.g) + 0.0722 * chan(c.b);
  }

  final l1 = lum(a), l2 = lum(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('WCAG AA contrast', () {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final theme = AppTheme.build(brightness);
      final s = theme.colorScheme;
      final card = s.surfaceContainerHighest.withValues(alpha: 0.5);
      // Composite the translucent card over the surface.
      final cardOnSurface = Color.alphaBlend(card, s.surface);

      test('$brightness: body text on surface >= 4.5', () {
        expect(contrastRatio(s.onSurface, s.surface),
            greaterThanOrEqualTo(4.5));
      });
      test('$brightness: secondary text on surface >= 4.5', () {
        expect(contrastRatio(s.onSurfaceVariant, s.surface),
            greaterThanOrEqualTo(4.5));
      });
      test('$brightness: body text on cards >= 4.5', () {
        expect(contrastRatio(s.onSurface, cardOnSurface),
            greaterThanOrEqualTo(4.5));
      });
      test('$brightness: secondary text on cards >= 4.5', () {
        expect(contrastRatio(s.onSurfaceVariant, cardOnSurface),
            greaterThanOrEqualTo(4.5));
      });
      test('$brightness: chip label/border on surface >= 4.5 / 3.0', () {
        expect(contrastRatio(s.onSurface, s.surface),
            greaterThanOrEqualTo(4.5));
        expect(contrastRatio(s.outline, s.surface),
            greaterThanOrEqualTo(3.0));
      });
      test('$brightness: filled primary button label >= 4.5', () {
        expect(contrastRatio(s.onPrimary, s.primary),
            greaterThanOrEqualTo(4.5));
      });
      test('$brightness: selected chip (secondaryContainer) >= 4.5', () {
        expect(contrastRatio(s.onSecondaryContainer, s.secondaryContainer),
            greaterThanOrEqualTo(4.5));
      });
    }

    test('onboarding/splash body text on night gradient >= 4.5', () {
      expect(contrastRatio(AppColors.onNightBody, AppColors.nightBottom),
          greaterThanOrEqualTo(4.5));
      expect(contrastRatio(AppColors.onNightBody, AppColors.nightTop),
          greaterThanOrEqualTo(4.5));
    });

    test('headline white on night gradient >= 4.5', () {
      expect(contrastRatio(Colors.white, AppColors.nightBottom),
          greaterThanOrEqualTo(4.5));
    });

    test('accent button text (nightTop on accent) >= 4.5', () {
      expect(contrastRatio(AppColors.nightTop, AppColors.accent),
          greaterThanOrEqualTo(4.5));
    });

    test('active tile: volume text on tinted tile >= 4.5', () {
      // Worst case tint in the catalog: the lightest def color at 22% over
      // the dark surface.
      final theme = AppTheme.build(Brightness.dark);
      final s = theme.colorScheme;
      final tint = Color.alphaBlend(
          const Color(0xFFB0BEC5).withValues(alpha: 0.22),
          Color.alphaBlend(
              s.surfaceContainerHighest.withValues(alpha: 0.5), s.surface));
      expect(contrastRatio(s.onSurfaceVariant, tint),
          greaterThanOrEqualTo(4.5));
    });
  });
}
