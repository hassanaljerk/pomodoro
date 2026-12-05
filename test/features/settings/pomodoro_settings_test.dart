import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/constants/app_constants.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

void main() {
  group('PomodoroSettings', () {
    test('defaults match the agreed pomodoro cycle', () {
      const PomodoroSettings settings = PomodoroSettings.defaults;

      expect(settings.focusMinutes, 25);
      expect(settings.shortBreakMinutes, 5);
      expect(settings.longBreakMinutes, 15);
      expect(settings.longBreakEvery, 4);
      expect(settings.autoStartNext, isFalse);
      expect(settings.notificationsEnabled, isTrue);
      expect(settings.focusDuration, const Duration(minutes: 25));
      expect(settings.shortBreakDuration, const Duration(minutes: 5));
      expect(settings.longBreakDuration, const Duration(minutes: 15));
    });

    test('JSON round-trip preserves every field', () {
      const PomodoroSettings original = PomodoroSettings(
        focusMinutes: 40,
        shortBreakMinutes: 7,
        longBreakMinutes: 20,
        longBreakEvery: 3,
        autoStartNext: true,
        notificationsEnabled: false,
      );

      final PomodoroSettings copy = PomodoroSettings.fromJson(original.toJson());

      expect(copy, original);
      expect(copy.hashCode, original.hashCode);
    });

    test('missing keys fall back to the defaults', () {
      expect(PomodoroSettings.fromJson(<String, Object?>{}),
          PomodoroSettings.defaults);
    });

    test('out-of-range numbers are replaced, not clamped silently', () {
      final PomodoroSettings tooSmall =
          PomodoroSettings.fromJson(<String, Object?>{'focusMinutes': 0});
      final PomodoroSettings tooLarge = PomodoroSettings.fromJson(
        <String, Object?>{'focusMinutes': AppConstants.maxSessionMinutes + 1},
      );

      expect(tooSmall.focusMinutes, PomodoroSettings.defaults.focusMinutes);
      expect(tooLarge.focusMinutes, PomodoroSettings.defaults.focusMinutes);
    });

    test('numeric strings are accepted, junk is not', () {
      final PomodoroSettings fromString =
          PomodoroSettings.fromJson(<String, Object?>{'focusMinutes': '45'});
      final PomodoroSettings fromJunk =
          PomodoroSettings.fromJson(<String, Object?>{'focusMinutes': 'many'});

      expect(fromString.focusMinutes, 45);
      expect(fromJunk.focusMinutes, PomodoroSettings.defaults.focusMinutes);
    });

    test('wrong boolean types fall back to the default', () {
      final PomodoroSettings settings = PomodoroSettings.fromJson(
        <String, Object?>{'autoStartNext': 'yes'},
      );

      expect(settings.autoStartNext, PomodoroSettings.defaults.autoStartNext);
    });

    test('copyWith changes only the requested field', () {
      const PomodoroSettings base = PomodoroSettings.defaults;
      final PomodoroSettings changed = base.copyWith(focusMinutes: 50);

      expect(changed.focusMinutes, 50);
      expect(changed.shortBreakMinutes, base.shortBreakMinutes);
      expect(changed.longBreakEvery, base.longBreakEvery);
      expect(changed, isNot(base));
    });
  });
}
