import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/widgets/app_background.dart';
import 'package:pomodoro/core/widgets/pill_nav.dart';
import 'package:pomodoro/features/activity_log/presentation/screens/activity_screen.dart';
import 'package:pomodoro/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:pomodoro/features/timer/presentation/screens/timer_screen.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The app frame: background, tab stack and the bottom bar.
///
/// There is no Scaffold, no AppBar and no BottomNavigationBar — this is the
/// whole chrome, built from Stack/Column/Padding.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AppBackground(
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const <Widget>[
                  TimerScreen(),
                  TasksScreen(),
                  ActivityScreen(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                AppSpacing.s3,
              ),
              child: PillNav(
                index: _index,
                labels: <String>[l10n.timer, l10n.tasks, l10n.activity],
                onChanged: (int value) => setState(() => _index = value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
