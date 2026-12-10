import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_tokens.dart';

/// The FocusFlow palette.
///
/// Taken verbatim from the `focusflow` repository (`lib/main.dart`), which the
/// owner named as the design source for the QIMMAH merge: the light values are
/// its constants, and the dark values are the counterpart the same design was
/// drawn with. Widgets read them through [FfTokens] so a skin still recolours
/// the app; the `industrial` skin resolves to these values exactly.
abstract final class Ff {
  static const Color primary = Color(0xFF5B3FD9);
  static const Color primary2 = Color(0xFF8A6CF5);
  static const Color soft = Color(0xFFEDE8FF);
  static const Color bgTop = Color(0xFFE6E0FA);
  static const Color bgBottom = Color(0xFFF6F3FF);
  static const Color text = Color(0xFF1E1A3C);
  static const Color muted = Color(0xFF7B7797);
  static const Color green = Color(0xFF3DB26B);
  static const Color red = Color(0xFFE5484D);
  static const Color orange = Color(0xFFF5A524);

  static const Color darkBg = Color(0xFF0A0920);
  static const Color darkCard = Color(0xFF14123A);
  static const Color darkSoft = Color(0xFF1D1A4A);
  static const Color darkBorder = Color(0xFF2B2866);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFF9A98C4);
}

/// FocusFlow helpers on top of the resolved tokens.
extension FfTokens on AppTokens {
  /// The second stop of the FocusFlow gradient: `#8A6CF5` in the brand light
  /// theme, and a lightened accent in every other skin or brightness.
  Color get accentAlt {
    // The focus accent in the QIMMAH skin is FocusFlow's own violet, so its
    // second stop is the design's `#8A6CF5` exactly. Break modes and the other
    // skins get a lightened version of their own accent instead.
    if (accent == Ff.primary) return Ff.primary2;
    if (accent == const Color(0xFF9B7BFF)) return const Color(0xFFB49CFF);
    return Color.lerp(
      accent,
      const Color(0xFFFFFFFF),
      isDark ? 0.30 : 0.42,
    )!;
  }

  /// The pale lavender inside cards: icon wells, inner boxes, quiet chips.
  Color get softFill {
    if (skin == AppSkin.industrial) {
      return isDark ? Ff.darkSoft : Ff.soft;
    }
    return Color.lerp(surface, accent, isDark ? 0.20 : 0.12)!;
  }

  /// FocusFlow's lifted card shadow: a violet bloom on light, a deep shade on
  /// dark, where a coloured glow would only read as noise.
  List<BoxShadow> get ffShadow => <BoxShadow>[
        BoxShadow(
          color: isDark
              ? const Color(0x66000000)
              : accent.withValues(alpha: 0.08),
          blurRadius: isDark ? 12 : 18,
          offset: const Offset(0, 6),
        ),
      ];

  /// The softer shadow under the bottom bar and ghost controls.
  List<BoxShadow> get ffShadowSoft => <BoxShadow>[
        BoxShadow(
          color: isDark
              ? const Color(0x4D000000)
              : accent.withValues(alpha: 0.10),
          blurRadius: isDark ? 10 : 16,
          offset: const Offset(0, 4),
        ),
      ];
}
