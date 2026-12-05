import 'dart:convert';

import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings stored as one JSON string in `shared_preferences`.
///
/// A single key keeps migration trivial: add a field to [PomodoroSettings] and
/// old values simply fall back to their defaults.
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String storageKey = 'pomodoro.settings.v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  @override
  Future<PomodoroSettings> load() async {
    try {
      final SharedPreferences prefs = await _prefs;
      final String? raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return PomodoroSettings.defaults;

      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return PomodoroSettings.defaults;

      return PomodoroSettings.fromJson(decoded);
    } catch (_) {
      // Corrupt JSON, unavailable platform channel — defaults are always safe.
      return PomodoroSettings.defaults;
    }
  }

  @override
  Future<void> save(PomodoroSettings settings) async {
    final SharedPreferences prefs = await _prefs;
    await prefs.setString(storageKey, jsonEncode(settings.toJson()));
  }
}
