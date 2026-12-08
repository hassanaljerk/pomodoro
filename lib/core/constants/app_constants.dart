/// Build-time constants shared across features.
///
/// Rule: anything the user can change at runtime belongs in `PomodoroSettings`
/// (Task 2). This file holds only values that are fixed for a build, so there is
/// exactly one place to look when a default needs to change.
abstract final class AppConstants {
  static const String appName = 'Pomodoro';

  /// Kept in sync with `pubspec.yaml`; shown on the settings screen.
  static const String appVersion = '0.2.0';

  // ---------------------------------------------------------------------------
  // Default session lengths (become user-configurable in Task 2).
  // ---------------------------------------------------------------------------
  static const Duration defaultFocusDuration = Duration(minutes: 25);
  static const Duration defaultShortBreakDuration = Duration(minutes: 5);
  static const Duration defaultLongBreakDuration = Duration(minutes: 15);

  /// A long break replaces the short break after this many focus sessions.
  static const int defaultSessionsBeforeLongBreak = 4;

  /// Guard rails for custom durations.
  static const int minSessionMinutes = 1;
  static const int maxSessionMinutes = 180;

  // ---------------------------------------------------------------------------
  // Persistence (SQLite via sqflite).
  // ---------------------------------------------------------------------------
  static const String databaseName = 'pomodoro.db';
  static const int databaseVersion = 2;

  // ---------------------------------------------------------------------------
  // Notifications.
  // ---------------------------------------------------------------------------
  static const String notificationChannelId = 'pomodoro_timer';
  static const String notificationChannelName = 'Timer';

  /// The silent channel used by the ongoing countdown.
  static const String ongoingChannelId = 'pomodoro_ongoing';
  static const String ongoingChannelName = 'Timer in progress';
}
