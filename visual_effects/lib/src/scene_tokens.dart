import 'package:flutter/widgets.dart';

/// The colour contract between the host app and a scene.
///
/// Deliberately small: a scene may read the page background, the surface, the
/// ink and the single accent, and nothing else. Keeping the contract narrow is
/// what lets the 18 effects be developed without the production design system.
@immutable
class SceneTokens {
  const SceneTokens({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.ink,
    required this.accent,
    required this.muted,
    this.radius = 4,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color ink;
  final Color accent;
  final Color muted;
  final double radius;

  bool get isDark => brightness == Brightness.dark;

  /// A neutral dark palette, for the gallery's default.
  static const SceneTokens dark = SceneTokens(
    brightness: Brightness.dark,
    background: Color(0xFF0F0E12),
    surface: Color(0xFF17161B),
    ink: Color(0xFFF6F8F7),
    accent: Color(0xFFFF6B52),
    muted: Color(0xFF9B9AA2),
  );

  /// A neutral light palette.
  static const SceneTokens light = SceneTokens(
    brightness: Brightness.light,
    background: Color(0xFFF6F8F7),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF0F0E12),
    accent: Color(0xFFE5513B),
    muted: Color(0xFF65656B),
  );

  @override
  bool operator ==(Object other) {
    return other is SceneTokens &&
        other.brightness == brightness &&
        other.background == background &&
        other.surface == surface &&
        other.ink == ink &&
        other.accent == accent &&
        other.muted == muted &&
        other.radius == radius;
  }

  @override
  int get hashCode => Object.hash(
        brightness,
        background,
        surface,
        ink,
        accent,
        muted,
        radius,
      );
}
