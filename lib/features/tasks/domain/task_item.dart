/// A single thing the user wants to focus on.
///
/// [id] is null until the row has been written; the database owns it.
class TaskItem {
  const TaskItem({
    this.id,
    required this.title,
    this.completed = false,
    this.pomodoroCount = 0,
    required this.createdAt,
    this.scheduledAt,
    this.durationMinutes = 25,
  });

  final int? id;
  final String title;
  final bool completed;

  /// How many focus sessions have been finished against this task.
  final int pomodoroCount;

  final DateTime createdAt;

  /// When the task is planned, or null for "someday" (shown under Today).
  final DateTime? scheduledAt;

  /// How long the task is expected to take; the play button uses it as the
  /// focus length, capped at 90.
  final int durationMinutes;

  bool get isPersisted => id != null;

  bool get isScheduled => scheduledAt != null;

  TaskItem copyWith({
    int? id,
    String? title,
    bool? completed,
    int? pomodoroCount,
    DateTime? createdAt,
    DateTime? scheduledAt,
    bool clearSchedule = false,
    int? durationMinutes,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: clearSchedule ? null : (scheduledAt ?? this.scheduledAt),
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }

  /// Column values for `tasks`. The id is deliberately absent: SQLite assigns
  /// it, and `UPDATE` matches on it separately.
  Map<String, Object?> toRow() => <String, Object?>{
        'title': title,
        'completed': completed ? 1 : 0,
        'pomodoro_count': pomodoroCount,
        'created_at': createdAt.millisecondsSinceEpoch,
        'scheduled_at': scheduledAt?.millisecondsSinceEpoch,
        'duration_minutes': durationMinutes,
      };

  factory TaskItem.fromRow(Map<String, Object?> row) {
    final int? scheduled = row['scheduled_at'] as int?;
    return TaskItem(
      id: row['id'] as int?,
      title: row['title'] as String? ?? '',
      completed: (row['completed'] as int? ?? 0) != 0,
      pomodoroCount: row['pomodoro_count'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['created_at'] as int? ?? 0,
      ),
      scheduledAt: scheduled == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(scheduled),
      durationMinutes: row['duration_minutes'] as int? ?? 25,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TaskItem &&
        other.id == id &&
        other.title == title &&
        other.completed == completed &&
        other.pomodoroCount == pomodoroCount &&
        other.createdAt == createdAt &&
        other.scheduledAt == scheduledAt &&
        other.durationMinutes == durationMinutes;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        completed,
        pomodoroCount,
        createdAt,
        scheduledAt,
        durationMinutes,
      );

  @override
  String toString() => 'TaskItem(id: $id, title: $title, done: $completed)';
}
