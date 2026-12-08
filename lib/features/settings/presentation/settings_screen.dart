import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

/// Opens the settings screen. Material's route machinery, our transition.
Future<void> openSettings(BuildContext context) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: AppMotion.base,
      reverseTransitionDuration: AppMotion.base,
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) =>
          const SettingsScreen(),
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<double> curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.ease,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// The settings screen.
///
/// A full page rather than a sheet: there are enough sections that a sheet
/// would either scroll inside a scroll or grow past the keyboard. Task 1 lays
/// out every section; Tasks 2, 5, 24 and 25 fill the pickers.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PomodoroSettings settings = ref.watch(settingsProvider);
    final SettingsController controller = ref.read(settingsProvider.notifier);
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Container(
      color: t.background,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.screen,
                0,
              ),
              child: Row(
                children: <Widget>[
                  SquareIconButton(
                    icon: AppIconType.chevronLeft,
                    label: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Text('Settings', style: type.title),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.s4,
                  AppSpacing.screen,
                  AppSpacing.s10,
                ),
                children: <Widget>[
                  const _SectionLabel('Language'),
                  const SizedBox(height: AppSpacing.s2),
                  SegmentedControl<AppLanguage>(
                    values: AppLanguage.values,
                    labels: const <String>['System', 'English', 'العربية'],
                    selected: settings.language,
                    onChanged: (AppLanguage value) =>
                        unawaited(controller.setLanguage(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const _SectionLabel('Appearance'),
                  const SizedBox(height: AppSpacing.s2),
                  SegmentedControl<AppAppearance>(
                    values: AppAppearance.values,
                    labels: const <String>['System', 'Dark', 'Light'],
                    selected: settings.appearance,
                    onChanged: (AppAppearance value) =>
                        unawaited(controller.setAppearance(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const _SectionLabel('Scene'),
                  const SizedBox(height: AppSpacing.s2),
                  const _ValueRow(
                    label: 'Background',
                    value: 'Melting ice',
                    onTap: null,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const _SectionLabel('Timer'),
                  const SizedBox(height: AppSpacing.s2),
                  _StepperRow(
                    label: 'Focus',
                    value: settings.focusMinutes,
                    suffix: 'min',
                    min: 1,
                    max: 90,
                    onChanged: (int value) =>
                        unawaited(controller.setFocusMinutes(value)),
                  ),
                  _StepperRow(
                    label: 'Short break',
                    value: settings.shortBreakMinutes,
                    suffix: 'min',
                    min: 1,
                    max: 30,
                    onChanged: (int value) =>
                        unawaited(controller.setShortBreakMinutes(value)),
                  ),
                  _StepperRow(
                    label: 'Long break',
                    value: settings.longBreakMinutes,
                    suffix: 'min',
                    min: 5,
                    max: 60,
                    onChanged: (int value) =>
                        unawaited(controller.setLongBreakMinutes(value)),
                  ),
                  _StepperRow(
                    label: 'Sessions before long break',
                    value: settings.longBreakEvery,
                    suffix: '',
                    min: 1,
                    max: 8,
                    onChanged: (int value) =>
                        unawaited(controller.setLongBreakEvery(value)),
                  ),
                  _ToggleRow(
                    label: 'Auto-start next session',
                    value: settings.autoStartNext,
                    onChanged: (bool value) =>
                        unawaited(controller.setAutoStartNext(value)),
                  ),
                  _ToggleRow(
                    label: 'Notifications',
                    value: settings.notificationsEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setNotificationsEnabled(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const _SectionLabel('Sound and haptics'),
                  const SizedBox(height: AppSpacing.s2),
                  _ToggleRow(
                    label: 'Completion chime',
                    value: settings.soundEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setSoundEnabled(value)),
                  ),
                  _ToggleRow(
                    label: 'Haptics',
                    value: settings.hapticsEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setHapticsEnabled(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  const _SectionLabel('Accessibility'),
                  const SizedBox(height: AppSpacing.s2),
                  _ToggleRow(
                    label: 'Reduce motion',
                    value: settings.reduceMotion,
                    onChanged: (bool value) =>
                        unawaited(controller.setReduceMotion(value)),
                  ),
                  _ToggleRow(
                    label: 'Keep screen awake while running',
                    value: settings.keepAwake,
                    onChanged: (bool value) =>
                        unawaited(controller.setKeepAwake(value)),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  const Hairline(),
                  const SizedBox(height: AppSpacing.s3),
                  Text(
                    'Pomodoro ${AppConstants.appVersion}',
                    style: type.caption,
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text('A quiet timer for focused work.', style: type.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(), style: context.type.overline);
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Semantics(
      button: onTap != null,
      child: Pressable(
        onTap: onTap,
        scale: 0.99,
        child: Container(
          height: AppSpacing.touch,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: t.hairline, width: t.borderWidth),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(label, style: type.body)),
              Text(value, style: type.caption.copyWith(color: t.muted)),
              if (onTap != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s2),
                AppIcon(AppIconType.chevronRight, size: 14, color: t.muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.suffix,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String suffix;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: context.type.body)),
          StepperControl(
            value: value,
            suffix: suffix,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.touch,
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: context.type.body)),
          ToggleSwitch(value: value, onChanged: onChanged, label: label),
        ],
      ),
    );
  }
}
