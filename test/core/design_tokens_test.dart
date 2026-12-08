import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/design/app_skin.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';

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

    test('the base skin matches the agreed palette', () {
      final AppTokens dark =
          AppTokens.base(AppSkin.industrial, Brightness.dark);
      expect(dark.background, const Color(0xFF0F0E12));
      expect(dark.surface, const Color(0xFF17161B));
      // The focus accent in the dark mode is the coral from the brief.
      expect(dark.accent, const Color(0xFFFF6B52));
      expect(dark.hairline, const Color(0xFF2A2830));

      final AppTokens light =
          AppTokens.base(AppSkin.industrial, Brightness.light);
      expect(light.background, const Color(0xFFF6F8F7));
      expect(light.accent, const Color(0xFFE5513B));
    });

    test('the type scale is size and weight, never colour', () {
      final AppTokens tokens =
          AppTokens.base(AppSkin.industrial, Brightness.dark);
      final AppType type = AppType(tokens, arabic: false);

      expect(type.display.fontSize, 84);
      expect(type.display.fontWeight, FontWeight.w200);
      expect(type.title.fontSize, greaterThan(type.subtitle.fontSize!));
      expect(type.subtitle.fontSize, greaterThan(type.body.fontSize!));
      // Arabic must not get negative tracking: it would pull letters apart.
      final AppType arabic = AppType(tokens, arabic: true);
      expect(arabic.title.letterSpacing, 0);
      expect(type.title.letterSpacing, lessThan(0));
    });
  });
}
