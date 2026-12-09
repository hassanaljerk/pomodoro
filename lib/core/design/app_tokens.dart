import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_skin.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';

export 'package:pomodoro/core/design/app_skin.dart';

/// Bundled families. IBM Plex Sans Arabic also carries the Latin face, so the
/// app has one voice in both languages; Amiri and Reem Kufi are the two
/// display faces the skins ask for.
abstract final class AppFonts {
  static const String plex = 'PlexArabic';
  static const String amiri = 'Amiri';
  static const String kufi = 'ReemKufi';
}

/// The one chromatic colour per mode, per brightness. Values come from the
/// design brief; the Paper, Glass, Neon and Block skins override them.
abstract final class ModeColors {
  static Color focus(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFFFF6B52)
      : const Color(0xFFE5513B);

  static Color shortBreak(Brightness brightness) =>
      brightness == Brightness.dark
          ? const Color(0xFF3DD6B5)
          : const Color(0xFF0E8A75);

  static Color longBreak(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFF8E98FF)
      : const Color(0xFF4F5BD5);

  static const Color warning = Color(0xFFE29A00);

  static Color forType(
    SessionType type,
    Brightness brightness, {
    AppSkin skin = AppSkin.industrial,
  }) {
    switch (skin) {
      case AppSkin.industrial:
        return switch (type) {
          // The QIMMAH brand palette, derived from the FocusFlow design source:
          // one violet for focus, teal for a short break, gold for a long one.
          SessionType.focus =>
            brightness == Brightness.dark
                ? const Color(0xFF8A5CFF)
                : const Color(0xFF5B2BD9),
          SessionType.shortBreak =>
            brightness == Brightness.dark
                ? const Color(0xFF2DD4BF)
                : const Color(0xFF0E8A75),
          SessionType.longBreak =>
            brightness == Brightness.dark
                ? const Color(0xFFF5B83D)
                : const Color(0xFFB37A00),
        };
      case AppSkin.paper:
        final bool dark = brightness == Brightness.dark;
        return switch (type) {
          SessionType.focus =>
            dark ? const Color(0xFFC4576C) : const Color(0xFF8A2B3D),
          SessionType.shortBreak =>
            dark ? const Color(0xFF5C9A78) : const Color(0xFF2F6F4F),
          SessionType.longBreak =>
            dark ? const Color(0xFF6E86B8) : const Color(0xFF2D4A7C),
        };
      case AppSkin.glass:
        final bool dark = brightness == Brightness.dark;
        return switch (type) {
          SessionType.focus => const Color(0xFFE8437D),
          SessionType.shortBreak =>
            dark ? const Color(0xFF2FC4A6) : const Color(0xFF0D9A82),
          SessionType.longBreak =>
            dark ? const Color(0xFF8A8AFF) : const Color(0xFF5B5BF0),
        };
      case AppSkin.neon:
        return switch (type) {
          SessionType.focus => const Color(0xFFFF3D81),
          SessionType.shortBreak => const Color(0xFF19F0C3),
          SessionType.longBreak => const Color(0xFF8A8CFF),
        };
      case AppSkin.block:
        return switch (type) {
          SessionType.focus => const Color(0xFFFF5A36),
          SessionType.shortBreak => const Color(0xFF12B886),
          SessionType.longBreak => const Color(0xFF6C5BFF),
        };
    }
  }

  /// Picks black-ish or white for a label on [fill] by luminance, so the 4.5:1
  /// rule holds for every accent instead of trusting a per-theme constant.
  static Color onColor(Color fill, Color ink, Color paper) {
    final double l = fill.computeLuminance();
    final double onDark = (l + 0.05) / 0.06; // against #0F0E12-ish
    final double onLight = 1.05 / (l + 0.05);
    return onDark >= onLight ? ink : paper;
  }
}

/// Every visual constant the widgets read. Immutable, lerpable, and provided by
/// `AppThemeScope` so the accent can tween without rebuilding `MaterialApp`.
@immutable
class AppTokens {
  const AppTokens({
    required this.brightness,
    required this.skin,
    required this.background,
    required this.surface,
    required this.hairline,
    required this.tickOff,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.warning,
    required this.radius,
    required this.borderWidth,
    required this.fontHeading,
    required this.fontBody,
    required this.shadowOffset,
  });

