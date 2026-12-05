/// The 8pt spacing system. Every gap, padding and inset in the app comes from
/// here — if a value is not on this scale, it is a mistake.
abstract final class AppSpacing {
  /// 4 — half step, only for optical alignment inside dense rows.
  static const double half = 4;

  static const double x1 = 8;
  static const double x2 = 16;
  static const double x3 = 24;
  static const double x4 = 32;
  static const double x5 = 40;
  static const double x6 = 48;
  static const double x8 = 64;

  /// Hairline width for every border in the app.
  static const double hairline = 1;

  static const double radiusSm = 12;
  static const double radiusMd = 20;
  static const double radiusLg = 28;

  /// Fully rounded — pills and circles.
  static const double radiusPill = 999;
}
