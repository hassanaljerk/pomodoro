import 'package:flutter/animation.dart';

/// Motion tokens. Durations are deliberately few: 120 for touch feedback, 250
/// for a state change, 500 for a colour/theme change, 1000 for a full second of
/// the dial.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration accent = Duration(milliseconds: 500);
  static const Duration slow = Duration(milliseconds: 1000);
  static const Duration crossFade = Duration(milliseconds: 600);

  /// A skin switch. Slightly quicker than a mode change: the whole frame
  /// changes shape, so it should land rather than drift.
  static const Duration skin = Duration(milliseconds: 400);

  static const Curve ease = Curves.easeOutCubic;

  /// A soft spring for the nav indicator and sheet entrances. `Curves.easeOutBack`
  /// overshoots too much at this scale, so this is a gentler cubic.
  static const Curve spring = Cubic(0.18, 0.89, 0.32, 1.04);

  /// Delay between list rows.
  static const Duration stagger = Duration(milliseconds: 60);

  /// Collapses a duration to zero when the user asked for reduced motion.
  static Duration respect(Duration value, bool reduceMotion) =>
      reduceMotion ? Duration.zero : value;
}
