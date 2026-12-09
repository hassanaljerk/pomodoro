import 'package:flutter/material.dart';
import 'ff_screens.dart';
import 'ff_theme.dart';
import 'ff_widgets.dart';

/// الواجهة الرئيسية: استدعِ FocusFlowShell() من مشروعك.
class FocusFlowShell extends StatefulWidget {
  const FocusFlowShell({super.key});
  @override
  State<FocusFlowShell> createState() => _FocusFlowShellState();
}

class _FocusFlowShellState extends State<FocusFlowShell> {
  int index = 0;
  final tasks = <TaskItem>[
    TaskItem('Study for Exam', 25, done: true),
    TaskItem('Read a Book', 30),
    TaskItem('Work on Project', 50),
    TaskItem('Exercise', 25),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ffDarkMode,
      builder: (_, dark, __) {
        final t = FF(dark);
        final pages = [
          HomeScreen(t: t, taskTitle: 'Study for Exam', nextUp: 'Read a Book'),
          TasksScreen(t: t, tasks: tasks, onChanged: () => setState(() {})),
          ReviewScreen(t: t),
          HistoryScreen(t: t),
        ];
        return Scaffold(
          backgroundColor: t.bg,
          body: Container(
            decoration: BoxDecoration(gradient: t.bgGradient),
            child: SafeArea(bottom: false, child: IndexedStack(index: index, children: pages)),
          ),
          bottomNavigationBar: FBottomNav(
            t: t,
            index: index,
            reviewBadge: 2,
            onTap: (i) => setState(() => index = i),
          ),
        );
      },
    );
  }
}
