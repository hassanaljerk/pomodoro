/// The three phases of a pomodoro cycle.
enum SessionType {
  focus('Focus'),
  shortBreak('Short break'),
  longBreak('Long break');

  const SessionType(this.label);

  /// Sentence-case name used in the UI and in notifications.
  final String label;

  bool get isBreak => this != SessionType.focus;

  /// Stored by name in SQLite, so renaming the enum would need a migration.
  static SessionType fromStorage(String value) {
    return SessionType.values.firstWhere(
      (SessionType type) => type.name == value,
      orElse: () => SessionType.focus,
    );
  }
}
