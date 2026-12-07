// ignore_for_file: deprecated_member_use
// Flutter 3.50 deprecates `package:flutter/material.dart` in favour of
// `package:material_ui/material_ui.dart`; see AGENT.md §5 (Task 15). The
// widgets used here are the same ones, so the import moves once the SDK ships
// the rename.
import 'package:flutter/material.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/features/shell/presentation/app_shell.dart';

/// A plain page transition — no platform-specific chrome.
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

/// The Material theme, built entirely from the tokens in `core/design`.
///
/// Material is present for its *behaviour* — bottom sheets, dialogs, text
/// fields, localisations — not for its look. Every colour, radius and type
/// style below comes from the design system, and the splash/highlight are
/// switched off because `Pressable` already answers the tap.
ThemeData _buildTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.dark,
  );

  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: scheme.copyWith(
      primary: AppColors.accent,
      onPrimary: const Color(0xFFFFFFFF),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.surfaceRaised,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    hoverColor: const Color(0x00000000),
    textTheme: const TextTheme(
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      titleMedium: AppTextStyles.title,
      labelLarge: AppTextStyles.label,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.accent,
      selectionColor: AppColors.accentMuted,
      selectionHandleColor: AppColors.accent,
    ),
  );
}

/// Root widget.
///
/// [MaterialApp] supplies MediaQuery, Directionality, a Navigator and the
/// localisations that `showModalBottomSheet`, `showDialog` and `TextField`
/// require. The frame is still ours: [AppShell] draws the background, the tabs
/// and the pill nav, and the [Material] below is transparent and only forwards
/// the body text style.
class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  static final ThemeData _theme = _buildTheme();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      color: AppColors.background,
      debugShowCheckedModeBanner: false,
      theme: _theme,
      pageRouteBuilder: _pageRoute,
      home: const Material(
        type: MaterialType.transparency,
        textStyle: AppTextStyles.body,
        child: AppShell(),
      ),
    );
  }
}
