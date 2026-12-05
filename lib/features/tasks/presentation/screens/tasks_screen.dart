import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_text_field.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// A task while it only lives in this session.
///
/// Persistence (sqflite) lands in Tasks 3–4; the shape here already matches the
/// model those tasks will use, so the swap is mechanical.
class _Task {
  _Task(this.title);

  final String title;
  bool done = false;
}

/// The tasks tab: a hairline-separated list, no cards, no swipe affordances
/// that would need a Material widget.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_Task> _tasks = <_Task>[];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final String title = raw.trim();
    if (title.isEmpty) return;

    setState(() => _tasks.insert(0, _Task(title)));
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggle(int index) {
    setState(() => _tasks[index].done = !_tasks[index].done);
  }

  void _remove(int index) {
    setState(() => _tasks.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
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
          const Text('Tasks', style: AppTextStyles.overline),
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
            child: _tasks.isEmpty
                ? const _EmptyTasks()
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                    itemCount: _tasks.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const _Hairline(),
                    itemBuilder: (BuildContext context, int index) =>
                        _TaskRow(
                      task: _tasks[index],
                      onToggle: () => _toggle(index),
                      onRemove: () => _remove(index),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.onToggle,
    required this.onRemove,
  });

  final _Task task;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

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
                color: task.done ? AppColors.accent : const Color(0x00000000),
                border: Border.all(
                  color: task.done ? AppColors.accent : AppColors.borderStrong,
                  width: AppSpacing.hairline,
                ),
              ),
              child: task.done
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
            child: Text(
              task.title,
              style: AppTextStyles.body.copyWith(
                color: task.done ? AppColors.textTertiary : AppColors.textPrimary,
                decoration: task.done ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.textTertiary,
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

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return Container(height: AppSpacing.hairline, color: AppColors.border);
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
