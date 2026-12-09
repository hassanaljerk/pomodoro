import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

/// Everything the timer UI needs, as one immutable snapshot.
class TimerState {
  const TimerState({
    required this.phase,
    required this.status,
    required this.remaining,
    required this.phaseLength,
    required this.cyclePosition,
    this.taskId,
    this.completionPulse = 0,
    this.isReview = false,
    this.reviewStage,
  });

  final SessionType phase;
  final TimerStatus status;
  final Duration remaining;
  final Duration phaseLength;

  /// Filled dots in the cycle indicator.
  final int cyclePosition;

  final int? taskId;

  /// True when the current focus phase is a spaced-repetition review.
  final bool isReview;

  /// The review stage (1–5) being reviewed.
  final int? reviewStage;

  /// Bumped once per completed phase, so the dial can beat exactly once
  /// without the UI having to diff the clock.
  final int completionPulse;

  bool get isRunning => status == TimerStatus.running;

  bool get isPaused => status == TimerStatus.paused;

  /// The phase has not been started yet, so the action is "Start", not "Resume".
  bool get isFresh => remaining >= phaseLength;

  double get progress {
    final int total = phaseLength.inMilliseconds;
    if (total <= 0) return 0;
    final double done = 1 - remaining.inMilliseconds / total;
    return done.clamp(0.0, 1.0).toDouble();
  }

  /// `mm:ss`, rounded up so the first second is not skipped by sub-second drift.
  String get timeLabel {
    final int totalSeconds = (remaining.inMilliseconds / 1000).ceil();
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String get phaseLabel => phase.label;

  String get actionLabel {
    if (isRunning) return 'Pause';
    if (isPaused) return 'Resume';
    return isFresh ? 'Start' : 'Resume';
  }
}
