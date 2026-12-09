import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The bottom bar: a flat, full-bleed strip with one hairline on top and a 3dp
/// indicator that slides under the active tab.
///
/// No capsule, no shadow, no floating pill — the bar belongs to the frame, so
/// the only thing that moves is the indicator.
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

  /// A small dot on the Review tab when reviews are due.
  final int badgeCount;

  static const double height = 56;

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
    final double x = count <= 1 ? 0 : -1 + 2 * index / (count - 1);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.hairline, width: t.borderWidth),
        ),
      ),
      // The gesture inset is inside the strip, so the bar reaches the bottom
      // edge of the screen instead of floating above it.
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: SizedBox(
        height: height,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: AnimatedAlign(
                duration: AppMotion.base,
                curve: AppMotion.spring,
                alignment: AlignmentDirectional(x, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: 3,
                      color: t.accent,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: <Widget>[
                for (int i = 0; i < count; i++)
                  Expanded(
                    child: _NavItem(
                      key: ValueKey<String>(_keys[i]),
                      icon: _icons[i],
                      label: labels[i],
                      selected: i == index,
                      badge: i == 2 && badgeCount > 0,
                      onTap: () => onChanged(i),
                    ),
                  ),
              ],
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
    this.badge = false,
  });

  final AppIconType icon;
  final String label;
  final bool selected;
  final bool badge;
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                AppIcon(icon, size: 18, color: foreground),
                if (badge)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: t.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.caption.copyWith(
                color: foreground,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 11,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
