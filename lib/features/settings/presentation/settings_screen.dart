import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50, the
// widgets are not. The developer panel needs Material's Slider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_background.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/scenes/application/scene_providers.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/scenes/domain/scene_registry.dart';
import 'package:pomodoro/features/scenes/presentation/scene_picker_sheet.dart';
import 'package:pomodoro/features/settings/application/reset_all_data.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/presentation/skin_picker_sheet.dart';
import 'package:pomodoro/l10n/l10n.dart';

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
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Five taps on the version reveal the scene tools.
  int _versionTaps = 0;
  bool _developer = false;

  void _tapVersion() {
    if (_developer) return;
    _versionTaps += 1;
    if (_versionTaps >= 5) setState(() => _developer = true);
  }

  /// Asks first, then wipes. The dialog is the only Material surface here: it
  /// already handles dismissal, scrim and the back button correctly.
  Future<void> _confirmReset(BuildContext context) async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final AppTokens tokens = dialogContext.tokens;
        return AlertDialog(
          backgroundColor: tokens.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radius),
            side: BorderSide(color: tokens.hairline, width: tokens.borderWidth),
          ),
          title: Text(l10n.resetAllData, style: dialogContext.type.title),
          content: Text(l10n.resetAllDataBody, style: dialogContext.type.body),
          actions: <Widget>[
            _DialogButton(
              label: l10n.cancel,
              onTap: () => Navigator.of(dialogContext).pop(false),
            ),
            _DialogButton(
              label: l10n.reset,
              danger: true,
              onTap: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await ref.read(resetAllDataProvider)();
    if (context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final PomodoroSettings settings = ref.watch(settingsProvider);
    final SettingsController controller = ref.read(settingsProvider.notifier);
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return AppBackground(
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
                    label: l10n.back,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Text(
                      l10n.settings,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.title,
                    ),
                  ),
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
                  _SectionLabel(l10n.language),
                  const SizedBox(height: AppSpacing.s2),
                  SegmentedControl<AppLanguage>(
                    values: AppLanguage.values,
                    labels: <String>[l10n.system, 'English', 'العربية'],
                    selected: settings.language,
                    onChanged: (AppLanguage value) =>
                        unawaited(controller.setLanguage(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.appearance),
                  const SizedBox(height: AppSpacing.s2),
                  SegmentedControl<AppAppearance>(
                    values: AppAppearance.values,
                    labels: <String>[l10n.system, l10n.dark, l10n.light],
                    selected: settings.appearance,
                    onChanged: (AppAppearance value) =>
                        unawaited(controller.setAppearance(value)),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _ValueRow(
                    label: l10n.appStyle,
                    value: skinLabel(settings.skin, l10n),
                    onTap: () => unawaited(openSkinPicker(context, ref)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.scene),
                  const SizedBox(height: AppSpacing.s2),
                  _ValueRow(
                    label: l10n.background,
                    value: SceneRegistry.labelFor(settings.sceneId, l10n),
                    onTap: () => unawaited(openScenePicker(context, ref)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.timer),
                  const SizedBox(height: AppSpacing.s2),
                  _StepperRow(
                    label: l10n.focus,
                    value: settings.focusMinutes,
                    suffix: l10n.minutesShort,
                    min: 1,
                    max: 90,
                    onChanged: (int value) =>
                        unawaited(controller.setFocusMinutes(value)),
                  ),
                  _StepperRow(
                    label: l10n.shortBreak,
                    value: settings.shortBreakMinutes,
                    suffix: l10n.minutesShort,
                    min: 1,
                    max: 30,
                    onChanged: (int value) =>
                        unawaited(controller.setShortBreakMinutes(value)),
                  ),
                  _StepperRow(
                    label: l10n.longBreak,
                    value: settings.longBreakMinutes,
                    suffix: l10n.minutesShort,
                    min: 5,
                    max: 60,
                    onChanged: (int value) =>
                        unawaited(controller.setLongBreakMinutes(value)),
                  ),
                  _StepperRow(
                    label: l10n.sessionsBeforeLongBreak,
                    value: settings.longBreakEvery,
                    suffix: '',
                    min: 1,
                    max: 8,
                    onChanged: (int value) =>
                        unawaited(controller.setLongBreakEvery(value)),
                  ),
                  _ToggleRow(
                    label: l10n.autoStartNext,
                    value: settings.autoStartNext,
                    onChanged: (bool value) =>
                        unawaited(controller.setAutoStartNext(value)),
                  ),
                  _ToggleRow(
                    label: l10n.notifications,
                    value: settings.notificationsEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setNotificationsEnabled(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.soundAndHaptics),
                  const SizedBox(height: AppSpacing.s2),
                  _ToggleRow(
                    label: l10n.completionChime,
                    value: settings.soundEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setSoundEnabled(value)),
                  ),
                  _ToggleRow(
                    label: l10n.haptics,
                    value: settings.hapticsEnabled,
                    onChanged: (bool value) =>
                        unawaited(controller.setHapticsEnabled(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.accessibility),
                  const SizedBox(height: AppSpacing.s2),
                  _ToggleRow(
                    label: l10n.reduceMotion,
                    value: settings.reduceMotion,
                    onChanged: (bool value) =>
                        unawaited(controller.setReduceMotion(value)),
                  ),
                  _ToggleRow(
                    label: l10n.keepAwake,
                    value: settings.keepAwake,
                    onChanged: (bool value) =>
                        unawaited(controller.setKeepAwake(value)),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _SectionLabel(l10n.data),
                  const SizedBox(height: AppSpacing.s2),
                  _ValueRow(
                    label: l10n.resetAllData,
                    value: '',
                    danger: true,
                    onTap: () => unawaited(_confirmReset(context)),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  const Hairline(),
                  const SizedBox(height: AppSpacing.s3),
                  Text(l10n.about, style: type.overline),
                  const SizedBox(height: AppSpacing.s1),
                  Pressable(
                    onTap: _tapVersion,
                    child: Text(
                      '${l10n.appName} ${AppConstants.appVersion}',
                      style: type.caption,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(l10n.appTagline, style: type.caption),
                  if (_developer) ...<Widget>[
                    const SizedBox(height: AppSpacing.s6),
                    _DeveloperPanel(settings: settings),
                  ],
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
    return Text(text, style: context.type.overline);
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  /// Paints the label in the warning colour: this row destroys something.
  final bool danger;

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
              Expanded(
                child: Text(
                  label,
                  style: danger ? type.body.copyWith(color: t.warning) : type.body,
                ),
              ),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: type.caption.copyWith(color: t.muted),
                ),
              ),
              if (onTap != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s2),
                AppIcon(
                  AppIconType.chevronRight,
                  size: 14,
                  color: t.muted,
                  directional: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A flat dialog action: no Material button, no elevation, 48dp tall.
class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Pressable(
      onTap: onTap,
      scale: 0.96,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touch),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        child: Text(
          label,
          style: type.body.copyWith(color: danger ? t.warning : t.ink),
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

/// Scene tools, hidden behind five taps on the version.
///
/// Deliberately plain: it is a workbench, not a feature. Everything it changes
/// goes through the same settings the rest of the app reads.
class _DeveloperPanel extends ConsumerWidget {
  const _DeveloperPanel({required this.settings});

  final PomodoroSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;
    final double? scrub = ref.watch(debugSceneProgressProvider);
    final double value = (scrub ?? 0).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.developer, style: type.overline),
        const SizedBox(height: AppSpacing.s3),
        Text(l10n.quality, style: type.caption.copyWith(color: t.muted)),
        const SizedBox(height: AppSpacing.s2),
        SegmentedControl<SceneQualityPreference>(
          values: SceneQualityPreference.values,
          labels: <String>[l10n.auto, l10n.high, l10n.low],
          selected: settings.sceneQuality,
          onChanged: (SceneQualityPreference quality) => unawaited(
            ref.read(settingsProvider.notifier).setSceneQuality(quality),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Row(
          children: <Widget>[
            Text(l10n.scrubProgress, style: type.caption.copyWith(color: t.muted)),
            const Spacer(),
            Text(
              '${(value * 100).round()}%',
              style: type.caption.copyWith(color: t.ink),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 2,
            activeTrackColor: t.accent,
            inactiveTrackColor: t.hairline,
            thumbColor: t.accent,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
          ),
          child: Slider(
            value: value,
            onChanged: (double next) =>
                ref.read(debugSceneProgressProvider.notifier).update(next),
          ),
        ),
        Row(
          children: <Widget>[
            _DevAction(
              label: l10n.auto,
              onTap: () =>
                  ref.read(debugSceneProgressProvider.notifier).update(null),
            ),
            const SizedBox(width: AppSpacing.s4),
            _DevAction(
              label: l10n.playFinale,
              onTap: () => ref
                  .read(debugSceneProgressProvider.notifier)
                  .update(0.93),
            ),
          ],
        ),
      ],
    );
  }
}

class _DevAction extends StatelessWidget {
  const _DevAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.hairline, width: t.borderWidth),
        ),
        child: Text(label, style: type.caption.copyWith(color: t.ink)),
      ),
    );
  }
}
