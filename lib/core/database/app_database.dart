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

  /// Schema v2: tasks gained a schedule and an expected duration. The v1
  /// columns are untouched, so the upgrade is two additive ALTERs.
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
        task_id INTEGER REFERENCES tasks(id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_sessions_started_at ON sessions (started_at)',
    );
    await db.execute('CREATE INDEX idx_sessions_task ON sessions (task_id)');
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
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
