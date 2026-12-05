import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

import '../../support/fake_repositories.dart';

void main() {
  late FakeTaskRepository tasks;
  late FakeSessionRepository sessions;
  late RecordingNotificationService notifications;
  late DateTime now;
  late ProviderContainer container;

  List<Override> overrides({Duration? tickInterval}) {
    return <Override>[
      taskRepositoryProvider.overrideWithValue(tasks),
      sessionRepositoryProvider.overrideWithValue(sessions),
      notificationServiceProvider.overrideWithValue(notifications),
      clockProvider.overrideWithValue(() => now),
      if (tickInterval != null)
        tickIntervalProvider.overrideWithValue(tickInterval),
    ];
  }

  setUp(() {
    tasks = FakeTaskRepository();
    sessions = FakeSessionRepository();
    notifications = RecordingNotificationService();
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
    expect(notifications.shown, <SessionType>[SessionType.focus]);
  });
}
