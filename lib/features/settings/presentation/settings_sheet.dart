import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

/// Opens the settings sheet.
///
/// [enabled] is false while a phase is running: changing a duration rebuilds
/// the timer, so it is offered only when nothing is being counted down.
Future<void> showSettingsSheet(
  BuildContext context, {
  required bool enabled,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Timer settings',
    barrierColor: const Color(0xCC000000),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return SettingsSheet(enabled: enabled);
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key, required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PomodoroSettings settings = ref.watch(settingsProvider);
    final SettingsController controller = ref.read(settingsProvider.notifier);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x2),
          child: GestureDetector(
            onTap: () {},
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x3,
                AppSpacing.x2,
                AppSpacing.x3,
                AppSpacing.x3,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: AppColors.border,
                  width: AppSpacing.hairline,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text('Timer settings', style: AppTextStyles.overline),
                  const SizedBox(height: AppSpacing.x2),
                  _StepperRow(
                    label: 'Focus',
                    value: settings.focusMinutes,
                    suffix: 'min',
                    min: 5,
                    max: 120,
                    step: 5,
                    onChanged: enabled
                        ? (int v) => unawaited(controller.setFocusMinutes(v))
                        : null,
                  ),
                  _StepperRow(
                    label: 'Short break',
                    value: settings.shortBreakMinutes,
                    suffix: 'min',
                    min: 1,
                    max: 30,
                    step: 1,
                    onChanged: enabled
                        ? (int v) =>
                            unawaited(controller.setShortBreakMinutes(v))
                        : null,
                  ),
                  _StepperRow(
                    label: 'Long break',
                    value: settings.longBreakMinutes,
                    suffix: 'min',
                    min: 5,
                    max: 60,
                    step: 5,
                    onChanged: enabled
                        ? (int v) =>
                            unawaited(controller.setLongBreakMinutes(v))
                        : null,
                  ),
                  _StepperRow(
                    label: 'Long break every',
                    value: settings.longBreakEvery,
                    suffix: 'sessions',
                    min: 1,
                    max: 8,
                    step: 1,
                    onChanged: enabled
                        ? (int v) => unawaited(controller.setLongBreakEvery(v))
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  _ToggleRow(
                    label: 'Auto-start next phase',
                    value: settings.autoStartNext,
                    onChanged: enabled
                        ? (bool v) => unawaited(controller.setAutoStartNext(v))
                        : null,
                  ),
                  _ToggleRow(
                    label: 'Notifications',
                    value: settings.notificationsEnabled,
                    onChanged: (bool v) =>
                        unawaited(controller.setNotificationsEnabled(v)),
                  ),
                  if (!enabled)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.x2),
                      child: Text(
                        'Pause the timer to change the durations.',
                        style: AppTextStyles.caption,
                      ),
                    ),
                ],
              ),
            ),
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
    required this.step,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String suffix;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onChanged != null;

    final int down = value - step < min ? min : value - step;
    final int up = value + step > max ? max : value + step;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.half),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: AppTextStyles.body)),
          _GlyphButton(
            icon: AppIconType.minus,
            onTap: enabled && value > min ? () => onChanged!(down) : null,
          ),
          SizedBox(
            width: 84,
            child: Text(
              '$value $suffix',
              textAlign: TextAlign.center,
              style: AppTextStyles.label.copyWith(
                color: enabled ? AppColors.textPrimary : AppColors.textTertiary,
              ),
            ),
          ),
          _GlyphButton(
            icon: AppIconType.plus,
            onTap: enabled && value < max ? () => onChanged!(up) : null,
          ),
        ],
      ),
    );
  }
}

class _GlyphButton extends StatelessWidget {
  const _GlyphButton({required this.icon, required this.onTap});

  final AppIconType icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(
            color: AppColors.border,
            width: AppSpacing.hairline,
          ),
        ),
        child: Center(
          child: AppIcon(icon, size: 14, color: AppColors.textSecondary),
        ),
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
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: AppTextStyles.body)),
          _Toggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// A switch built from a rounded box and a travelling dot — no Material
/// `Switch`, no thumb ripple.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onChanged != null;

    return Pressable(
      onTap: enabled ? () => onChanged!(!value) : null,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: value ? AppColors.accent : AppColors.borderStrong,
            width: AppSpacing.hairline,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFFFFF),
            ),
          ),
        ),
      ),
    );
  }
}
