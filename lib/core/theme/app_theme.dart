import 'package:flutter/material.dart';
import 'package:pomodoro/core/theme/app_palette.dart';

/// Material 3 themes built from [AppPalette] — see `docs/design.md`.
///
/// The seed colour only fills in the roles the design does not pin down
/// (containers, error colours). Surface, ink and outline are set explicitly so
/// the screens do not drift back to the framework's defaults.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color field = isDark ? AppPalette.focusFieldDark : AppPalette.focusFieldLight;
    final Color ink = isDark ? AppPalette.inkDark : AppPalette.inkLight;
    final Color inkMuted = isDark ? AppPalette.inkMutedDark : AppPalette.inkMutedLight;
    final Color outline = isDark ? AppPalette.outlineDark : AppPalette.outlineLight;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2F5D50),
      brightness: brightness,
    ).copyWith(
      surface: field,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
      outline: outline,
      primary: isDark ? const Color(0xFF9CC7B6) : const Color(0xFF2F5D50),
      onPrimary: isDark ? const Color(0xFF0C1714) : const Color(0xFFF6FAF8),
      secondary: AppPalette.signal,
      onSecondary: AppPalette.signalInk,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: field,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: field,
        foregroundColor: inkMuted,
        titleTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: inkMuted,
        ),
      ),
      // Rectangular-ish, not a pill: the control should feel like a key, not a
      // chat bubble.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(160, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
