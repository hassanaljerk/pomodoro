import 'package:pomodoro/features/timer/domain/session_type.dart';

/// One finished timer phase, as written to the activity log.
///
/// [plannedSeconds] is what the phase was supposed to last, [actualSeconds] is
/// what it really lasted — they differ when the user skips or resets.
class PomodoroSession {
  const PomodoroSession({
    this.id,
    required this.type,
    required this.startedAt,
    required this.endedAt,
    required this.plannedSeconds,
    required this.actualSeconds,
    this.taskId,
    this.isReview = false,
    this.reviewStage,
  });

  final int? id;
  final SessionType type;
  final DateTime startedAt;
  final DateTime endedAt;
  final int plannedSeconds;
  final int actualSeconds;

  /// Null when the session was not linked to a task, or the task was deleted.
  final int? taskId;

  /// True when this focus phase was a spaced-repetition review. Review time is
  /// kept out of the focus statistics and shown separately in History.
  final bool isReview;

  /// The review stage (1–5) this session completed, when [isReview].
  final int? reviewStage;

  Duration get actual => Duration(seconds: actualSeconds);

  Duration get planned => Duration(seconds: plannedSeconds);

  Map<String, Object?> toRow() => <String, Object?>{
        'type': type.name,
        'started_at': startedAt.millisecondsSinceEpoch,
        'ended_at': endedAt.millisecondsSinceEpoch,
        'planned_seconds': plannedSeconds,
        'actual_seconds': actualSeconds,
        'task_id': taskId,
        'is_review': isReview ? 1 : 0,
        'review_stage': reviewStage,
      };

  factory PomodoroSession.fromRow(Map<String, Object?> row) {
    return PomodoroSession(
      id: row['id'] as int?,
      type: SessionType.fromStorage(row['type'] as String? ?? ''),
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        row['started_at'] as int? ?? 0,
      ),
      endedAt: DateTime.fromMillisecondsSinceEpoch(
        row['ended_at'] as int? ?? 0,
      ),
      plannedSeconds: row['planned_seconds'] as int? ?? 0,
      actualSeconds: row['actual_seconds'] as int? ?? 0,
      taskId: row['task_id'] as int?,
      isReview: (row['is_review'] as int? ?? 0) != 0,
      reviewStage: row['review_stage'] as int?,
    );
  }

  @override
  String toString() =>
      'PomodoroSession(${type.name}, ${actual.inMinutes}m, task: $taskId)';
}
