import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_text_field.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';

/// The tasks tab: a hairline-separated list, no cards, no swipe affordances
/// that would need a Material widget.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final String title = raw.trim();
    if (title.isEmpty) return;

    _controller.clear();
    FocusScope.of(context).unfocus();
    unawaited(ref.read(tasksProvider.notifier).add(title));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TaskItem>> async = ref.watch(tasksProvider);
    final List<TaskItem> tasks = async.value ?? const <TaskItem>[];
    final int open = tasks.where((TaskItem t) => !t.completed).length;

    return Padding(
      key: const ValueKey<String>('tasks-screen'),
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
              const Text('Tasks', style: AppTextStyles.overline),
              const Spacer(),
              if (open > 0)
                Text(
                  '$open open',
                  style: AppTextStyles.caption,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          const Text('What are you focusing on?', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.x3),
          GlassTextField(
            controller: _controller,
            hintText: 'Add a task',
            onSubmitted: _add,
          ),
          const SizedBox(height: AppSpacing.x2),
          Expanded(
            child: async.when(
              data: (List<TaskItem> rows) => rows.isEmpty
                  ? const _EmptyTasks()
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                      itemCount: rows.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const _Hairline(),
                      itemBuilder: (BuildContext context, int index) =>
                          _TaskRow(
                        task: rows[index],
                        onToggle: () => unawaited(
                          ref.read(tasksProvider.notifier).toggle(rows[index]),
                        ),
                        onRemove: () => unawaited(
                          ref.read(tasksProvider.notifier).remove(rows[index]),
                        ),
                        onRename: () => _rename(context, rows[index]),
                      ),
                    ),
              loading: () => const _Loading(),
              error: (Object error, StackTrace stack) => _LoadError(
                onRetry: () => ref.invalidate(tasksProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rename(BuildContext context, TaskItem task) async {
    final String? title = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Rename task',
      barrierColor: const Color(0xCC000000),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        return _RenameSheet(initial: task.title);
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

    if (title == null) return;
    unawaited(ref.read(tasksProvider.notifier).rename(task, title));
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.onToggle,
    required this.onRemove,
    required this.onRename,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
      child: Row(
        children: <Widget>[
          Pressable(
            onTap: onToggle,
            scale: 0.9,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.completed
                    ? AppColors.accent
                    : const Color(0x00000000),
                border: Border.all(
                  color: task.completed
                      ? AppColors.accent
                      : AppColors.borderStrong,
                  width: AppSpacing.hairline,
                ),
              ),
              child: task.completed
                  ? const Center(
                      child: AppIcon(
                        AppIconType.check,
                        size: 12,
                        color: Color(0xFFFFFFFF),
                        strokeWidth: 2.4,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Pressable(
              onTap: onRename,
              scale: 0.99,
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: task.completed
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                        decoration:
                            task.completed ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  if (task.pomodoroCount > 0) ...<Widget>[
                    const SizedBox(width: AppSpacing.x1),
                    _PomodoroBadge(count: task.pomodoroCount),
                  ],
                ],
              ),
            ),
          ),
          Pressable(
            onTap: onRemove,
            scale: 0.85,
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.half),
              child: AppIcon(
                AppIconType.close,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PomodoroBadge extends StatelessWidget {
  const _PomodoroBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x1,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        '$count',
        style: AppTextStyles.caption.copyWith(color: AppColors.accent),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return const Container(height: AppSpacing.hairline, color: AppColors.border);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Loading…',
        style: AppTextStyles.caption,
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Could not load tasks',
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.x1),
          Pressable(
            onTap: onRetry,
            child: Text(
              'Try again',
              style: AppTextStyles.label.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AppIcon(
            AppIconType.tasks,
            size: 26,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'No tasks yet',
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.half),
          const Text(
            'Add one above, then start a focus session.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.initial});

  final String initial;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text('Rename task', style: AppTextStyles.overline),
                  const SizedBox(height: AppSpacing.x2),
                  GlassTextField(
                    controller: _controller,
                    hintText: 'Task title',
                    leadingIcon: AppIconType.check,
                    onSubmitted: (String _) => _save(),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  AppButton(label: 'Save', onTap: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
