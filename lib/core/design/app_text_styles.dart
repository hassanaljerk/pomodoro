import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';

/// The type scale. Four roles only; hierarchy is carried by size, weight and
/// opacity rather than by rules or boxes.
abstract final class AppTextStyles {
  /// The timer numeral. Light weight so it reads as a measurement, not a label.
  static const TextStyle display = TextStyle(
    fontSize: 72,
    height: 1.0,
    fontWeight: FontWeight.w200,
    letterSpacing: -2.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    color: AppColors.textTertiary,
  );

  /// The wordmark / screen eyebrow. Sentence case, never all caps.
  static const TextStyle overline = TextStyle(
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.textTertiary,
  );
}
