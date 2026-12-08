// ignore_for_file: deprecated_member_use
// Flutter 3.50 deprecates `package:flutter/material.dart` in favour of
// `package:material_ui/material_ui.dart`; see AGENTS.md §5. The widgets used
// here are the same ones, so the import moves once the SDK ships the rename.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/shell/presentation/app_shell.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// Root widget.
///
/// [MaterialApp] supplies MediaQuery, Directionality, a Navigator and the
/// localisations that dialogs, sheets and text fields need. The frame is ours:
/// [AppRoot] resolves the skin and the mode accent, tweens them, and hands them
/// to [AppShell].
class PomodoroApp extends ConsumerWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PomodoroSettings settings = ref.watch(settingsProvider);

    final AppTokens light = AppTokens.base(settings.skin, Brightness.light);
    final AppTokens dark = AppTokens.base(settings.skin, Brightness.dark);

    return MaterialApp(
      onGenerateTitle: (BuildContext context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      locale: resolveLocale(settings.language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: switch (settings.appearance) {
        AppAppearance.system => ThemeMode.system,
        AppAppearance.dark => ThemeMode.dark,
        AppAppearance.light => ThemeMode.light,
      },
      theme: buildMaterialTheme(
        light,
        AppType(light, arabic: false),
      ),
      darkTheme: buildMaterialTheme(
        dark,
        AppType(dark, arabic: false),
      ),
      // The builder wraps the Navigator, not just the home route, so screens
      // pushed on top (Settings) also see the tokens.
      builder: (BuildContext context, Widget? child) => AppRoot(
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AppShell(),
    );
  }
}

/// Resolves the effective brightness, the skin and the mode accent, then keeps
/// them in scope for every route.
class AppRoot extends ConsumerWidget {
  const AppRoot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PomodoroSettings settings = ref.watch(settingsProvider);
    final Brightness platform = MediaQuery.platformBrightnessOf(context);

    final Brightness brightness = switch (settings.appearance) {
      AppAppearance.system => platform,
      AppAppearance.dark => Brightness.dark,
      AppAppearance.light => Brightness.light,
    };

    final SessionType phase = ref.watch(
      timerProvider.select((TimerState state) => state.phase),
    );

    final AppTokens base = AppTokens.base(settings.skin, brightness);
    final AppTokens tokens = base.withAccent(
      ModeColors.forType(phase, brightness, skin: settings.skin),
    );
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final AppType type = AppType(tokens, arabic: arabic);

    return AnimatedAppTheme(
      tokens: tokens,
      arabic: arabic,
      reduceMotion: settings.reduceMotion,
      child: Theme(
        data: buildMaterialTheme(tokens, type),
        child: Material(
          type: MaterialType.transparency,
          textStyle: type.body,
          child: child,
        ),
      ),
    );
  }
}