  final Brightness brightness;
  final AppSkin skin;

  final Color background;
  final Color surface;
  final Color hairline;
  final Color tickOff;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color warning;

  final double radius;
  final double borderWidth;
  final String fontHeading;
  final String fontBody;
  final Offset shadowOffset;

  bool get isDark => brightness == Brightness.dark;

  bool get hasShadow => shadowOffset != Offset.zero;

  bool get glows => skin.isNeon;

  /// A translucent accent for selection fills and glows.
  Color get accentSoft => accent.withValues(alpha: isDark ? 0.18 : 0.14);

  /// A surface that reads as one step above the page.
  Color get surfaceRaised => isDark
      ? Color.lerp(surface, ink, 0.06)!
      : Color.lerp(surface, ink, 0.03)!;

  /// Ink at a secondary strength, for body copy.
  Color get inkSoft => Color.lerp(ink, background, isDark ? 0.16 : 0.18)!;

  AppTokens withAccent(Color value) => copyWith(
        accent: value,
        onAccent: ModeColors.onColor(
          value,
          const Color(0xFF0F0E12),
          const Color(0xFFFFFFFF),
        ),
      );

  AppTokens copyWith({
    Brightness? brightness,
    AppSkin? skin,
    Color? background,
    Color? surface,
    Color? hairline,
    Color? tickOff,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? warning,
    double? radius,
    double? borderWidth,
    String? fontHeading,
    String? fontBody,
    Offset? shadowOffset,
  }) {
    return AppTokens(
      brightness: brightness ?? this.brightness,
      skin: skin ?? this.skin,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      hairline: hairline ?? this.hairline,
      tickOff: tickOff ?? this.tickOff,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      warning: warning ?? this.warning,
      radius: radius ?? this.radius,
      borderWidth: borderWidth ?? this.borderWidth,
      fontHeading: fontHeading ?? this.fontHeading,
      fontBody: fontBody ?? this.fontBody,
      shadowOffset: shadowOffset ?? this.shadowOffset,
    );
  }

