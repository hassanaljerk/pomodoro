import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/core/widgets/ring_progress.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/presentation/settings_screen.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The timer tab.
///
/// All state comes from [timerProvider]; this widget only draws it and forwards
/// taps. The linked task is chosen from a `showModalBottomSheet` with the app's
/// own surface inside it.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerState timer = ref.watch(timerProvider);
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
              _CycleTicks(
                completed: timer.cyclePosition,
                total: ref.watch(settingsProvider).longBreakEvery,
              ),
              const SizedBox(width: AppSpacing.s3),
              Semantics(
                button: true,
                label: l10n.settings,
                child: Pressable(
                  key: const ValueKey<String>('open-settings'),
                  onTap: () => unawaited(openSettings(context)),
                  scale: 0.9,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s1),
                    child: AppIcon(
                      AppIconType.sliders,
                      size: 18,
                      color: t.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(flex: 2),
          Center(
            child: RingProgress(
              progress: timer.progress,
              size: 252,
              color: t.accent,
              trackColor: t.tickOff,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    timer.timeLabel,
                    textDirection: TextDirection.ltr,
                    style: type.display.copyWith(
                      fontSize: 68,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    sessionLabel(l10n, timer.phase),
                    style: type.label.copyWith(color: t.accent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          Center(
            child: _TaskChip(
              task: linked,
              hasSelection: timer.taskId != null,
              onTap: () => _pickTask(context, ref, tasks),
            ),
          ),
          const Spacer(flex: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              GhostIconButton(
                icon: AppIconType.reset,
                onTap: () => ref.read(timerProvider.notifier).reset(),
                label: l10n.reset,
              ),
              const SizedBox(width: AppSpacing.s3),
              AppButton(
                label: _actionLabel(l10n, timer),
                onTap: () => ref.read(timerProvider.notifier).toggle(),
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
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.97,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: t.surface,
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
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

/// Four dots: how far through the cycle you are.
class _CycleTicks extends StatelessWidget {
  const _CycleTicks({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            width: 6,
            height: 6,
            margin: EdgeInsetsDirectional.only(
              end: i == total - 1 ? 0 : AppSpacing.s1,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < completed ? t.accent : const Color(0x00000000),
              border: Border.all(
                color: i < completed ? t.accent : t.tickOff,
                width: AppSpacing.hairline,
              ),
            ),
          ),
      ],
    );
  }
}
