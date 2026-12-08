import 'package:pomodoro/core/database/app_database.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/tasks/domain/task_repository.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [TaskRepository].
class SqfliteTaskRepository implements TaskRepository {
  SqfliteTaskRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<TaskItem>> all() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'tasks',
      // Open work first, newest first inside each group.
      orderBy: 'completed ASC, created_at DESC',
    );
    return rows.map(TaskItem.fromRow).toList(growable: false);
  }

  @override
  Future<TaskItem> create(
    String title, {
    DateTime? createdAt,
    DateTime? scheduledAt,
    int durationMinutes = 25,
  }) async {
    final Database db = await _database.database;
    final TaskItem draft = TaskItem(
      title: title.trim(),
      createdAt: createdAt ?? DateTime.now(),
      scheduledAt: scheduledAt,
      durationMinutes: durationMinutes,
    );

    final int id = await db.insert('tasks', draft.toRow());
    return draft.copyWith(id: id);
  }

  @override
  Future<void> update(TaskItem task) async {
    final int? id = task.id;
    if (id == null) {
      throw ArgumentError('Cannot update a task that has not been saved');
    }

    final Database db = await _database.database;
    await db.update(
      'tasks',
      task.toRow(),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final Database db = await _database.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<void> incrementPomodoro(int id) async {
    final Database db = await _database.database;
    await db.rawUpdate(
      'UPDATE tasks SET pomodoro_count = pomodoro_count + 1 WHERE id = ?',
      <Object?>[id],
    );
  }

  @override
  Future<void> deleteAll() async {
    final Database db = await _database.database;
    await db.delete('tasks');
  }
}