  /// The base palette of a skin in one brightness, with the focus colour as the
  /// starting accent.
  factory AppTokens.base(AppSkin skin, Brightness brightness) {
    final bool dark = brightness == Brightness.dark;

    Color bg;
    Color surface;
    Color hairline;
    Color tickOff;
    Color ink;
    Color muted;
    double radius;
    double borderWidth = 1;
    String heading = AppFonts.plex;
    String body = AppFonts.plex;
    Offset shadow = Offset.zero;

    switch (skin) {
      case AppSkin.industrial:
        // The default QIMMAH skin. The enum name is historical; the look is the
        // FocusFlow identity: deep navy-violet, soft lavender, 16dp surfaces.
        bg = dark ? const Color(0xFF0A0920) : const Color(0xFFF3F0FF);
        surface = dark ? const Color(0xFF14123A) : const Color(0xFFFFFFFF);
        hairline = dark ? const Color(0xFF2B2866) : const Color(0xFFDDD5FF);
        tickOff = dark ? const Color(0xFF34305E) : const Color(0xFFCFC8F0);
        ink = dark ? const Color(0xFFFFFFFF) : const Color(0xFF1A1740);
        muted = dark ? const Color(0xFFB9B6E0) : const Color(0xFF5E5A85);
        radius = 16;
        break;
      case AppSkin.paper:
        bg = dark ? const Color(0xFF1B1711) : const Color(0xFFEFE8D8);
        surface = dark ? const Color(0xFF241F18) : const Color(0xFFF7F1E3);
        hairline = dark ? const Color(0xFF3A3326) : const Color(0xFFD9CFB8);
        tickOff = dark ? const Color(0xFF453D2E) : const Color(0xFFCFC5AE);
        ink = dark ? const Color(0xFFEFE8D8) : const Color(0xFF2B2418);
        muted = dark ? const Color(0xFFA79C85) : const Color(0xFF6B604C);
        radius = 2;
        heading = AppFonts.amiri;
        break;
      case AppSkin.glass:
        bg = dark ? const Color(0xFF0C1014) : const Color(0xFFEEF2F3);
        surface = dark ? const Color(0xFF1A2229) : const Color(0xFFFFFFFF);
        hairline = dark ? const Color(0xFF2C363E) : const Color(0xFFD5DEE1);
        tickOff = dark ? const Color(0xFF39444C) : const Color(0xFFC9D3D6);
        ink = dark ? const Color(0xFFF3F7F8) : const Color(0xFF0F1418);
        muted = dark ? const Color(0xFF9AA6AC) : const Color(0xFF5F6B70);
        radius = 18;
        break;
      case AppSkin.neon:
        bg = dark ? const Color(0xFF07070F) : const Color(0xFFF4F3FF);
        surface = dark ? const Color(0xFF0D0D1A) : const Color(0xFFFFFFFF);
        hairline = dark ? const Color(0xFF232338) : const Color(0xFFDAD8F0);
        tickOff = dark ? const Color(0xFF2E2E44) : const Color(0xFFCAC8E4);
        ink = dark ? const Color(0xFFF4F4FF) : const Color(0xFF0A0918);
        muted = dark ? const Color(0xFF8A8AA8) : const Color(0xFF5E5C7A);
        radius = 6;
        heading = AppFonts.kufi;
        break;
      case AppSkin.block:
        bg = dark ? const Color(0xFF14120C) : const Color(0xFFFFF1C9);
        surface = dark ? const Color(0xFF1E1B12) : const Color(0xFFFFF8DE);
        hairline = dark ? const Color(0xFFFFF1C9) : const Color(0xFF000000);
        tickOff = dark ? const Color(0xFF4A4330) : const Color(0xFFC9B88C);
        ink = dark ? const Color(0xFFFFF1C9) : const Color(0xFF000000);
        muted = dark ? const Color(0xFFB0A585) : const Color(0xFF5A5340);
        radius = 4;
        borderWidth = 3;
        heading = AppFonts.kufi;
        shadow = const Offset(4, 4);
        break;
    }

    final Color accent = ModeColors.forType(
      SessionType.focus,
      brightness,
      skin: skin,
    );

    return AppTokens(
      brightness: brightness,
      skin: skin,
      background: bg,
      surface: surface,
      hairline: hairline,
      tickOff: tickOff,
      ink: ink,
      muted: muted,
      accent: accent,
      onAccent: ModeColors.onColor(
        accent,
        const Color(0xFF0F0E12),
        const Color(0xFFFFFFFF),
      ),
      warning: ModeColors.warning,
      radius: radius,
      borderWidth: borderWidth,
      fontHeading: heading,
      fontBody: body,
      shadowOffset: shadow,
    );
  }

  static AppTokens lerp(AppTokens a, AppTokens b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;

    Color c(Color x, Color y) => Color.lerp(x, y, t)!;

    return AppTokens(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      skin: t < 0.5 ? a.skin : b.skin,
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      hairline: c(a.hairline, b.hairline),
      tickOff: c(a.tickOff, b.tickOff),
      ink: c(a.ink, b.ink),
      muted: c(a.muted, b.muted),
      accent: c(a.accent, b.accent),
      onAccent: c(a.onAccent, b.onAccent),
      warning: c(a.warning, b.warning),
      radius: lerpDouble(a.radius, b.radius, t)!,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      fontHeading: t < 0.5 ? a.fontHeading : b.fontHeading,
      fontBody: t < 0.5 ? a.fontBody : b.fontBody,
      shadowOffset: Offset.lerp(a.shadowOffset, b.shadowOffset, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppTokens &&
        other.brightness == brightness &&
        other.skin == skin &&
        other.background == background &&
        other.surface == surface &&
        other.hairline == hairline &&
        other.tickOff == tickOff &&
        other.ink == ink &&
        other.muted == muted &&
        other.accent == accent &&
        other.onAccent == onAccent &&
        other.warning == warning &&
        other.radius == radius &&
        other.borderWidth == borderWidth &&
        other.fontHeading == fontHeading &&
        other.fontBody == fontBody &&
        other.shadowOffset == shadowOffset;
  }

  @override
  int get hashCode => Object.hash(
        brightness,
        skin,
        background,
        surface,
        hairline,
        tickOff,
        ink,
        muted,
        accent,
        onAccent,
        warning,
        radius,
        borderWidth,
        fontHeading,
        fontBody,
        shadowOffset,
      );
}
