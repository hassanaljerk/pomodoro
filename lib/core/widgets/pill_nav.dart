import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// A floating pill that replaces the platform bottom navigation bar.
///
/// The selected item is a filled capsule inside the pill, so the bar has one
/// moving highlight instead of three competing states.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  static const List<AppIconType> _icons = <AppIconType>[
    AppIconType.timer,
    AppIconType.tasks,
    AppIconType.activity,
  ];

  static const List<String> _labels = <String>['Timer', 'Tasks', 'Activity'];

  static const List<String> _keys = <String>['nav-timer', 'nav-tasks', 'nav-activity'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surfaceGlass,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.border, width: AppSpacing.hairline),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _labels.length; i++)
            Expanded(
              child: _NavItem(
                key: ValueKey<String>(_keys[i]),
                icon: _icons[i],
                label: _labels[i],
                selected: i == index,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppIconType icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.accent : AppColors.textTertiary;

    return Pressable(
      onTap: onTap,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentMuted : const Color(0x00000000),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected ? const Color(0x596366F1) : const Color(0x00000000),
            width: AppSpacing.hairline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AppIcon(icon, size: 17, color: foreground, strokeWidth: 1.7),
            const SizedBox(width: AppSpacing.x1),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
