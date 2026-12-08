import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/widgets/app_background.dart';
import 'package:pomodoro/core/widgets/pill_nav.dart';
import 'package:pomodoro/features/activity_log/presentation/screens/activity_screen.dart';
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

    return AppBackground(
      child: Column(
        children: <Widget>[
          Expanded(
            child: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: index,
                children: const <Widget>[
                  TimerScreen(),
                  TasksScreen(),
                  ActivityScreen(),
                ],
              ),
            ),
          ),
          PillNav(
            index: index,
            labels: <String>[l10n.timer, l10n.tasks, l10n.activity],
            onChanged: (int value) =>
                ref.read(selectedTabProvider.notifier).select(value),
          ),
        ],
      ),
    );
  }
}
