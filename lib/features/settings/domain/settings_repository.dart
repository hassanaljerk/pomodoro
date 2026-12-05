import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

/// Where user settings live. Implementations must never throw on read: a broken
/// store degrades to defaults.
abstract interface class SettingsRepository {
  Future<PomodoroSettings> load();

  Future<void> save(PomodoroSettings settings);
}
