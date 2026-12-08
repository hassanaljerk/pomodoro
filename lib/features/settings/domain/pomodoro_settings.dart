import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/core/design/app_skin.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';

/// User-editable configuration.
///
/// Immutable: every change produces a new instance, which keeps Riverpod state
/// comparison cheap and makes undo/redo trivial later. The JSON reader is
/// tolerant — a missing or corrupt field falls back to its default, so a
/// preference written by an older build can never brick the app.
class PomodoroSettings {
  const PomodoroSettings({
    this.focusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.longBreakEvery = 4,
    this.autoStartNext = false,
    this.notificationsEnabled = true,
    this.language = AppLanguage.system,
    this.appearance = AppAppearance.system,
    this.sceneId = defaultSceneId,
    this.skin = AppSkin.industrial,
    this.reduceMotion = false,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.keepAwake = true,
    this.sceneQuality = SceneQualityPreference.auto,
  });

  static const PomodoroSettings defaults = PomodoroSettings();

  /// The scene shown until the user picks another one.
  static const String defaultSceneId = 'melting_ice';

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int longBreakEvery;
  final bool autoStartNext;
  final bool notificationsEnabled;

  final AppLanguage language;
  final AppAppearance appearance;
  final String sceneId;
  final AppSkin skin;
  final bool reduceMotion;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool keepAwake;

  /// Auto lets the scene step down a tier when frames run long.
  final SceneQualityPreference sceneQuality;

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
    AppLanguage? language,
    AppAppearance? appearance,
    String? sceneId,
    AppSkin? skin,
    bool? reduceMotion,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? keepAwake,
    SceneQualityPreference? sceneQuality,
  }) {
    return PomodoroSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      longBreakEvery: longBreakEvery ?? this.longBreakEvery,
      autoStartNext: autoStartNext ?? this.autoStartNext,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      appearance: appearance ?? this.appearance,
      sceneId: sceneId ?? this.sceneId,
      skin: skin ?? this.skin,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      keepAwake: keepAwake ?? this.keepAwake,
      sceneQuality: sceneQuality ?? this.sceneQuality,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'longBreakEvery': longBreakEvery,
        'autoStartNext': autoStartNext,
        'notificationsEnabled': notificationsEnabled,
        'language': language.name,
        'appearance': appearance.name,
        'sceneId': sceneId,
        'skin': skin.name,
        'reduceMotion': reduceMotion,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'keepAwake': keepAwake,
        'sceneQuality': sceneQuality.name,
      };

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

    String readString(String key, String fallback) {
      final Object? raw = json[key];
      if (raw is! String || raw.isEmpty) return fallback;
      return raw;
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
      language: AppLanguage.fromStorage(json['language'] as String?),
      appearance: AppAppearance.fromStorage(json['appearance'] as String?),
      sceneId: readString('sceneId', defaults.sceneId),
      skin: AppSkin.fromStorage(json['skin'] as String?),
      reduceMotion: readBool('reduceMotion', defaults.reduceMotion),
      soundEnabled: readBool('soundEnabled', defaults.soundEnabled),
      hapticsEnabled: readBool('hapticsEnabled', defaults.hapticsEnabled),
      keepAwake: readBool('keepAwake', defaults.keepAwake),
      sceneQuality: SceneQualityPreference.fromStorage(
        json['sceneQuality'] as String?,
      ),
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
        other.notificationsEnabled == notificationsEnabled &&
        other.language == language &&
        other.appearance == appearance &&
        other.sceneId == sceneId &&
        other.skin == skin &&
        other.reduceMotion == reduceMotion &&
        other.soundEnabled == soundEnabled &&
        other.hapticsEnabled == hapticsEnabled &&
        other.keepAwake == keepAwake &&
        other.sceneQuality == sceneQuality;
  }

  @override
  int get hashCode => Object.hash(
        focusMinutes,
        shortBreakMinutes,
        longBreakMinutes,
        longBreakEvery,
        autoStartNext,
        notificationsEnabled,
        language,
        appearance,
        sceneId,
        skin,
        reduceMotion,
        soundEnabled,
        hapticsEnabled,
        keepAwake,
        sceneQuality,
      );

  @override
  String toString() =>
      'PomodoroSettings(focus: $focusMinutes, short: $shortBreakMinutes, '
      'long: $longBreakMinutes, every: $longBreakEvery, lang: ${language.name}, '
      'skin: ${skin.name}, scene: $sceneId)';
}
