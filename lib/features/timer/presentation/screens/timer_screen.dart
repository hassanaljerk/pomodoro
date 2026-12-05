import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/core/widgets/ring_progress.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/presentation/settings_sheet.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

/// The timer tab.
///
/// All state comes from [timerProvider]; this widget only draws it and forwards
/// taps. The linked task is chosen from a sheet built on plain widgets, because
/// `showModalBottomSheet` is Material.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerState timer = ref.watch(timerProvider);
    final List<TaskItem> tasks =
        ref.watch(tasksProvider).value ?? const <TaskItem>[];
    final TaskItem? linked = _linkedTask(tasks, timer.taskId);

    return Padding(
      key: const ValueKey<String>('timer-screen'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Text('Pomodoro', style: AppTextStyles.overline),
              const Spacer(),
              _CycleTicks(
                completed: timer.cyclePosition,
                total: ref.watch(settingsProvider).longBreakEvery,
              ),
              const SizedBox(width: AppSpacing.x2),
              Pressable(
                onTap: () => unawaited(
                  showSettingsSheet(
                    context,
                    enabled: timer.status == TimerStatus.idle,
                  ),
                ),
                scale: 0.9,
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.half),
                  child: AppIcon(
                    AppIconType.sliders,
                    size: 18,
                    color: AppColors.textTertiary,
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(timer.timeLabel, style: AppTextStyles.display),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    timer.phaseLabel,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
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
                label: 'Reset session',
              ),
              const SizedBox(width: AppSpacing.x3),
              AppButton(
                label: timer.actionLabel,
                onTap: () => ref.read(timerProvider.notifier).toggle(),
              ),
              const SizedBox(width: AppSpacing.x3),
              GhostIconButton(
                icon: AppIconType.skip,
                onTap: () => unawaited(ref.read(timerProvider.notifier).skip()),
                label: 'Skip to next phase',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
      ),
    );
  }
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

  final _TaskChoice? choice = await showGeneralDialog<_TaskChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Choose a task',
    barrierColor: const Color(0xCC000000),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return _TaskPickerSheet(tasks: tasks, selectedId: current);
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
    final bool active = task != null;
    final String label = task?.title ??
        (hasSelection ? 'Task no longer exists' : 'No task selected');

    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x2,
          vertical: AppSpacing.x1 + AppSpacing.half,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: active ? AppColors.accentMuted : AppColors.border,
            width: AppSpacing.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(
              active ? AppIconType.tasks : AppIconType.plus,
              size: 14,
              color: active ? AppColors.accent : AppColors.textTertiary,
            ),
            const SizedBox(width: AppSpacing.x1),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color:
                      active ? AppColors.textSecondary : AppColors.textTertiary,
                ),
              ),
            ),
          ],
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
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x2),
          child: GestureDetector(
            // Swallows taps so only the barrier dismisses the sheet.
            onTap: () {},
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x3,
                AppSpacing.x2,
                AppSpacing.x3,
                AppSpacing.x2,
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
                  const Text('Focus on', style: AppTextStyles.overline),
                  const SizedBox(height: AppSpacing.x2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _ChoiceRow(
                            label: 'No task',
                            selected: selectedId == null,
                            onTap: () => Navigator.of(context)
                                .pop(const _TaskChoice(null)),
                          ),
                          for (final TaskItem task in tasks)
                            _ChoiceRow(
                              label: task.title,
                              selected: task.id == selectedId,
                              onTap: () => Navigator.of(context)
                                  .pop(_TaskChoice(task.id)),
                            ),
                          if (tasks.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.x2,
                              ),
                              child: Text(
                                'No tasks yet — add one on the Tasks tab.',
                                style: AppTextStyles.caption,
                              ),
                            ),
                        ],
                      ),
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
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.x1 + AppSpacing.half,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color:
                      selected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),
            if (selected)
              const AppIcon(
                AppIconType.check,
                size: 16,
                color: AppColors.accent,
              ),
          ],
        ),
      ),
    );
  }
}

/// Four dots: how far through the cycle you are. The content really is a
/// sequence, so the marker is information rather than decoration.
class _CycleTicks extends StatelessWidget {
  const _CycleTicks({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            width: 6,
            height: 6,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : AppSpacing.x1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < completed ? AppColors.accent : const Color(0x00000000),
              border: Border.all(
                color: i < completed ? AppColors.accent : AppColors.borderStrong,
                width: AppSpacing.hairline,
              ),
            ),
          ),
      ],
    );
  }
}
