/// The spacing grid.
///
/// Everything sits on a 4dp grid. The `x*` names are the Phase 1 aliases kept
/// while the screens are migrated; new code uses `s*`.
abstract final class AppSpacing {
  /// 4dp — the base unit.
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
  static const double s16 = 64;

  /// Hairline width for every border in the app.
  static const double hairline = 1;

  /// The screen inset.
  static const double screen = 20;

  /// Minimum touch target, per the accessibility rules.
  static const double touch = 48;

  // Phase 1 aliases — still used by widgets that have not been redesigned yet.
  static const double half = 4;
  static const double x1 = 8;
  static const double x2 = 16;
  static const double x3 = 24;
  static const double x4 = 32;
  static const double x5 = 40;
  static const double x6 = 48;
  static const double x8 = 64;

  static const double radiusSm = 4;
  static const double radiusMd = 6;
  static const double radiusLg = 8;

  /// Fully rounded — circles and pills.
  static const double radiusPill = 999;
}
