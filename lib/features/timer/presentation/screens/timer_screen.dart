import 'dart:async';
import 'dart:math' as math;

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/core/widgets/tick_dial.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/presentation/settings_screen.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The timer tab.
///
/// The dial is the only loud thing on screen: sixty hairlines, a needle and a
/// very thin numeral. Everything else is a hairline or a quiet label. All state
/// comes from [timerProvider]; this widget only draws it and forwards taps.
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

    return Padding(
      key: const ValueKey<String>('timer-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.s2,
        AppSpacing.screen,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(l10n.appName, style: type.overline),
              const Spacer(),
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
                        size: 18,
                        color: t.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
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
          const SizedBox(height: AppSpacing.s4),
          if (timer.isReview) ...<Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppIcon(AppIconType.review, size: 14, color: t.accent),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  '${l10n.reviewMode} · '
                  '${l10n.reviewStageOf(timer.reviewStage ?? 1)}',
                  style: type.caption.copyWith(color: t.accent),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
          ],
          _SessionLine(
            position: timer.cyclePosition,
            total: settings.longBreakEvery,
            label: l10n.sessionOf(
              math.min(timer.cyclePosition + 1, settings.longBreakEvery),
              settings.longBreakEvery,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double side = math
                    .min(constraints.maxWidth, constraints.maxHeight)
                    .clamp(120.0, 300.0)
                    .toDouble();
                return Center(
                  child: RepaintBoundary(
                    child: TickDial(
                      progress: timer.progress,
                      color: t.accent,
                      trackColor: t.tickOff,
                      size: side,
                      isRunning: timer.isRunning,
                      reduceMotion: settings.reduceMotion,
                      pulse: timer.completionPulse,
                      child: _DialFace(
                        timer: timer,
                        taskTitle: linked?.title,
                        reduceMotion: settings.reduceMotion,
                        side: side,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Center(
            child: _TaskChip(
              task: linked,
              hasSelection: timer.taskId != null,
              onTap: () => _pickTask(context, ref, tasks),
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          Row(
            children: <Widget>[
              GhostIconButton(
                icon: AppIconType.reset,
                onTap: () => ref.read(timerProvider.notifier).reset(),
                label: l10n.reset,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>('timer-toggle'),
                  label: _actionLabel(l10n, timer),
                  breathing: timer.isFresh && !timer.isRunning,
                  onTap: () => ref.read(timerProvider.notifier).toggle(),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              GhostIconButton(
                icon: AppIconType.skip,
                directional: true,
                onTap: () => unawaited(ref.read(timerProvider.notifier).skip()),
                label: l10n.skip,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
      ),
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

/// Four squares and a quiet "Session 2 of 4".
class _SessionLine extends StatelessWidget {
  const _SessionLine({
    required this.position,
    required this.total,
    required this.label,
  });

  final int position;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: 10,
            height: 10,
            margin: EdgeInsetsDirectional.only(
              end: i == total - 1 ? 0 : AppSpacing.s1,
            ),
            decoration: BoxDecoration(
              color: i < position ? t.accent : const Color(0x00000000),
              borderRadius: BorderRadius.circular(1),
              border: Border.all(
                color: i < position ? t.accent : t.tickOff,
                width: t.borderWidth,
              ),
            ),
          ),
        const SizedBox(width: AppSpacing.s3),
        Text(label, style: type.caption.copyWith(color: t.muted)),
      ],
    );
  }
}

/// Numerals, a blinking colon and the linked task, all inside the dial.
class _DialFace extends StatelessWidget {
  const _DialFace({
    required this.timer,
    required this.taskTitle,
    required this.reduceMotion,
    required this.side,
  });

  final TimerState timer;
  final String? taskTitle;
  final bool reduceMotion;
  final double side;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;
    final double fontSize = (side * 0.21).clamp(40.0, 66.0).toDouble();

    return Semantics(
      label: '${sessionLabel(l10n, timer.phase)} ${timer.timeLabel}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // The numerals are measured unconstrained and scaled down to the
          // dial, so a wide face or a large accessibility font can never
          // overflow the ticks.
          SizedBox(
            width: side * 0.8,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _TimerDigits(
                label: timer.timeLabel,
                fontSize: fontSize,
                style: type.display,
                color: t.ink,
                running: timer.isRunning,
                reduceMotion: reduceMotion,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            sessionLabel(l10n, timer.phase),
            style: type.label.copyWith(color: t.accent, letterSpacing: 1.2),
          ),
          if (taskTitle != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s2),
            SizedBox(
              width: side * 0.62,
              child: Text(
                taskTitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: type.caption.copyWith(color: t.muted),
              ),
            ),
          ],
        ],
      ),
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
              final double wave = blinking
                  ? math.sin(_blink.value * math.pi).abs()
                  : 0;
              return Opacity(
                opacity: 1 - 0.82 * wave,
                child: child,
              );
            },
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: widget.fontSize * 0.06,
                end: widget.fontSize * 0.06,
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

class _TaskChip extends StatelessWidget {
  const _TaskChip({
    required this.task,
    required this.hasSelection,
    required this.onTap,
  });

  final TaskItem? task;
  final bool hasSelection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    final bool active = task != null;
    final String label = task?.title ??
        (hasSelection ? l10n.taskMissing : l10n.noTaskSelected);

    return Semantics(
      button: true,
      label: active ? '${l10n.focusOn} $label' : label,
      child: Pressable(
        onTap: onTap,
        scale: 0.97,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280, minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(
              color: active ? t.accent : t.hairline,
              width: t.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppIcon(
                active ? AppIconType.tasks : AppIconType.plus,
                size: 14,
                color: active ? t.accent : t.muted,
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.caption.copyWith(
                    color: active ? t.ink : t.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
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
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.hairline, width: t.borderWidth),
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
