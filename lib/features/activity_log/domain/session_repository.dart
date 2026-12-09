import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';

/// Storage for the activity log.
abstract interface class SessionRepository {
  Future<PomodoroSession> add(PomodoroSession session);

  /// Newest first, capped at [limit].
  Future<List<PomodoroSession>> recent({int limit = 200});

  /// Newest first, inclusive of [from] and exclusive of [to].
  Future<List<PomodoroSession>> between(DateTime from, DateTime to);

  /// Total non-review focus seconds per task, for the smart review timer.
  ///
  /// Tasks with no logged focus are absent from the map, which is how the
  /// caller knows the duration has to be estimated.
  Future<Map<int, int>> focusSecondsByTask();

  /// Removes every logged session. Used by "reset all data".
  Future<void> deleteAll();
}
