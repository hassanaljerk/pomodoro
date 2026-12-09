import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';

void main() {
  final DateTime base = DateTime(2026, 12, 6, 9);

  TimerEngine build() => TimerEngine(
        settings: PomodoroSettings.defaults,
        now: base,
      );

  test('a review phase has its own length, task and stage', () {
    final TimerEngine engine = build();

    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 2,
      now: base,
    );

    expect(engine.phase, SessionType.focus);
    expect(engine.isReview, isTrue);
    expect(engine.reviewStage, 2);
    expect(engine.taskId, 12);
    expect(engine.phaseLength, const Duration(minutes: 7));
    expect(engine.remaining(base), const Duration(minutes: 7));
  });

  test('finishing a review reports the flag and the stage exactly once', () {
    final TimerEngine engine = build();
    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 2,
      now: base,
    );
    engine.start(base);

    final CompletedPhase? finished =
        engine.tick(base.add(const Duration(minutes: 7)));

    expect(finished, isNotNull);
    expect(finished!.completed, isTrue);
    expect(finished.isReview, isTrue);
    expect(finished.reviewStage, 2);
    expect(finished.taskId, 12);

    // The break that follows is an ordinary phase.
    expect(engine.isReview, isFalse);
    expect(engine.reviewStage, isNull);
    expect(engine.phase, SessionType.shortBreak);
  });

  test('skipping a review reports an incomplete phase', () {
    final TimerEngine engine = build();
    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 3,
      now: base,
    );
    engine.start(base);

    final CompletedPhase? skipped =
        engine.skip(base.add(const Duration(minutes: 2)));

    expect(skipped, isNotNull);
    expect(skipped!.completed, isFalse);
    expect(skipped.isReview, isTrue);
    expect(skipped.reviewStage, 3);
    expect(engine.isReview, isFalse);
  });

  test('changing the focus setting does not resize a running review', () {
    final TimerEngine engine = build();
    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 1,
      now: base,
    );
    engine.start(base);

    engine.updateSettings(PomodoroSettings.defaults.copyWith(focusMinutes: 50));

    expect(engine.phaseLength, const Duration(minutes: 7));
    expect(engine.remaining(base), const Duration(minutes: 7));
  });

  test('a snapshot keeps review mode across a restart', () {
    final TimerEngine engine = build();
    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 4,
      now: base,
    );
    engine.start(base);

    final TimerSnapshot snapshot = engine.snapshot();
    final TimerEngine restored = build()..restore(snapshot);

    expect(restored.isReview, isTrue);
    expect(restored.reviewStage, 4);
    expect(restored.taskId, 12);
    expect(restored.phaseLength, const Duration(minutes: 7));
    expect(restored.status, TimerStatus.running);
  });

  test('leaving review mode clears the stage without changing the phase', () {
    final TimerEngine engine = build();
    engine.setReviewPhase(
      length: const Duration(minutes: 7),
      taskId: 12,
      stage: 2,
      now: base,
    );

    engine.clearReview();

    expect(engine.isReview, isFalse);
    expect(engine.reviewStage, isNull);
    expect(engine.phase, SessionType.focus);
    expect(engine.taskId, 12);
  });
}
