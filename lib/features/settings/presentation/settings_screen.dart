import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50, the
// widgets are not. The reset confirmation uses Material's AlertDialog.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/design/focusflow.dart';
import 'package:pomodoro/core/widgets/app_background.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/settings/application/reset_all_data.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/presentation/skin_picker_sheet.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The generated splash copy of the official logo — the only image the app
/// ships. The master PNG stays read-only under `branding/original/`.
const String _brandMark = 'branding/generated/splash/qimmah_splash.png';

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
    final AppTokens t = context.tokens;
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
                  FfCircleIcon(
                    icon: AppIconType.chevronLeft,
                    label: l10n.back,
                    margin: EdgeInsets.zero,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.settings,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: t.fontHeading,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: t.ink,
                      ),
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
                  const SizedBox(height: AppSpacing.s4),
                  Text(l10n.about, style: type.overline),
                  const SizedBox(height: AppSpacing.s3),
                  Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(t.radius),
                        child: Image.asset(
                          _brandMark,
                          key: const ValueKey<String>('about-logo'),
                          width: 48,
                          height: 48,
                          filterQuality: FilterQuality.medium,
                          // The asset is bundled, but a missing file must never
                          // take the settings screen down with it.
                          errorBuilder: (
                            BuildContext context,
                            Object error,
                            StackTrace? stack,
                          ) =>
                              const SizedBox(width: 48, height: 48),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${l10n.appName} ${AppConstants.appVersion}',
                              style: type.label,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              l10n.appTagline,
                              style: type.caption.copyWith(color: t.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
    final AppTokens t = context.tokens;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: t.fontHeading,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: t.ink,
        ),
      ),
    );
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
          margin: const EdgeInsetsDirectional.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: t.ffShadowSoft,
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
    final AppTokens t = context.tokens;
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: t.ffShadowSoft,
      ),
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
    final AppTokens t = context.tokens;
    return Container(
      height: AppSpacing.touch,
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: t.ffShadowSoft,
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: context.type.body)),
          ToggleSwitch(value: value, onChanged: onChanged, label: label),
        ],
      ),
    );
  }
}
