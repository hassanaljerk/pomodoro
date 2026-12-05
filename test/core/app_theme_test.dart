import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/theme/app_palette.dart';
import 'package:pomodoro/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses the design tokens', () {
      final ThemeData theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, AppPalette.focusFieldLight);
      expect(theme.colorScheme.onSurface, AppPalette.inkLight);
      expect(theme.colorScheme.onSurfaceVariant, AppPalette.inkMutedLight);
      expect(theme.colorScheme.secondary, AppPalette.signal);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark theme mirrors the tokens', () {
      final ThemeData theme = AppTheme.dark;

      expect(theme.scaffoldBackgroundColor, AppPalette.focusFieldDark);
      expect(theme.colorScheme.onSurface, AppPalette.inkDark);
      expect(theme.colorScheme.onSurfaceVariant, AppPalette.inkMutedDark);
      expect(theme.colorScheme.secondary, AppPalette.signal);
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('every phase has a light and a dark field colour', () {
      final List<Color> fields = <Color>[
        AppPalette.focusFieldLight,
        AppPalette.focusFieldDark,
        AppPalette.shortBreakFieldLight,
        AppPalette.shortBreakFieldDark,
        AppPalette.longBreakFieldLight,
        AppPalette.longBreakFieldDark,
      ];

      expect(fields.toSet().length, fields.length);
    });
  });
}
