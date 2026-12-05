import 'package:flutter/widgets.dart';

/// Raw colour values for the app.
///
/// The UI is dark-only by design: one deep background, one raised surface, one
/// accent. Hierarchy comes from text opacity, not from more colours.
abstract final class AppColors {
  /// Page background — the darkest step.
  static const Color background = Color(0xFF0F1115);

  /// Panels and controls sitting on the background.
  static const Color surface = Color(0xFF181B22);

  /// One step above [surface] (pressed states, nested panels).
  static const Color surfaceRaised = Color(0xFF1F232C);

  /// Translucent surface used for glass panels over the background gradient.
  static const Color surfaceGlass = Color(0xB8181B22);

  /// 1px hairline: rgba(255, 255, 255, 0.08).
  static const Color border = Color(0x14FFFFFF);

  /// Slightly stronger hairline for focus rings and dividers on raised surfaces.
  static const Color borderStrong = Color(0x26FFFFFF);

  /// The single accent. Used for state and emphasis, never for decoration.
  static const Color accent = Color(0xFF6366F1);

  /// Accent at low alpha — selection fills, glows.
  static const Color accentMuted = Color(0x2E6366F1);

  static const Color textPrimary = Color(0xEBFFFFFF); // 92%
  static const Color textSecondary = Color(0x9EFFFFFF); // 62%
  static const Color textTertiary = Color(0x70FFFFFF); // 44%
  static const Color textDisabled = Color(0x4DFFFFFF); // 30%

  /// Destructive actions only.
  static const Color danger = Color(0xFFF87171);

  /// Positive confirmation only.
  static const Color success = Color(0xFF10B981);
}
