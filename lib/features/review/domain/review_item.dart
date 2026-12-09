/// One task's place in the spaced-repetition schedule.
///
/// There is exactly one row per task (`task_id` is unique), so a task can never
/// be enrolled twice or have two due occurrences for the same stage.
class ReviewItem {
  const ReviewItem({
    this.id,
    required this.taskId,
    required this.completedCount,
    this.nextDueAt,
    this.lastReviewedAt,
    this.mastered = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int taskId;

  /// Successful reviews so far, 0–5.
  final int completedCount;

  /// When the next review is due, or null once mastered.
  final DateTime? nextDueAt;

  final DateTime? lastReviewedAt;
  final bool mastered;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The review the user is about to do (1–5). After mastery this stays at 5.
  int get stage => completedCount >= 5 ? 5 : completedCount + 1;

  bool get isMastered => mastered;

  /// True when the review is due at or before the end of [day].
  bool isDueBy(DateTime day) {
    final DateTime? due = nextDueAt;
    if (mastered || due == null) return false;
    return !due.isAfter(day);
  }

  bool isOverdueAt(DateTime now) {
    final DateTime? due = nextDueAt;
    if (mastered || due == null) return false;
    return due.isBefore(DateTime(now.year, now.month, now.day));
  }

  Map<String, Object?> toRow() => <String, Object?>{
        'task_id': taskId,
        'completed_count': completedCount,
        'next_due_at': nextDueAt?.millisecondsSinceEpoch,
        'last_reviewed_at': lastReviewedAt?.millisecondsSinceEpoch,
        'mastered': mastered ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory ReviewItem.fromRow(Map<String, Object?> row) {
    final int? due = row['next_due_at'] as int?;
    final int? reviewed = row['last_reviewed_at'] as int?;
    return ReviewItem(
      id: row['id'] as int?,
      taskId: row['task_id'] as int? ?? 0,
      completedCount: row['completed_count'] as int? ?? 0,
      nextDueAt:
          due == null ? null : DateTime.fromMillisecondsSinceEpoch(due),
      lastReviewedAt:
          reviewed == null ? null : DateTime.fromMillisecondsSinceEpoch(reviewed),
      mastered: (row['mastered'] as int? ?? 0) != 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['created_at'] as int? ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row['updated_at'] as int? ?? 0,
      ),
    );
  }

  @override
  String toString() =>
      'ReviewItem(task: $taskId, done: $completedCount, mastered: $mastered)';
}
