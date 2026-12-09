import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/widgets/app_background.dart';
import 'package:pomodoro/core/widgets/pill_nav.dart';
import 'package:pomodoro/features/activity_log/presentation/screens/activity_screen.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/review/presentation/screens/review_screen.dart';
import 'package:pomodoro/features/shell/application/shell_providers.dart';
import 'package:pomodoro/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:pomodoro/features/timer/presentation/screens/timer_screen.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The app frame: background, tab stack and the bottom bar.
///
/// There is no Scaffold, no AppBar and no BottomNavigationBar — this is the
/// whole chrome, built from Stack/Column/Padding. The bar is full-bleed so it
/// reads as the bottom edge of the instrument, not as a floating control.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int index = ref.watch(selectedTabProvider);
    final AppLocalizations l10n = context.l10n;
    final List<ReviewEntry> reviews =
        ref.watch(reviewsProvider).value ?? const <ReviewEntry>[];
    final int dueReviews = reviews
        .where((ReviewEntry entry) => !entry.mastered && entry.dueToday)
        .length;

    return AppBackground(
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: _TabSwitcher(
                      index: index,
                      children: const <Widget>[
                        TimerScreen(),
                        TasksScreen(),
                        ReviewScreen(),
                        ActivityScreen(),
                      ],
                    ),
                  ),
                ),
                PillNav(
                  index: index,
                  labels: <String>[
                    l10n.home,
                    l10n.tasks,
                    l10n.review,
                    l10n.history,
                  ],
                  badgeCount: dueReviews,
                  onChanged: (int value) =>
                      ref.read(selectedTabProvider.notifier).select(value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cross-fades and nudges the tab content in the direction of travel.
///
/// The stack itself is an [IndexedStack], so every tab keeps its scroll
/// position; only the incoming tab is animated, which is enough to read as a
/// change of place rather than a repaint.
class _TabSwitcher extends StatefulWidget {
  const _TabSwitcher({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<_TabSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );

  int _previous = 0;

  @override
  void didUpdateWidget(_TabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;

    _previous = oldWidget.index;
    if (context.reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double direction =
        (widget.index >= _previous ? 1 : -1) * (rtl ? -1 : 1);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: 0.55 + 0.45 * t,
          child: Transform.translate(
            offset: Offset(direction * 14 * (1 - t), 0),
            child: child,
          ),
        );
      },
      child: IndexedStack(index: widget.index, children: widget.children),
    );
  }
}
