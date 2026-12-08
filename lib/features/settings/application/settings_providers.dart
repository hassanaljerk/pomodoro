import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_skin.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/settings/data/prefs_settings_repository.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/domain/settings_repository.dart';

/// The value the settings are seeded with.
///
/// `main()` loads the stored settings before `runApp` and overrides this, so
/// the UI never has to render a loading state for something it needs on the
/// very first frame. Tests get the defaults.
final Provider<PomodoroSettings> initialSettingsProvider =
    Provider<PomodoroSettings>((ref) => PomodoroSettings.defaults);

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((ref) => PrefsSettingsRepository());

final NotifierProvider<SettingsController, PomodoroSettings> settingsProvider =
    NotifierProvider<SettingsController, PomodoroSettings>(
  SettingsController.new,
);

/// Holds the current settings and writes them through to storage.
///
/// The state is updated first and persisted second: the timer must react
/// immediately even if the write is slow or fails.
class SettingsController extends Notifier<PomodoroSettings> {
  @override
  PomodoroSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(PomodoroSettings next) async {
    if (next == state) return;
    state = next;
    try {
      await ref.read(settingsRepositoryProvider).save(next);
    } catch (_) {
      // Persisting is best effort; the in-memory value is already correct.
    }
  }

  Future<void> setFocusMinutes(int minutes) =>
      update(state.copyWith(focusMinutes: minutes));

  Future<void> setShortBreakMinutes(int minutes) =>
      update(state.copyWith(shortBreakMinutes: minutes));

  Future<void> setLongBreakMinutes(int minutes) =>
      update(state.copyWith(longBreakMinutes: minutes));

  Future<void> setLongBreakEvery(int sessions) =>
      update(state.copyWith(longBreakEvery: sessions));

  Future<void> setAutoStartNext(bool enabled) =>
      update(state.copyWith(autoStartNext: enabled));

  Future<void> setNotificationsEnabled(bool enabled) =>
      update(state.copyWith(notificationsEnabled: enabled));

  Future<void> setLanguage(AppLanguage language) =>
      update(state.copyWith(language: language));

  Future<void> setAppearance(AppAppearance appearance) =>
      update(state.copyWith(appearance: appearance));

  Future<void> setSceneId(String sceneId) =>
      update(state.copyWith(sceneId: sceneId));

  Future<void> setSceneQuality(SceneQualityPreference quality) =>
      update(state.copyWith(sceneQuality: quality));

  Future<void> setSkin(AppSkin skin) => update(state.copyWith(skin: skin));

  Future<void> setReduceMotion(bool enabled) =>
      update(state.copyWith(reduceMotion: enabled));

  Future<void> setSoundEnabled(bool enabled) =>
      update(state.copyWith(soundEnabled: enabled));

  Future<void> setHapticsEnabled(bool enabled) =>
      update(state.copyWith(hapticsEnabled: enabled));

  Future<void> setKeepAwake(bool enabled) =>
      update(state.copyWith(keepAwake: enabled));
}
