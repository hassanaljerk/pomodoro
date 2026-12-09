import 'package:pomodoro/features/review/domain/review_item.dart';

/// Storage for the review schedule.
abstract interface class ReviewRepository {
  /// Every review row, due first, mastered last.
  Future<List<ReviewItem>> all();

  Future<ReviewItem?> forTask(int taskId);

  /// Adds a task to the schedule. Idempotent: an existing row is returned
  /// unchanged, so completing a task twice cannot create a second review.
  Future<ReviewItem> enroll(int taskId, DateTime completedAt);

  /// Records a successful review and moves the task to the next stage.
  ///
  /// Returns the updated row, or null when the task is not enrolled or is
  /// already mastered. A cancelled or skipped review never calls this, which
  /// is what keeps the stage from advancing on an incomplete review.
  Future<ReviewItem?> complete(int taskId, DateTime reviewedAt);

  /// Removes every review row. Used by "reset all data".
  Future<void> deleteAll();
}
