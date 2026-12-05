import 'package:pomodoro/core/constants/app_constants.dart';

/// User-editable timer configuration.
///
/// Immutable: every change produces a new instance, which keeps Riverpod state
/// comparison cheap and makes undo/redo trivial later.
class PomodoroSettings {
  const PomodoroSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.longBreakEvery = 4,
    this.autoStartNext = false,
    this.notificationsEnabled = true,
  });

  static const PomodoroSettings defaults = PomodoroSettings();

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int longBreakEvery;
  final bool autoStartNext;
  final bool notificationsEnabled;

  Duration get focusDuration => Duration(minutes: focusMinutes);

  Duration get shortBreakDuration => Duration(minutes: shortBreakMinutes);

  Duration get longBreakDuration => Duration(minutes: longBreakMinutes);

  PomodoroSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? longBreakEvery,
    bool? autoStartNext,
    bool? notificationsEnabled,
  }) {
    return PomodoroSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      longBreakEvery: longBreakEvery ?? this.longBreakEvery,
      autoStartNext: autoStartNext ?? this.autoStartNext,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'longBreakEvery': longBreakEvery,
        'autoStartNext': autoStartNext,
        'notificationsEnabled': notificationsEnabled,
      };

  /// Tolerant reader: anything missing or out of range falls back to the
  /// default instead of throwing, so a corrupt preference can never brick the
  /// timer.
  factory PomodoroSettings.fromJson(Map<String, Object?> json) {
    int readInt(String key, int fallback, int min, int max) {
      final Object? raw = json[key];
      final int? value = raw is int ? raw : int.tryParse('$raw');
      if (value == null || value < min || value > max) return fallback;
      return value;
    }

    bool readBool(String key, bool fallback) {
      final Object? raw = json[key];
      return raw is bool ? raw : fallback;
    }

    return PomodoroSettings(
      focusMinutes: readInt('focusMinutes', defaults.focusMinutes,
          AppConstants.minSessionMinutes, AppConstants.maxSessionMinutes),
      shortBreakMinutes: readInt('shortBreakMinutes', defaults.shortBreakMinutes,
          AppConstants.minSessionMinutes, AppConstants.maxSessionMinutes),
      longBreakMinutes: readInt('longBreakMinutes', defaults.longBreakMinutes,
          AppConstants.minSessionMinutes, AppConstants.maxSessionMinutes),
      longBreakEvery:
          readInt('longBreakEvery', defaults.longBreakEvery, 1, 12),
      autoStartNext: readBool('autoStartNext', defaults.autoStartNext),
      notificationsEnabled:
          readBool('notificationsEnabled', defaults.notificationsEnabled),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PomodoroSettings &&
        other.focusMinutes == focusMinutes &&
        other.shortBreakMinutes == shortBreakMinutes &&
        other.longBreakMinutes == longBreakMinutes &&
        other.longBreakEvery == longBreakEvery &&
        other.autoStartNext == autoStartNext &&
        other.notificationsEnabled == notificationsEnabled;
  }

  @override
  int get hashCode => Object.hash(
        focusMinutes,
        shortBreakMinutes,
        longBreakMinutes,
        longBreakEvery,
        autoStartNext,
        notificationsEnabled,
      );

  @override
  String toString() =>
      'PomodoroSettings(focus: $focusMinutes, short: $shortBreakMinutes, '
      'long: $longBreakMinutes, every: $longBreakEvery)';
}
