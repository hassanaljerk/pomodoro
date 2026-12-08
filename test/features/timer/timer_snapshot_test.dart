import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';

void main() {
  final DateTime start = DateTime(2026, 12, 8, 10);

  TimerEngine engineAt(DateTime now) =>
      TimerEngine(settings: PomodoroSettings.defaults, now: now);

  group('TimerSnapshot', () {
    test('survives a JSON round trip', () {
      final TimerSnapshot original = TimerSnapshot(
        phase: SessionType.shortBreak,
        status: TimerStatus.paused,
        phaseLength: const Duration(minutes: 5),
        accumulated: const Duration(minutes: 2),
        phaseStartedAt: start,
        runStartedAt: null,
        focusCompleted: 3,
        taskId: 7,
      );

      final TimerSnapshot? copy = TimerSnapshot.fromJson(original.toJson());

      expect(copy, isNotNull);
      expect(copy!.phase, SessionType.shortBreak);
      expect(copy.status, TimerStatus.paused);
      expect(copy.phaseLength, const Duration(minutes: 5));
      expect(copy.accumulated, const Duration(minutes: 2));
      expect(copy.phaseStartedAt, start);
      expect(copy.runStartedAt, isNull);
      expect(copy.focusCompleted, 3);
      expect(copy.taskId, 7);
    });

    test('rejects junk instead of throwing', () {
      expect(TimerSnapshot.fromJson(null), isNull);
      expect(TimerSnapshot.fromJson('nonsense'), isNull);
      expect(TimerSnapshot.fromJson(<String, Object?>{}), isNull);
      // A length of zero could never count down.
      expect(
        TimerSnapshot.fromJson(<String, Object?>{
          'phaseLength': 0,
          'phaseStartedAt': start.millisecondsSinceEpoch,
        }),
        isNull,
      );
    });

    test('clamps an accumulated time longer than the phase', () {
      final TimerSnapshot? copy = TimerSnapshot.fromJson(<String, Object?>{
        'phase': 'focus',
        'status': 'paused',
        'phaseLength': 600,
        'accumulated': 9999,
        'phaseStartedAt': start.millisecondsSinceEpoch,
      });

      expect(copy!.accumulated, const Duration(minutes: 10));
    });

    test('falls back to focus and idle for unknown names', () {
      final TimerSnapshot? copy = TimerSnapshot.fromJson(<String, Object?>{
        'phase': 'siesta',
        'status': 'sideways',
        'phaseLength': 600,
        'phaseStartedAt': start.millisecondsSinceEpoch,
      });

      expect(copy!.phase, SessionType.focus);
      expect(copy.status, TimerStatus.idle);
    });
  });

  group('TimerEngine snapshot and restore', () {
    test('a restored engine keeps the same remaining time', () {
      final TimerEngine engine = engineAt(start)..start(start);
      final TimerSnapshot snapshot = engine.snapshot();

      final TimerEngine restored = engineAt(start)..restore(snapshot);
      final DateTime later = start.add(const Duration(minutes: 6));

      expect(restored.status, TimerStatus.running);
      expect(restored.remaining(later), engine.remaining(later));
      expect(restored.remaining(later), const Duration(minutes: 19));
    });

    test('a paused engine comes back paused, not running', () {
      final TimerEngine engine = engineAt(start)..start(start);
      engine.pause(start.add(const Duration(minutes: 4)));

      final TimerEngine restored = engineAt(start)..restore(engine.snapshot());

      expect(restored.status, TimerStatus.paused);
      expect(
        restored.remaining(start.add(const Duration(hours: 1))),
        const Duration(minutes: 21),
      );
    });

    test('running without a start instant is treated as paused', () {
      final TimerSnapshot broken = TimerSnapshot(
        phase: SessionType.focus,
        status: TimerStatus.running,
        phaseLength: const Duration(minutes: 25),
        accumulated: const Duration(minutes: 5),
        phaseStartedAt: start,
        runStartedAt: null,
        focusCompleted: 0,
      );

      final TimerEngine restored = engineAt(start)..restore(broken);

      expect(restored.status, TimerStatus.paused);
      expect(restored.remaining(start), const Duration(minutes: 20));
    });

    test('the cycle count and the task survive too', () {
      final TimerEngine engine = engineAt(start)..taskId = 11;
      final TimerEngine restored = engineAt(start)..restore(engine.snapshot());

      expect(restored.taskId, 11);
      expect(restored.focusCompleted, engine.focusCompleted);
    });
  });
}
