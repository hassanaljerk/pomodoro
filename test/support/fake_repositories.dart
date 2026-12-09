import 'package:pomodoro/core/notifications/notification_service.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
import 'package:pomodoro/features/review/domain/review_item.dart';
import 'package:pomodoro/features/review/domain/review_repository.dart';
import 'package:pomodoro/features/review/domain/review_schedule.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/tasks/domain/task_repository.dart';

/// In-memory doubles so widget tests never touch a platform channel.
class FakeTaskRepository implements TaskRepository {
  final List<TaskItem> rows = <TaskItem>[];
  int _nextId = 1;

  @override
  Future<List<TaskItem>> all() async {
    final List<TaskItem> copy = List<TaskItem>.of(rows)
      ..sort((TaskItem a, TaskItem b) {
        if (a.completed != b.completed) return a.completed ? 1 : -1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return copy;
  }

  @override
  Future<TaskItem> create(
    String title, {
    DateTime? createdAt,
    DateTime? scheduledAt,
    int durationMinutes = 25,
  }) async {
    final TaskItem task = TaskItem(
      id: _nextId++,
      title: title.trim(),
      createdAt: createdAt ?? DateTime.now(),
      scheduledAt: scheduledAt,
      durationMinutes: durationMinutes,
    );
    rows.add(task);
    return task;
  }

  @override
  Future<void> update(TaskItem task) async {
    final int index = rows.indexWhere((TaskItem t) => t.id == task.id);
    if (index == -1) return;
    rows[index] = task;
  }

  @override
  Future<void> delete(int id) async {
    rows.removeWhere((TaskItem t) => t.id == id);
  }

  @override
  Future<void> incrementPomodoro(int id) async {
    final int index = rows.indexWhere((TaskItem t) => t.id == id);
    if (index == -1) return;
    final TaskItem task = rows[index];
    rows[index] = task.copyWith(pomodoroCount: task.pomodoroCount + 1);
  }

  @override
  Future<void> deleteAll() async => rows.clear();
}

class FakeSessionRepository implements SessionRepository {
  final List<PomodoroSession> rows = <PomodoroSession>[];
  int _nextId = 1;

  @override
  Future<PomodoroSession> add(PomodoroSession session) async {
    final PomodoroSession saved = PomodoroSession(
      id: _nextId++,
      type: session.type,
      startedAt: session.startedAt,
      endedAt: session.endedAt,
      plannedSeconds: session.plannedSeconds,
      actualSeconds: session.actualSeconds,
      taskId: session.taskId,
      isReview: session.isReview,
      reviewStage: session.reviewStage,
    );
    rows.add(saved);
    return saved;
  }

  @override
  Future<List<PomodoroSession>> recent({int limit = 200}) async {
    final List<PomodoroSession> copy = List<PomodoroSession>.of(rows)
      ..sort((PomodoroSession a, PomodoroSession b) =>
          b.startedAt.compareTo(a.startedAt));
    return copy.take(limit).toList(growable: false);
  }

  @override
  Future<List<PomodoroSession>> between(DateTime from, DateTime to) async {
    return rows
        .where((PomodoroSession s) =>
            !s.startedAt.isBefore(from) && s.startedAt.isBefore(to))
        .toList(growable: false);
  }

  @override
  Future<Map<int, int>> focusSecondsByTask() async {
    final Map<int, int> totals = <int, int>{};
    for (final PomodoroSession session in rows) {
      final int? taskId = session.taskId;
      if (taskId == null || session.isReview) continue;
      totals.update(
        taskId,
        (int value) => value + session.actualSeconds,
        ifAbsent: () => session.actualSeconds,
      );
    }
    return totals;
  }

  @override
  Future<void> deleteAll() async => rows.clear();
}

/// In-memory review schedule with the same rules as the SQLite repository.
class FakeReviewRepository implements ReviewRepository {
  final Map<int, ReviewItem> rows = <int, ReviewItem>{};
  int _nextId = 1;

  @override
  Future<List<ReviewItem>> all() async {
    final List<ReviewItem> copy = rows.values.toList()
      ..sort((ReviewItem a, ReviewItem b) {
        if (a.mastered != b.mastered) return a.mastered ? 1 : -1;
        final DateTime? da = a.nextDueAt;
        final DateTime? db = b.nextDueAt;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    return copy;
  }

  @override
  Future<ReviewItem?> forTask(int taskId) async => rows[taskId];

  @override
  Future<ReviewItem> enroll(int taskId, DateTime completedAt) async {
    final ReviewItem? existing = rows[taskId];
    if (existing != null) return existing;

    final ReviewItem item = ReviewItem(
      id: _nextId++,
      taskId: taskId,
      completedCount: 0,
      nextDueAt: ReviewSchedule.nextDue(completedAt, 0),
      createdAt: completedAt,
      updatedAt: completedAt,
    );
    rows[taskId] = item;
    return item;
  }

  @override
  Future<ReviewItem?> complete(int taskId, DateTime reviewedAt) async {
    final ReviewItem? current = rows[taskId];
    if (current == null || current.mastered) return current;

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
    rows[taskId] = updated;
    return updated;
  }

  @override
  Future<void> deleteAll() async => rows.clear();
}

/// Records what the timer asked it to show.
class RecordingNotificationService implements NotificationService {
  int initialized = 0;
  int permissionRequests = 0;
  int ongoingShown = 0;
  int ongoingCancelled = 0;
  DateTime? ongoingEndsAt;
  final List<String> shown = <String>[];

  @override
  Future<void> initialize() async {
    initialized += 1;
  }

  @override
  Future<void> requestPermission() async {
    permissionRequests += 1;
  }

  @override
  Future<void> showPhaseComplete({
    required String title,
    required String body,
  }) async {
    shown.add(title);
  }

  @override
  Future<void> showOngoing({
    required String title,
    required String body,
    required DateTime endsAt,
  }) async {
    ongoingShown += 1;
    ongoingEndsAt = endsAt;
  }

  @override
  Future<void> cancelOngoing() async {
    ongoingCancelled += 1;
    ongoingEndsAt = null;
  }

  @override
  Future<void> cancelAll() async {
    ongoingEndsAt = null;
  }
}
