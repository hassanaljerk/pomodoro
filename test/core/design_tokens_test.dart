import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';

void main() {
  group('design tokens', () {
    test('spacing values stay on the 8pt scale', () {
      const List<double> steps = <double>[
        AppSpacing.x1,
        AppSpacing.x2,
        AppSpacing.x3,
        AppSpacing.x4,
        AppSpacing.x5,
        AppSpacing.x6,
        AppSpacing.x8,
      ];

      for (final double step in steps) {
        expect(step % 8, 0, reason: '$step is off the 8pt scale');
      }
    });

    test('palette matches the agreed values', () {
      expect(AppColors.background, const Color(0xFF0F1115));
      expect(AppColors.surface, const Color(0xFF181B22));
      expect(AppColors.accent, const Color(0xFF6366F1));

      // 1px hairline at rgba(255, 255, 255, 0.08) -> alpha 0x14.
      expect(AppColors.border, const Color(0x14FFFFFF));
    });

    test('text hierarchy is carried by opacity, not colour', () {
      expect(AppColors.textPrimary, const Color(0xEBFFFFFF));
      expect(AppColors.textSecondary, const Color(0x9EFFFFFF));
      expect(AppColors.textTertiary, const Color(0x70FFFFFF));
    });
  });
}
