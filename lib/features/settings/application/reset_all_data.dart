import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/activity_log/application/activity_controller.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';

/// Wipes everything the user has made: tasks, the activity log, the remembered
/// timer and the settings.
///
/// A provider rather than a method on the screen, so the same code path is
/// covered by tests without pumping a widget. The language is kept: someone who
/// reads Arabic should not be thrown back into English by clearing their data.
final Provider<ResetAllData> resetAllDataProvider =
    Provider<ResetAllData>(ResetAllData.new);

class ResetAllData {
  ResetAllData(this._ref);

  final Ref _ref;

  Future<void> call() async {
    final AppLanguage language = _ref.read(settingsProvider).language;

    await _ref.read(taskRepositoryProvider).deleteAll();
    await _ref.read(sessionRepositoryProvider).deleteAll();
    await _ref.read(reviewRepositoryProvider).deleteAll();
    await _ref.read(timerSnapshotStoreProvider).save(null);
    await _ref.read(notificationServiceProvider).cancelAll();

    _ref.read(timerProvider.notifier).reset();
    await _ref
        .read(settingsProvider.notifier)
        .update(PomodoroSettings.defaults.copyWith(language: language));

    _ref.invalidate(activityProvider);
    _ref.invalidate(tasksProvider);
    _ref.invalidate(reviewsProvider);
  }
}
