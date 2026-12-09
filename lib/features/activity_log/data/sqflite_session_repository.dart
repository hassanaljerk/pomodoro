import 'package:pomodoro/core/database/app_database.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [SessionRepository].
class SqfliteSessionRepository implements SessionRepository {
  SqfliteSessionRepository(this._database);

  final AppDatabase _database;

  @override
  Future<PomodoroSession> add(PomodoroSession session) async {
    final Database db = await _database.database;
    final int id = await db.insert('sessions', session.toRow());
    return PomodoroSession(
      id: id,
      type: session.type,
      startedAt: session.startedAt,
      endedAt: session.endedAt,
      plannedSeconds: session.plannedSeconds,
      actualSeconds: session.actualSeconds,
      taskId: session.taskId,
    );
  }

  @override
  Future<List<PomodoroSession>> recent({int limit = 200}) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'sessions',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return rows.map(PomodoroSession.fromRow).toList(growable: false);
  }

  @override
  Future<List<PomodoroSession>> between(DateTime from, DateTime to) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'sessions',
      where: 'started_at >= ? AND started_at < ?',
      whereArgs: <Object?>[
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      ],
      orderBy: 'started_at DESC',
    );
    return rows.map(PomodoroSession.fromRow).toList(growable: false);
  }

  @override
  Future<Map<int, int>> focusSecondsByTask() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT task_id, SUM(actual_seconds) AS seconds
      FROM sessions
      WHERE task_id IS NOT NULL AND is_review = 0
      GROUP BY task_id
    ''');
    return <int, int>{
      for (final Map<String, Object?> row in rows)
        if (row['task_id'] is int)
          row['task_id'] as int: (row['seconds'] as int? ?? 0),
    };
  }

  @override
  Future<void> deleteAll() async {
    final Database db = await _database.database;
    await db.delete('sessions');
  }
}
