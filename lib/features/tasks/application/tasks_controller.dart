import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';

final AsyncNotifierProvider<TasksController, List<TaskItem>> tasksProvider =
    AsyncNotifierProvider<TasksController, List<TaskItem>>(
  TasksController.new,
);

/// Owns the task list. Every mutation writes to the database first and then
/// updates the in-memory list from the write, so the UI never shows a row that
/// was not persisted.
class TasksController extends AsyncNotifier<List<TaskItem>> {
  @override
  Future<List<TaskItem>> build() => ref.watch(taskRepositoryProvider).all();

  List<TaskItem> get _current => state.value ?? const <TaskItem>[];

  Future<void> add(
    String rawTitle, {
    DateTime? scheduledAt,
    int durationMinutes = 25,
  }) async {
    final String title = rawTitle.trim();
    if (title.isEmpty) return;

    final TaskItem created = await ref.read(taskRepositoryProvider).create(
          title,
          scheduledAt: scheduledAt,
          durationMinutes: durationMinutes,
        );

    state = AsyncData(<TaskItem>[created, ..._current]);
  }

  Future<void> rename(TaskItem task, String rawTitle) async {
    final String title = rawTitle.trim();
    if (title.isEmpty || title == task.title) return;

    final TaskItem next = task.copyWith(title: title);
    await ref.read(taskRepositoryProvider).update(next);

    state = AsyncData(<TaskItem>[
      for (final TaskItem item in _current)
        if (item.id == task.id) next else item,
    ]);
    ref.invalidate(reviewsProvider);
  }

  Future<void> toggle(TaskItem task) async {
    final TaskItem next = task.copyWith(completed: !task.completed);
    await ref.read(taskRepositoryProvider).update(next);

    state = AsyncData(<TaskItem>[
      for (final TaskItem item in _current)
        if (item.id == task.id) next else item,
    ]);

    // The first completion enrolls the task in spaced repetition. Enrollment is
    // idempotent, so un-completing and completing again does not reset it.
    final int? id = task.id;
    if (id != null && !task.completed && next.completed) {
      await ref
          .read(reviewRepositoryProvider)
          .enroll(id, ref.read(clockProvider)());
      ref.invalidate(reviewsProvider);
    }
  }

  Future<void> remove(TaskItem task) async {
    final int? id = task.id;
    if (id == null) return;

    await ref.read(taskRepositoryProvider).delete(id);

    state = AsyncData(<TaskItem>[
      for (final TaskItem item in _current)
        if (item.id != id) item,
    ]);
    // The review row cascades with the task; refresh the joined list.
    ref.invalidate(reviewsProvider);
  }

  /// Moves an overdue task to [day] (local midnight is enough).
  Future<void> moveToDay(TaskItem task, DateTime day) async {
    final TaskItem next = task.copyWith(scheduledAt: day);
    await ref.read(taskRepositoryProvider).update(next);

    state = AsyncData(<TaskItem>[
      for (final TaskItem item in _current)
        if (item.id == task.id) next else item,
    ]);
  }

  /// Re-reads the list, e.g. after a focus session bumped a counter.
  void refresh() => ref.invalidateSelf();
}
