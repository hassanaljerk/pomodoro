import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

void main() {
  final DateTime base = DateTime(2026, 12, 6, 9);

  TimerEngine build({PomodoroSettings? settings}) {
    return TimerEngine(
      settings: settings ?? PomodoroSettings.defaults,
      now: base,
    );
  }

  test('a new engine is idle on a full focus phase', () {
    final TimerEngine engine = build();

    expect(engine.phase, SessionType.focus);
    expect(engine.status, TimerStatus.idle);
    expect(engine.phaseLength, const Duration(minutes: 25));
    expect(engine.remaining(base), const Duration(minutes: 25));
    expect(engine.progress(base), 0);
    expect(engine.cyclePosition, 0);
  });

  test('running consumes wall-clock time', () {
    final TimerEngine engine = build();
    engine.start(base);

    final DateTime after12 = base.add(const Duration(minutes: 12, seconds: 30));

    expect(engine.remaining(after12), const Duration(minutes: 12, seconds: 30));
    expect(engine.progress(after12), closeTo(0.5, 0.001));
  });

  test('pausing freezes the countdown and resuming continues it', () {
    final TimerEngine engine = build();

    engine.start(base);
    final DateTime pausedAt = base.add(const Duration(minutes: 10));
    engine.pause(pausedAt);

    expect(engine.status, TimerStatus.paused);
    expect(engine.remaining(pausedAt), const Duration(minutes: 15));

    // An hour of real time passes while paused: nothing is consumed.
    final DateTime later = pausedAt.add(const Duration(hours: 1));
    expect(engine.remaining(later), const Duration(minutes: 15));

    engine.start(later);
    final DateTime resumed = later.add(const Duration(minutes: 5));

    expect(engine.remaining(resumed), const Duration(minutes: 10));
  });

  test('tick is a no-op while idle or while time remains', () {
    final TimerEngine engine = build();

    expect(engine.tick(base), isNull);

    engine.start(base);
    expect(engine.tick(base.add(const Duration(minutes: 1))), isNull);
  });

  test('tick at zero ends the phase and starts a short break', () {
    final TimerEngine engine = build();
    engine.start(base);

    final DateTime end = base.add(const Duration(minutes: 25));
    final CompletedPhase? finished = engine.tick(end);

    expect(finished, isNotNull);
    expect(finished!.type, SessionType.focus);
    expect(finished.completed, isTrue);
    expect(finished.actual, const Duration(minutes: 25));
    expect(finished.startedAt, base);
    expect(finished.endedAt, end);

    expect(engine.phase, SessionType.shortBreak);
    expect(engine.status, TimerStatus.idle);
    expect(engine.remaining(end), const Duration(minutes: 5));
    expect(engine.cyclePosition, 1);
  });

  test('the fourth completed focus session leads to a long break', () {
    final TimerEngine engine = build();
    DateTime now = base;

    for (int i = 1; i <= 4; i++) {
      engine.start(now);
      now = now.add(engine.phaseLength);
      final CompletedPhase finished = engine.tick(now)!;

      expect(finished.type, SessionType.focus);
      expect(engine.cyclePosition, i);

      if (i < 4) {
        expect(engine.phase, SessionType.shortBreak);
        engine.skip(now);
        expect(engine.phase, SessionType.focus);
      }
    }

    expect(engine.phase, SessionType.longBreak);
    expect(engine.remaining(now), const Duration(minutes: 15));
    expect(engine.cyclePosition, 4);

    engine.skip(now);
    expect(engine.phase, SessionType.focus);
    expect(engine.cyclePosition, 0);
  });

  test('skipping reports the elapsed time and does not count a pomodoro', () {
    final TimerEngine engine = build();
    engine.start(base);

    final DateTime skippedAt = base.add(const Duration(minutes: 4));
    final CompletedPhase? finished = engine.skip(skippedAt);

    expect(finished, isNotNull);
    expect(finished!.completed, isFalse);
    expect(finished.actual, const Duration(minutes: 4));
    expect(finished.planned, const Duration(minutes: 25));

    expect(engine.phase, SessionType.shortBreak);
    expect(engine.cyclePosition, 0);
  });

  test('reset returns to a full, stopped phase', () {
    final TimerEngine engine = build();
    engine.start(base);

    final DateTime resetAt = base.add(const Duration(minutes: 3));
    engine.reset(resetAt);

    expect(engine.status, TimerStatus.idle);
    expect(engine.remaining(resetAt), const Duration(minutes: 25));
    expect(engine.progress(resetAt), 0);
  });

  test('autoStartNext begins the break immediately', () {
    final TimerEngine engine = build(
      settings: PomodoroSettings.defaults.copyWith(autoStartNext: true),
    );

    engine.start(base);
    final DateTime end = base.add(const Duration(minutes: 25));
    engine.tick(end);

    expect(engine.phase, SessionType.shortBreak);
    expect(engine.status, TimerStatus.running);
    expect(engine.remaining(end), const Duration(minutes: 5));
  });

  test('the linked task id travels with the finished phase', () {
    final TimerEngine engine = build();
    engine.taskId = 7;
    engine.start(base);

    final CompletedPhase finished =
        engine.tick(base.add(const Duration(minutes: 25)))!;

    expect(finished.taskId, 7);
  });

  test('custom durations are respected', () {
    final TimerEngine engine = build(
      settings: const PomodoroSettings(
        focusMinutes: 50,
        shortBreakMinutes: 10,
        longBreakMinutes: 30,
        longBreakEvery: 2,
      ),
    );

    expect(engine.remaining(base), const Duration(minutes: 50));

    engine.start(base);
    DateTime now = base.add(const Duration(minutes: 50));
    engine.tick(now);
    expect(engine.phaseLength, const Duration(minutes: 10));

    engine.skip(now);
    engine.start(now);
    now = now.add(const Duration(minutes: 50));
    engine.tick(now);

    expect(engine.phase, SessionType.longBreak);
    expect(engine.phaseLength, const Duration(minutes: 30));
  });
}
