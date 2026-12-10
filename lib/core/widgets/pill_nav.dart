import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The FocusFlow bottom bar: a floating white card, 28dp corners, a violet
/// shadow, four icon-and-label tabs and a red count where reviews are due.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.labels = const <String>['Home', 'Tasks', 'Review', 'History'],
    this.badgeCount = 0,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  /// A count on the Review tab when reviews are due.
  final int badgeCount;

  static const double height = 64;

  static const List<AppIconType> _icons = <AppIconType>[
    AppIconType.timer,
    AppIconType.tasks,
    AppIconType.review,
    AppIconType.history,
  ];

  static const List<String> _keys = <String>[
    'nav-home',
    'nav-tasks',
    'nav-review',
    'nav-history',
  ];

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final int count = labels.length;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
      child: Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: t.isDark
                  ? const Color(0x4D000000)
                  : t.accent.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
          border: t.isDark
              ? Border.all(color: t.hairline, width: t.borderWidth)
              : null,
        ),
        padding: EdgeInsetsDirectional.only(
          top: 10,
          bottom: 10 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < count; i++)
              Expanded(
                child: _NavItem(
                  key: ValueKey<String>(_keys[i]),
                  icon: _icons[i],
                  label: labels[i],
                  selected: i == index,
                  badge: i == 2 && badgeCount > 0 ? '$badgeCount' : null,
                  onTap: () => onChanged(i),
                ),
              ),
          ],
        ),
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
    this.badge,
  });

  final AppIconType icon;
  final String label;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final Color foreground = selected ? t.accent : t.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                AppIcon(icon, size: 24, color: foreground),
                if (badge != null)
                  Positioned(
                    right: -9,
                    top: -7,
                    child: FfBadge(count: badge!),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: t.fontBody,
                fontSize: 12,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
