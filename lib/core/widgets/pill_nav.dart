import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// A floating bar that replaces the platform bottom navigation.
///
/// The selected item is a tinted capsule, so the bar has one moving highlight
/// instead of three competing states.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.labels = const <String>['Timer', 'Tasks', 'Activity'],
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  static const List<AppIconType> _icons = <AppIconType>[
    AppIconType.timer,
    AppIconType.tasks,
    AppIconType.activity,
  ];

  static const List<String> _keys = <String>[
    'nav-timer',
    'nav-tasks',
    'nav-activity',
  ];

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.hairline, width: t.borderWidth),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: _NavItem(
                key: ValueKey<String>(_keys[i]),
                icon: _icons[i],
                label: labels[i],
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
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final Color foreground = selected ? t.accent : t.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.96,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.ease,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? t.accentSoft : const Color(0x00000000),
            borderRadius: BorderRadius.circular(t.radius),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AppIcon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: type.caption.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
