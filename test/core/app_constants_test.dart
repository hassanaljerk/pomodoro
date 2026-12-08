import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('defaults describe the classic pomodoro cycle', () {
      expect(AppConstants.defaultFocusDuration, const Duration(minutes: 25));
      expect(AppConstants.defaultShortBreakDuration, const Duration(minutes: 5));
      expect(AppConstants.defaultLongBreakDuration, const Duration(minutes: 15));
      expect(AppConstants.defaultSessionsBeforeLongBreak, 4);
    });

    test('long break is longer than a short break', () {
      expect(
        AppConstants.defaultLongBreakDuration.inMinutes,
        greaterThan(AppConstants.defaultShortBreakDuration.inMinutes),
      );
    });

    test('duration guard rails are ordered', () {
      expect(
        AppConstants.minSessionMinutes,
        lessThan(AppConstants.maxSessionMinutes),
      );
      expect(AppConstants.defaultFocusDuration.inMinutes,
          greaterThanOrEqualTo(AppConstants.minSessionMinutes));
      expect(AppConstants.defaultFocusDuration.inMinutes,
          lessThanOrEqualTo(AppConstants.maxSessionMinutes));
    });

    test('the version shown in the app matches pubspec', () {
      final String pubspec = File('pubspec.yaml').readAsStringSync();
      final RegExpMatch? match =
          RegExp(r'^version:\s*([0-9.]+)\+', multiLine: true).firstMatch(pubspec);

      expect(match, isNotNull, reason: 'pubspec has no version line');
      expect(AppConstants.appVersion, match!.group(1));
    });

    test('database and notification identifiers are set', () {
      expect(AppConstants.databaseName, isNotEmpty);
      expect(AppConstants.databaseVersion, greaterThan(0));
      expect(AppConstants.notificationChannelId, isNotEmpty);
    });
  });
}
