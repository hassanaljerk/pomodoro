import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_text_field.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The tasks tab: a hairline-separated list, no cards, and no swipe affordance —
/// deletion stays an explicit tap on the row's close glyph.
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
    final AppLocalizations l10n = context.l10n;

    return Padding(
      key: const ValueKey<String>('tasks-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(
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
              Text(l10n.tasks, style: AppTextStyles.overline),
              const Spacer(),
              if (open > 0)
                Text(
                  l10n.openTasks(open),
                  style: AppTextStyles.caption,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(l10n.whatFocusing, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.x3),
          GlassTextField(
            controller: _controller,
            hintText: l10n.addTask,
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
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => _RenameDialog(initial: task.title),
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
    return Container(height: AppSpacing.hairline, color: AppColors.border);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.l10n.loading,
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
            context.l10n.couldNotLoadTasks,
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.x1),
          Pressable(
            onTap: onRetry,
            child: Text(
              context.l10n.tryAgain,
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
            context.l10n.noTasksYet,
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.half),
          Text(
            context.l10n.addOneAbove,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

/// Material's [AlertDialog] — barrier, focus trap, escape handling and the
/// keyboard inset come from the framework — dressed in the app's surface, radius
/// and type.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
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
    return AlertDialog(
      backgroundColor: AppColors.surfaceRaised,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(
          color: AppColors.border,
          width: AppSpacing.hairline,
        ),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        0,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        AppSpacing.x2,
      ),
      title: Text(context.l10n.renameTask, style: AppTextStyles.overline),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        cursorColor: AppColors.accent,
        cursorWidth: 1.6,
        maxLines: 1,
        textInputAction: TextInputAction.done,
        onSubmitted: (String _) => _save(),
        decoration: glassInputDecoration(hintText: context.l10n.taskTitle),
      ),
      actions: <Widget>[
        _DialogAction(
          label: context.l10n.cancel,
          onTap: () => Navigator.of(context).pop(),
        ),
        _DialogAction(label: context.l10n.save, onTap: _save, emphasized: true),
      ],
    );
  }
}

/// A dialog action in the app's type, so the dialog does not end up with
/// Material's all-caps text buttons.
class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.94,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x1,
          vertical: AppSpacing.x1,
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: emphasized ? AppColors.accent : AppColors.textTertiary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
