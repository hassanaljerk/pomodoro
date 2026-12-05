import 'package:flutter/material.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/theme/app_theme.dart';
import 'package:pomodoro/features/timer/presentation/screens/timer_screen.dart';

/// Root widget: themes, app metadata and the initial route.
///
/// Navigation becomes a `NavigationBar` shell in Task 9; until then the timer
/// screen is the single destination.
class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const TimerScreen(),
    );
  }
}
