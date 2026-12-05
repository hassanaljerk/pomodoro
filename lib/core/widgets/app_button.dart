import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The primary action: a filled accent pill with a soft glow underneath.
///
/// Deliberately the only filled control in the app — if two things look this
/// loud, one of them is wrong.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final AppIconType? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x5,
            vertical: 17,
          ),
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x4D6366F1),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                AppIcon(icon!, size: 16, color: const Color(0xFFFFFFFF), strokeWidth: 2.2),
                const SizedBox(width: AppSpacing.x1),
              ],
              Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: const Color(0xFFFFFFFF),
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A circular, hairline-bordered icon button for secondary actions.
class GhostIconButton extends StatelessWidget {
  const GhostIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 56,
    this.iconSize = 20,
  });

  final AppIconType icon;
  final VoidCallback? onTap;

  /// Screen-reader label; the icon carries no text.
  final String? label;

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(color: AppColors.border, width: AppSpacing.hairline),
          ),
          child: Center(
            child: AppIcon(icon, size: iconSize, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
