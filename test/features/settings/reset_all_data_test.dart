import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/settings/application/reset_all_data.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/data/timer_snapshot_store.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

import '../../support/fake_repositories.dart';

void main() {
  late FakeTaskRepository tasks;
  late FakeSessionRepository sessions;
  late FakeReviewRepository reviews;
  late RecordingNotificationService notifications;
  late MemoryTimerSnapshotStore snapshots;
  late ProviderContainer container;

  setUp(() {
    tasks = FakeTaskRepository();
    sessions = FakeSessionRepository();
    reviews = FakeReviewRepository();
    notifications = RecordingNotificationService();
    snapshots = MemoryTimerSnapshotStore();

    container = ProviderContainer(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(tasks),
        sessionRepositoryProvider.overrideWithValue(sessions),
        reviewRepositoryProvider.overrideWithValue(reviews),
        notificationServiceProvider.overrideWithValue(notifications),
        timerSnapshotStoreProvider.overrideWithValue(snapshots),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('wipes tasks, sessions, the snapshot and the settings', () async {
    await tasks.create('Write the report');
    await reviews.enroll(1, DateTime(2026, 12, 8, 9));
    await sessions.add(
      PomodoroSession(
        type: SessionType.focus,
        startedAt: DateTime(2026, 12, 8, 9),
        endedAt: DateTime(2026, 12, 8, 9, 25),
        plannedSeconds: 1500,
        actualSeconds: 1500,
      ),
    );
    await container
        .read(settingsProvider.notifier)
        .setFocusMinutes(40);
    container.read(timerProvider.notifier).start();
    await Future<void>.delayed(Duration.zero);

    expect(tasks.rows, hasLength(1));
    expect(sessions.rows, hasLength(1));
    expect(reviews.rows, hasLength(1));
    expect(snapshots.snapshot, isNotNull);

    await container.read(resetAllDataProvider)();

    expect(tasks.rows, isEmpty);
    expect(sessions.rows, isEmpty);
    expect(reviews.rows, isEmpty);
    expect(
      container.read(settingsProvider).focusMinutes,
      PomodoroSettings.defaults.focusMinutes,
    );
    expect(container.read(timerProvider).status, TimerStatus.idle);
    expect(container.read(timerProvider).timeLabel, '25:00');
  });

  test('keeps the language the user chose', () async {
    await container
        .read(settingsProvider.notifier)
        .setLanguage(AppLanguage.arabic);

    await container.read(resetAllDataProvider)();

    expect(container.read(settingsProvider).language, AppLanguage.arabic);
  });

  test('clears the shade', () async {
    await container.read(resetAllDataProvider)();

    expect(notifications.ongoingCancelled, greaterThanOrEqualTo(1));
  });
}
