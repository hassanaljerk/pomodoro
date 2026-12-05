import 'package:pomodoro/features/tasks/domain/task_item.dart';

/// Storage for tasks.
///
/// Reads return plain futures rather than streams so the controller owns
/// refresh policy; the database is small enough that re-querying is cheap.
abstract interface class TaskRepository {
  Future<List<TaskItem>> all();

  /// Inserts a new task and returns it with the assigned id.
  Future<TaskItem> create(String title, {DateTime? createdAt});

  Future<void> update(TaskItem task);

  Future<void> delete(int id);

  /// Adds one to the task's finished-session counter.
  Future<void> incrementPomodoro(int id);
}
