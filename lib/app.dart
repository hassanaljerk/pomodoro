import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/features/shell/presentation/app_shell.dart';

/// A plain page transition — no Material route, no platform-specific chrome.
PageRoute<T> _pageRoute<T>(RouteSettings settings, WidgetBuilder builder) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) =>
        builder(context),
  );
}

/// Root widget.
///
/// [WidgetsApp] (not [MaterialApp]) supplies the three things a Flutter app
/// cannot live without — MediaQuery, Directionality and a Navigator — while
/// leaving every visual decision to `core/design`.
class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: AppConstants.appName,
      color: AppColors.background,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: _pageRoute,
      // WidgetsApp installs its own DefaultTextStyle; this one replaces the
      // framework default so every Text in the app starts from our body style.
      home: const DefaultTextStyle(
        style: AppTextStyles.body,
        child: const AppShell(),
      ),
    );
  }
}
