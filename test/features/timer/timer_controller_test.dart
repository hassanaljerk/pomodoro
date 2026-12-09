import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/data/timer_snapshot_store.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';

import '../../support/fake_repositories.dart';

void main() {
  late FakeTaskRepository tasks;
  late FakeSessionRepository sessions;
  late FakeReviewRepository reviews;
  late RecordingNotificationService notifications;
  late MemoryTimerSnapshotStore snapshots;
  late DateTime now;
  late ProviderContainer container;

  List<Override> overrides({Duration? tickInterval}) {
    return <Override>[
      taskRepositoryProvider.overrideWithValue(tasks),
      sessionRepositoryProvider.overrideWithValue(sessions),
      reviewRepositoryProvider.overrideWithValue(reviews),
      notificationServiceProvider.overrideWithValue(notifications),
      timerSnapshotStoreProvider.overrideWithValue(snapshots),
      clockProvider.overrideWithValue(() => now),
      if (tickInterval != null)
        tickIntervalProvider.overrideWithValue(tickInterval),
    ];
  }

  setUp(() {
    tasks = FakeTaskRepository();
    sessions = FakeSessionRepository();
    reviews = FakeReviewRepository();
    notifications = RecordingNotificationService();
    snapshots = MemoryTimerSnapshotStore();
    now = DateTime(2026, 12, 6, 9);
    container = ProviderContainer(overrides: overrides());
  });

  tearDown(() => container.dispose());

  TimerState read() => container.read(timerProvider);

  test('starts idle on a full focus phase', () {
    expect(read().phase, SessionType.focus);
    expect(read().status, TimerStatus.idle);
    expect(read().timeLabel, '25:00');
    expect(read().actionLabel, 'Start');
  });

  test('start asks for notification permission once', () {
    final TimerController controller = container.read(timerProvider.notifier);

    controller.start();
    controller.pause();
    controller.start();

    expect(read().status, TimerStatus.running);
    expect(notifications.permissionRequests, 1);
  });

  test('startReview runs the suggested length and marks the phase', () {
    container
        .read(timerProvider.notifier)
        .startReview(taskId: 7, stage: 2, minutes: 7);

    expect(read().isReview, isTrue);
    expect(read().reviewStage, 2);
    expect(read().taskId, 7);
    expect(read().phaseLength, const Duration(minutes: 7));
    expect(read().timeLabel, '07:00');
    expect(read().status, TimerStatus.running);
  });

  test('startReview clamps the length to the five-minute floor', () {
    container
        .read(timerProvider.notifier)
        .startReview(taskId: 7, stage: 1, minutes: 2);

    expect(read().phaseLength, const Duration(minutes: 5));
    expect(read().timeLabel, '05:00');
  });

  test('pause freezes the countdown', () {
    final TimerController controller = container.read(timerProvider.notifier);

    controller.start();
    now = now.add(const Duration(minutes: 5));
    controller.pause();

    expect(read().status, TimerStatus.paused);
    expect(read().timeLabel, '20:00');
    expect(read().actionLabel, 'Resume');

    now = now.add(const Duration(hours: 1));
    controller.start();
    expect(read().timeLabel, '20:00');
  });

  test('reset returns to the full phase', () {
    final TimerController controller = container.read(timerProvider.notifier);

    controller.start();
    now = now.add(const Duration(minutes: 3));
    controller.reset();

    expect(read().status, TimerStatus.idle);
    expect(read().timeLabel, '25:00');
    expect(read().progress, 0);
  });

  test('skipping advances the phase without logging a session', () async {
    final TimerController controller = container.read(timerProvider.notifier);

    controller.start();
    now = now.add(const Duration(minutes: 2));
    await controller.skip();

    expect(read().phase, SessionType.shortBreak);
    expect(read().timeLabel, '05:00');
    expect(read().cyclePosition, 0);
    expect(sessions.rows, isEmpty);
    expect(notifications.shown, isEmpty);
  });

  test('selecting a task keeps it on the timer state', () {
    container.read(timerProvider.notifier).selectTask(42);

    expect(read().taskId, 42);
  });

  test('starting writes a snapshot and shows the ongoing countdown', () async {
    final TimerController controller = container.read(timerProvider.notifier);
    controller.start();
    await Future<void>.delayed(Duration.zero);

    expect(snapshots.snapshot, isNotNull);
    expect(snapshots.snapshot!.status, TimerStatus.running);
    expect(snapshots.snapshot!.runStartedAt, now);
    expect(notifications.ongoingShown, 1);
    expect(
      notifications.ongoingEndsAt,
      now.add(const Duration(minutes: 25)),
    );
  });

  test('pausing hides the ongoing countdown and keeps the snapshot', () async {
    final TimerController controller = container.read(timerProvider.notifier);
    controller.start();
    now = now.add(const Duration(minutes: 4));
    controller.pause();
    await Future<void>.delayed(Duration.zero);

    expect(notifications.ongoingCancelled, greaterThanOrEqualTo(1));
    expect(snapshots.snapshot!.status, TimerStatus.paused);
    expect(snapshots.snapshot!.accumulated, const Duration(minutes: 4));
  });

  test('a snapshot taken mid-phase is restored and keeps counting', () async {
    snapshots.snapshot = TimerSnapshot(
      phase: SessionType.focus,
      status: TimerStatus.running,
      phaseLength: const Duration(minutes: 25),
      accumulated: Duration.zero,
      phaseStartedAt: now.subtract(const Duration(minutes: 10)),
      runStartedAt: now.subtract(const Duration(minutes: 10)),
      focusCompleted: 0,
    );

    // Reading the provider is what a cold start does; restore lands a frame
    // later, so the first frame still shows the default.
    container.read(timerProvider);
    await Future<void>.delayed(Duration.zero);

    expect(read().status, TimerStatus.running);
    expect(read().timeLabel, '15:00');
  });

  test('a phase that ended while the app was dead is logged once', () async {
    snapshots.snapshot = TimerSnapshot(
      phase: SessionType.focus,
      status: TimerStatus.running,
      phaseLength: const Duration(minutes: 25),
      accumulated: Duration.zero,
      phaseStartedAt: now.subtract(const Duration(hours: 2)),
      runStartedAt: now.subtract(const Duration(hours: 2)),
      focusCompleted: 0,
    );

    container.read(timerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(read().phase, SessionType.shortBreak);
    expect(sessions.rows, hasLength(1));
    expect(sessions.rows.single.actualSeconds, 25 * 60);
    expect(snapshots.snapshot!.phase, SessionType.shortBreak);
  });

  test('a finished focus phase is written to the log', () async {
    final ProviderContainer fast = ProviderContainer(
      overrides: overrides(tickInterval: const Duration(milliseconds: 5)),
    );
    addTearDown(fast.dispose);

    final TimerController controller = fast.read(timerProvider.notifier);
    controller.start();

    // Jump past the end of the phase; the next tick notices it.
    now = now.add(const Duration(minutes: 26));
    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(fast.read(timerProvider).phase, SessionType.shortBreak);
    expect(sessions.rows, hasLength(1));
    expect(sessions.rows.single.type, SessionType.focus);
    expect(sessions.rows.single.actualSeconds, 25 * 60);
    expect(notifications.shown, <String>['Focus complete']);
  });
}
