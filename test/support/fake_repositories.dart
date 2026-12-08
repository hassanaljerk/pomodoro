import 'package:pomodoro/core/notifications/notification_service.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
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
