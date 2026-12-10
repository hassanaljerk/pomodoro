import 'dart:async';
import 'dart:math' as math;

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/design/focusflow.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/presentation/settings_screen.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The generated splash copy of the official logo — the app's only image.
const String _brandMark = 'branding/generated/splash/qimmah_splash.png';

/// The timer tab, drawn as FocusFlow's home page: a centred title, the ring,
/// the linked task card, one gradient action and two pale ones.
///
/// All state comes from [timerProvider]; this widget only draws it and forwards
/// taps.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerState timer = ref.watch(timerProvider);
    final PomodoroSettings settings = ref.watch(settingsProvider);
    final List<TaskItem> tasks =
        ref.watch(tasksProvider).value ?? const <TaskItem>[];
    final TaskItem? linked = _linkedTask(tasks, timer.taskId);
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    final String taskLabel = linked?.title ??
        (timer.taskId != null ? l10n.taskMissing : l10n.noTaskSelected);

    return ListView(
      key: const ValueKey<String>('timer-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(22, 10, 22, 20),
      children: <Widget>[
        Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                _brandMark,
                width: 30,
                height: 30,
                filterQuality: FilterQuality.medium,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stack,
                ) =>
                    const SizedBox(width: 30, height: 30),
              ),
            ),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    l10n.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: t.fontHeading,
                      fontSize: 26,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: t.ink,
                    ),
                  ),
                  Text(
                    l10n.appTagline,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: t.muted),
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: l10n.settings,
              child: Pressable(
                key: const ValueKey<String>('open-settings'),
                onTap: () => unawaited(openSettings(context)),
                scale: 0.9,
                child: SizedBox(
                  width: AppSpacing.touch,
                  height: AppSpacing.touch,
                  child: Center(
                    child: AppIcon(
                      AppIconType.sliders,
                      size: 22,
                      color: t.ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SegmentedControl<SessionType>(
          values: const <SessionType>[
            SessionType.focus,
            SessionType.shortBreak,
            SessionType.longBreak,
          ],
          labels: <String>[
            l10n.focus,
            l10n.shortBreak,
            l10n.longBreak,
          ],
          selected: timer.phase,
          onChanged: (SessionType phase) =>
              ref.read(timerProvider.notifier).selectPhase(phase),
        ),
        if (timer.isReview) ...<Widget>[
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: t.softFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${l10n.reviewMode} · '
                '${l10n.reviewStageOf(timer.reviewStage ?? 1)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.accent,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Center(
          child: FfRing(
            progress: timer.progress,
            stroke: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: 200,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _TimerDigits(
                      label: timer.timeLabel,
                      fontSize: 58,
                      style: type.display.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                      color: t.ink,
                      running: timer.isRunning,
                      reduceMotion: settings.reduceMotion,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sessionLabel(l10n, timer.phase),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: t.fontHeading,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _CycleDots(
                  position: timer.cyclePosition,
                  total: settings.longBreakEvery,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FfCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Pressable(
            onTap: () => _pickTask(context, ref, tasks),
            scale: 0.98,
            child: Row(
              children: <Widget>[
                FfCheckDot(on: linked != null),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    taskLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: t.fontBody,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: linked == null ? t.muted : t.ink,
                    ),
                  ),
                ),
                AppIcon(
                  AppIconType.chevronRight,
                  size: 18,
                  color: t.ink,
                  directional: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        AppButton(
          key: const ValueKey<String>('timer-toggle'),
          label: _actionLabel(l10n, timer),
          icon: timer.isRunning ? AppIconType.pause : AppIconType.play,
          breathing: timer.isFresh && !timer.isRunning,
          onTap: () => ref.read(timerProvider.notifier).toggle(),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: FfGhostButton(
                key: const ValueKey<String>('timer-reset'),
                icon: AppIconType.reset,
                label: l10n.reset,
                onTap: () => ref.read(timerProvider.notifier).reset(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: FfGhostButton(
                key: const ValueKey<String>('timer-skip'),
                icon: AppIconType.skip,
                label: l10n.skip,
                onTap: () => unawaited(
                  ref.read(timerProvider.notifier).skip(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            l10n.sessionOf(
              math.min(timer.cyclePosition + 1, settings.longBreakEvery),
              settings.longBreakEvery,
            ),
            textAlign: TextAlign.center,
            style: type.caption,
          ),
        ),
      ],
    );
  }
}

String _actionLabel(AppLocalizations l10n, TimerState timer) {
  if (timer.isRunning) return l10n.pause;
  if (timer.isPaused) return l10n.resume;
  return timer.isFresh ? l10n.start : l10n.resume;
}

TaskItem? _linkedTask(List<TaskItem> tasks, int? id) {
  if (id == null) return null;
  for (final TaskItem task in tasks) {
    if (task.id == id) return task;
  }
  return null;
}

/// The four cycle squares, folded to the width of the ring.
class _CycleDots extends StatelessWidget {
  const _CycleDots({required this.position, required this.total});

  final int position;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          Container(
            width: 8,
            height: 8,
            margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: i < position ? t.accent : t.accentAlt.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}

/// `25` `:` `00` — forced LTR so the clock reads the same in Arabic, with a
/// colon that breathes while the timer runs.
class _TimerDigits extends StatefulWidget {
  const _TimerDigits({
    required this.label,
    required this.fontSize,
    required this.style,
    required this.color,
    required this.running,
    required this.reduceMotion,
  });

  final String label;
  final double fontSize;
  final TextStyle style;
  final Color color;
  final bool running;
  final bool reduceMotion;

  @override
  State<_TimerDigits> createState() => _TimerDigitsState();
}

class _TimerDigitsState extends State<_TimerDigits>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_TimerDigits oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.running != widget.running ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _sync();
    }
  }

  void _sync() {
    if (widget.running && !widget.reduceMotion) {
      if (!_blink.isAnimating) _blink.repeat();
    } else {
      _blink.stop();
      _blink.value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> parts = widget.label.split(':');
    final String minutes = parts.isNotEmpty ? parts.first : widget.label;
    final String seconds = parts.length > 1 ? parts[1] : '00';

    final TextStyle numeral = widget.style.copyWith(
      fontSize: widget.fontSize,
      color: widget.color,
      height: 1,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Text(minutes, style: numeral),
          AnimatedBuilder(
            animation: _blink,
            builder: (BuildContext context, Widget? child) {
              final bool blinking = widget.running && !widget.reduceMotion;
              final double wave =
                  blinking ? math.sin(_blink.value * math.pi).abs() : 0;
              return Opacity(
                opacity: 1 - 0.82 * wave,
                child: child,
              );
            },
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: widget.fontSize * 0.05,
                end: widget.fontSize * 0.05,
              ),
              child: Text(':', style: numeral),
            ),
          ),
          Text(seconds, style: numeral),
        ],
      ),
    );
  }
}

Future<void> _pickTask(
  BuildContext context,
  WidgetRef ref,
  List<TaskItem> tasks,
) async {
  final int? current = ref.read(timerProvider).taskId;

  final _TaskChoice? choice = await showModalBottomSheet<_TaskChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0x00000000),
    barrierColor: const Color(0xCC000000),
    elevation: 0,
    // Dragging would fight the task list's own scroll gesture.
    enableDrag: false,
    builder: (BuildContext context) =>
        _TaskPickerSheet(tasks: tasks, selectedId: current),
  );

  if (choice == null) return;
  ref.read(timerProvider.notifier).selectTask(choice.id);
}

class _TaskChoice {
  const _TaskChoice(this.id);

  final int? id;
}

class _TaskPickerSheet extends StatelessWidget {
  const _TaskPickerSheet({required this.tasks, required this.selectedId});

  final List<TaskItem> tasks;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return Padding(
      // `useSafeArea` covers the status bar only, so the gesture bar is added
      // here rather than by a nested SafeArea.
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s2,
        end: AppSpacing.s2,
        top: AppSpacing.s2,
        bottom: AppSpacing.s2 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s5,
          AppSpacing.s4,
          AppSpacing.s5,
          AppSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: t.ffShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.selectTask, style: type.overline),
            const SizedBox(height: AppSpacing.s3),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ChoiceRow(
                      label: l10n.noTask,
                      selected: selectedId == null,
                      onTap: () =>
                          Navigator.of(context).pop(const _TaskChoice(null)),
                    ),
                    for (final TaskItem task in tasks)
                      _ChoiceRow(
                        label: task.title,
                        selected: task.id == selectedId,
                        onTap: () =>
                            Navigator.of(context).pop(_TaskChoice(task.id)),
                      ),
                    if (tasks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s3,
                        ),
                        child: Text(l10n.noTasksPicker, style: type.caption),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.touch),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: t.hairline,
              width: t.borderWidth,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.body.copyWith(
                  color: selected ? t.ink : t.muted,
                ),
              ),
            ),
            if (selected)
              AppIcon(AppIconType.check, size: 16, color: t.accent),
          ],
        ),
      ),
    );
  }
}
