import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pomodoro/core/database/app_database.dart';
import 'package:pomodoro/features/activity_log/data/sqflite_session_repository.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/tasks/data/sqflite_task_repository.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory tempDir;
  late String dbPath;
  late AppDatabase database;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pomodoro_db_test');
    dbPath = p.join(tempDir.path, 'test.db');
    database = AppDatabase(path: dbPath, factory: databaseFactoryFfi);
  });

  tearDown(() async {
    await database.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('the schema creates both tables and their indexes', () async {
    final Database db = await database.database;

    final List<Map<String, Object?>> tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final Set<Object?> names = tables.map((Map<String, Object?> r) => r['name']).toSet();

    expect(names, containsAll(<String>['tasks', 'sessions']));

    final List<Map<String, Object?>> indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
    );
    expect(
      indexes.map((Map<String, Object?> r) => r['name']),
      containsAll(<String>['idx_sessions_started_at', 'idx_sessions_task']),
    );
  });

  test('a v1 database upgrades in place and keeps its rows', () async {
    // The shape shipped in v0.2.0, before tasks had a schedule.
    final Database v1 = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE tasks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              completed INTEGER NOT NULL DEFAULT 0,
              pomodoro_count INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE sessions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              type TEXT NOT NULL,
              started_at INTEGER NOT NULL,
              ended_at INTEGER NOT NULL,
              planned_seconds INTEGER NOT NULL,
              actual_seconds INTEGER NOT NULL,
              task_id INTEGER REFERENCES tasks(id) ON DELETE SET NULL
            )
          ''');
        },
      ),
    );
    await v1.insert('tasks', <String, Object?>{
      'title': 'Old task',
      'created_at': DateTime(2026, 1, 1).millisecondsSinceEpoch,
    });
    await v1.close();

    final AppDatabase upgraded =
        AppDatabase(path: dbPath, factory: databaseFactoryFfi);
    addTearDown(upgraded.close);

    final List<TaskItem> rows = await SqfliteTaskRepository(upgraded).all();

    expect(rows, hasLength(1));
    expect(rows.single.title, 'Old task');
    expect(rows.single.scheduledAt, isNull);
    expect(rows.single.durationMinutes, 25);
  });

  test('foreign keys are enforced', () async {
    final Database db = await database.database;
    final List<Map<String, Object?>> rows =
        await db.rawQuery('PRAGMA foreign_keys');

    expect(rows.single.values.first, 1);
  });

  test('closing and reopening the same file keeps the data', () async {
    final SqfliteTaskRepository tasks = SqfliteTaskRepository(database);
    final TaskItem created = await tasks.create('Write the report');

    expect(created.id, isNotNull);

    await database.close();

    final AppDatabase reopened =
        AppDatabase(path: dbPath, factory: databaseFactoryFfi);
    addTearDown(reopened.close);

    final List<TaskItem> rows = await SqfliteTaskRepository(reopened).all();

    expect(rows, hasLength(1));
    expect(rows.single.title, 'Write the report');
  });

  group('SqfliteTaskRepository', () {
    late SqfliteTaskRepository repository;

    setUp(() {
      repository = SqfliteTaskRepository(database);
    });

    test('create assigns an id and stores the defaults', () async {
      final TaskItem task = await repository.create('  Draft the spec  ');

      expect(task.id, isNotNull);
      expect(task.title, 'Draft the spec');
      expect(task.completed, isFalse);
      expect(task.pomodoroCount, 0);
    });

    test('all() puts open tasks before completed ones', () async {
      final TaskItem first = await repository.create('First');
      final TaskItem second = await repository.create('Second');

      await repository.update(second.copyWith(completed: true));

      final List<TaskItem> rows = await repository.all();

      expect(rows.map((TaskItem t) => t.title), <String>['First', 'Second']);
      expect(rows.last.completed, isTrue);
      expect(first.completed, isFalse);
    });

    test('incrementPomodoro bumps only the target row', () async {
      final TaskItem first = await repository.create('First');
      final TaskItem second = await repository.create('Second');

      await repository.incrementPomodoro(first.id!);
      await repository.incrementPomodoro(first.id!);

      final List<TaskItem> rows = await repository.all();
      final TaskItem updatedFirst =
          rows.firstWhere((TaskItem t) => t.id == first.id);
      final TaskItem untouchedSecond =
          rows.firstWhere((TaskItem t) => t.id == second.id);

      expect(updatedFirst.pomodoroCount, 2);
      expect(untouchedSecond.pomodoroCount, 0);
    });

    test('delete removes the row', () async {
      final TaskItem task = await repository.create('Disposable');

      await repository.delete(task.id!);

      expect(await repository.all(), isEmpty);
    });

    test('deleteAll removes every row', () async {
      await repository.create('One');
      await repository.create('Two');

      await repository.deleteAll();

      expect(await repository.all(), isEmpty);
    });

    test('updating an unsaved task is a programming error', () async {
      final TaskItem draft =
          TaskItem(title: 'Draft', createdAt: DateTime.now());

      await expectLater(repository.update(draft), throwsArgumentError);
    });
  });

  group('SqfliteSessionRepository', () {
    late SqfliteSessionRepository sessions;
    late SqfliteTaskRepository tasks;

    setUp(() {
      sessions = SqfliteSessionRepository(database);
      tasks = SqfliteTaskRepository(database);
    });

    PomodoroSession build({
      required DateTime startedAt,
      SessionType type = SessionType.focus,
      int seconds = 1500,
      int? taskId,
    }) {
      return PomodoroSession(
        type: type,
        startedAt: startedAt,
        endedAt: startedAt.add(Duration(seconds: seconds)),
        plannedSeconds: seconds,
        actualSeconds: seconds,
        taskId: taskId,
      );
    }

    test('recent() returns newest first', () async {
      final DateTime base = DateTime(2026, 12, 1, 9);
      await sessions.add(build(startedAt: base));
      await sessions.add(build(startedAt: base.add(const Duration(hours: 1))));
      await sessions.add(build(startedAt: base.add(const Duration(hours: 2))));

      final List<PomodoroSession> rows = await sessions.recent();

      expect(rows, hasLength(3));
      expect(rows.first.startedAt, base.add(const Duration(hours: 2)));
      expect(rows.last.startedAt, base);
    });

    test('recent() honours the limit', () async {
      final DateTime base = DateTime(2026, 12, 1, 9);
      for (int i = 0; i < 5; i++) {
        await sessions.add(
          build(startedAt: base.add(Duration(minutes: i))),
        );
      }

      expect(await sessions.recent(limit: 2), hasLength(2));
    });

    test('between() is inclusive of from and exclusive of to', () async {
      final DateTime day = DateTime(2026, 12, 1);
      await sessions.add(build(startedAt: day));
      await sessions.add(build(startedAt: day.add(const Duration(hours: 12))));
      await sessions.add(build(startedAt: day.add(const Duration(days: 1))));

      final List<PomodoroSession> rows = await sessions.between(
        day,
        day.add(const Duration(days: 1)),
      );

      expect(rows, hasLength(2));
    });

    test('deleting a task keeps the session but clears its task id', () async {
      final TaskItem task = await tasks.create('Linked');
      final PomodoroSession saved = await sessions.add(
        build(startedAt: DateTime(2026, 12, 1, 9), taskId: task.id),
      );

      expect(saved.taskId, task.id);

      await tasks.delete(task.id!);

      final List<PomodoroSession> rows = await sessions.recent();
      expect(rows, hasLength(1));
      expect(rows.single.taskId, isNull);
    });

    test('deleteAll removes every session', () async {
      final DateTime base = DateTime(2026, 12, 1, 9);
      await sessions.add(build(startedAt: base));
      await sessions.add(build(startedAt: base.add(const Duration(hours: 1))));

      await sessions.deleteAll();

      expect(await sessions.recent(), isEmpty);
    });

    test('session type survives the round trip', () async {
      final DateTime base = DateTime(2026, 12, 1, 9);
      await sessions.add(build(startedAt: base, type: SessionType.longBreak));

      final List<PomodoroSession> rows = await sessions.recent();

      expect(rows.single.type, SessionType.longBreak);
    });
  });
}
