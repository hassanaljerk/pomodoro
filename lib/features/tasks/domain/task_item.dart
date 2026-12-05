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
  });

  final int? id;
  final String title;
  final bool completed;

  /// How many focus sessions have been finished against this task.
  final int pomodoroCount;

  final DateTime createdAt;

  bool get isPersisted => id != null;

  TaskItem copyWith({
    int? id,
    String? title,
    bool? completed,
    int? pomodoroCount,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Column values for `tasks`. The id is deliberately absent: SQLite assigns
  /// it, and `UPDATE` matches on it separately.
  Map<String, Object?> toRow() => <String, Object?>{
        'title': title,
        'completed': completed ? 1 : 0,
        'pomodoro_count': pomodoroCount,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory TaskItem.fromRow(Map<String, Object?> row) {
    return TaskItem(
      id: row['id'] as int?,
      title: row['title'] as String? ?? '',
      completed: (row['completed'] as int? ?? 0) != 0,
      pomodoroCount: row['pomodoro_count'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['created_at'] as int? ?? 0,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TaskItem &&
        other.id == id &&
        other.title == title &&
        other.completed == completed &&
        other.pomodoroCount == pomodoroCount &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, completed, pomodoroCount, createdAt);

  @override
  String toString() => 'TaskItem(id: $id, title: $title, done: $completed)';
}
