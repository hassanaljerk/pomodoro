import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/widgets/pill_nav.dart';
import 'package:pomodoro/features/activity_log/presentation/screens/activity_screen.dart';
import 'package:pomodoro/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:pomodoro/features/timer/presentation/screens/timer_screen.dart';

/// The app frame: background, ambient glow, tab stack and the floating pill.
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
    return Container(
      color: AppColors.background,
      child: Stack(
        children: <Widget>[
          const Positioned(
            top: -160,
            left: -120,
            right: -120,
            height: 480,
            child: _AmbientGlow(),
          ),
          SafeArea(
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
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.x3,
                    0,
                    AppSpacing.x3,
                    AppSpacing.x2,
                  ),
                  child: PillNav(
                    index: _index,
                    onChanged: (int value) => setState(() => _index = value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft accent wash at the top of the screen. It gives the flat background a
/// light source so the glass panels have something to sit against.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 0.9,
            colors: <Color>[Color(0x1F6366F1), Color(0x00000000)],
          ),
        ),
      ),
    );
  }
}
