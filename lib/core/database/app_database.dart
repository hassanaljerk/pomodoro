import 'package:path/path.dart' as p;
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite connection and the schema.
///
/// The [factory] and [path] are injectable so tests can run the real schema
/// against a temporary file using `sqflite_common_ffi`.
class AppDatabase {
  AppDatabase({String? path, DatabaseFactory? factory})
      : _path = path,
        _factory = factory ?? databaseFactory;

  final String? _path;
  final DatabaseFactory _factory;

  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final String path = _path ??
        p.join(await _factory.getDatabasesPath(), AppConstants.databaseName);

    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
        onUpgrade: _upgrade,
      ),
    );
  }

  /// Schema v3: sessions can be review sessions, and the review schedule lives
  /// in its own table. Everything is additive, so v1 and v2 data survives.
  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        pomodoro_count INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        scheduled_at INTEGER,
        duration_minutes INTEGER NOT NULL DEFAULT 25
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
        task_id INTEGER REFERENCES tasks(id) ON DELETE SET NULL,
        is_review INTEGER NOT NULL DEFAULT 0,
        review_stage INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL UNIQUE REFERENCES tasks(id) ON DELETE CASCADE,
        completed_count INTEGER NOT NULL DEFAULT 0,
        next_due_at INTEGER,
        last_reviewed_at INTEGER,
        mastered INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_sessions_started_at ON sessions (started_at)',
    );
    await db.execute('CREATE INDEX idx_sessions_task ON sessions (task_id)');
    await db.execute('CREATE INDEX idx_reviews_due ON reviews (next_due_at)');
  }

  static Future<void> _upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE tasks ADD COLUMN scheduled_at INTEGER');
      await db.execute(
        'ALTER TABLE tasks ADD COLUMN duration_minutes INTEGER NOT NULL DEFAULT 25',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE sessions ADD COLUMN is_review INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('ALTER TABLE sessions ADD COLUMN review_stage INTEGER');
      await db.execute('''
        CREATE TABLE reviews (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          task_id INTEGER NOT NULL UNIQUE REFERENCES tasks(id) ON DELETE CASCADE,
          completed_count INTEGER NOT NULL DEFAULT 0,
          next_due_at INTEGER,
          last_reviewed_at INTEGER,
          mastered INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''');
      await db.execute('CREATE INDEX idx_reviews_due ON reviews (next_due_at)');
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
