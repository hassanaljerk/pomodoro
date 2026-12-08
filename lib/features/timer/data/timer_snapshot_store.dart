import 'dart:convert';

import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the running timer is remembered between process lifetimes.
abstract interface class TimerSnapshotStore {
  Future<TimerSnapshot?> load();

  /// Passing null forgets the snapshot.
  Future<void> save(TimerSnapshot? snapshot);
}

/// Stores the snapshot as one JSON string, next to the settings.
///
/// Every call is best effort: a failed read means "no timer", and a failed write
/// means the app simply forgets it, which is never worse than crashing.
class PrefsTimerSnapshotStore implements TimerSnapshotStore {
  PrefsTimerSnapshotStore({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String storageKey = 'pomodoro.timer.v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  @override
  Future<TimerSnapshot?> load() async {
    try {
      final SharedPreferences prefs = await _prefs;
      final String? raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return null;
      return TimerSnapshot.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(TimerSnapshot? snapshot) async {
    try {
      final SharedPreferences prefs = await _prefs;
      if (snapshot == null) {
        await prefs.remove(storageKey);
      } else {
        await prefs.setString(storageKey, jsonEncode(snapshot.toJson()));
      }
    } catch (_) {
      return;
    }
  }
}

/// Keeps the snapshot in memory. Used by tests and by the widget tests that
/// never want to touch a platform channel.
class MemoryTimerSnapshotStore implements TimerSnapshotStore {
  TimerSnapshot? snapshot;

  @override
  Future<TimerSnapshot?> load() async => snapshot;

  @override
  Future<void> save(TimerSnapshot? next) async => snapshot = next;
}
