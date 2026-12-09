import 'package:pomodoro/core/database/app_database.dart';
import 'package:pomodoro/features/review/domain/review_item.dart';
import 'package:pomodoro/features/review/domain/review_repository.dart';
import 'package:pomodoro/features/review/domain/review_schedule.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite-backed [ReviewRepository].
class SqfliteReviewRepository implements ReviewRepository {
  SqfliteReviewRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<ReviewItem>> all() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'reviews',
      orderBy: 'mastered ASC, next_due_at ASC, created_at ASC',
    );
    return rows.map(ReviewItem.fromRow).toList(growable: false);
  }

  @override
  Future<ReviewItem?> forTask(int taskId) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'reviews',
      where: 'task_id = ?',
      whereArgs: <Object?>[taskId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ReviewItem.fromRow(rows.first);
  }

  @override
  Future<ReviewItem> enroll(int taskId, DateTime completedAt) async {
    final Database db = await _database.database;
    final ReviewItem draft = ReviewItem(
      taskId: taskId,
      completedCount: 0,
      nextDueAt: ReviewSchedule.nextDue(completedAt, 0),
      createdAt: completedAt,
      updatedAt: completedAt,
    );

    // UNIQUE(task_id) plus IGNORE makes enrollment idempotent even if two
    // completions race.
    await db.insert(
      'reviews',
      draft.toRow(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final ReviewItem? stored = await forTask(taskId);
    if (stored == null) {
      throw StateError('review row for task $taskId vanished after insert');
    }
    return stored;
  }

  @override
  Future<ReviewItem?> complete(int taskId, DateTime reviewedAt) async {
    final Database db = await _database.database;

    return db.transaction<ReviewItem?>((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.query(
        'reviews',
        where: 'task_id = ?',
        whereArgs: <Object?>[taskId],
        limit: 1,
      );
      if (rows.isEmpty) return null;

      final ReviewItem current = ReviewItem.fromRow(rows.first);
      if (current.mastered) return current;

      final int completedCount = current.completedCount + 1;
      final bool mastered = completedCount >= ReviewSchedule.stageCount;
      final ReviewItem updated = ReviewItem(
        id: current.id,
        taskId: taskId,
        completedCount: completedCount,
        nextDueAt: mastered
            ? null
            : ReviewSchedule.nextDue(reviewedAt, completedCount),
        lastReviewedAt: reviewedAt,
        mastered: mastered,
        createdAt: current.createdAt,
        updatedAt: reviewedAt,
      );

      await txn.update(
        'reviews',
        updated.toRow(),
        where: 'task_id = ?',
        whereArgs: <Object?>[taskId],
      );
      return updated;
    });
  }

  @override
  Future<void> deleteAll() async {
    final Database db = await _database.database;
    await db.delete('reviews');
  }
}
