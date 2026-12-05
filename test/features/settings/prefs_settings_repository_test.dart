import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/settings/data/prefs_settings_repository.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('load returns the defaults when nothing is stored', () async {
    final PrefsSettingsRepository repository = PrefsSettingsRepository();

    expect(await repository.load(), PomodoroSettings.defaults);
  });

  test('save then load round-trips the settings', () async {
    final PrefsSettingsRepository repository = PrefsSettingsRepository();
    const PomodoroSettings settings = PomodoroSettings(
      focusMinutes: 30,
      shortBreakMinutes: 6,
      longBreakMinutes: 18,
      longBreakEvery: 5,
      autoStartNext: true,
      notificationsEnabled: false,
    );

    await repository.save(settings);
    final PrefsSettingsRepository fresh = PrefsSettingsRepository();

    expect(await fresh.load(), settings);
  });

  test('corrupt JSON degrades to the defaults instead of throwing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PrefsSettingsRepository.storageKey: '{not json at all',
    });

    final PrefsSettingsRepository repository = PrefsSettingsRepository();

    expect(await repository.load(), PomodoroSettings.defaults);
  });

  test('a JSON array is rejected, not cast', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PrefsSettingsRepository.storageKey: '[1, 2, 3]',
    });

    final PrefsSettingsRepository repository = PrefsSettingsRepository();

    expect(await repository.load(), PomodoroSettings.defaults);
  });
}
