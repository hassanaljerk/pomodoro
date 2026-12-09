import 'package:flutter/foundation.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';

/// A timer frozen at one instant, so it can be written to disk and rebuilt.
///
/// The important field is [runStartedAt]: the countdown is always derived from
/// it, so a snapshot taken before the process died still knows exactly how much
/// time is left when the app comes back. Nothing here is a widget or a provider,
/// which keeps the store testable and the engine free of I/O.
@immutable
class TimerSnapshot {
  const TimerSnapshot({
    required this.phase,
    required this.status,
    required this.phaseLength,
    required this.accumulated,
    required this.phaseStartedAt,
    required this.runStartedAt,
    required this.focusCompleted,
    this.taskId,
    this.isReview = false,
    this.reviewStage,
  });

  final SessionType phase;
  final TimerStatus status;

  /// The full length of the current phase, which may differ from the setting
  /// when a task asked for a different duration.
  final Duration phaseLength;

  /// Time spent in the phase before the current run.
  final Duration accumulated;

  final DateTime phaseStartedAt;

  /// When the current run began, or null when idle or paused.
  final DateTime? runStartedAt;

  final int focusCompleted;
  final int? taskId;

  /// A review phase keeps its flag and stage across a restart, so a review that
  /// finishes after the process was killed still advances the schedule.
  final bool isReview;
  final int? reviewStage;

  bool get isRunning => status == TimerStatus.running;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'phase': phase.name,
      'status': status.name,
      'phaseLength': phaseLength.inSeconds,
      'accumulated': accumulated.inSeconds,
      'phaseStartedAt': phaseStartedAt.millisecondsSinceEpoch,
      'runStartedAt': runStartedAt?.millisecondsSinceEpoch,
      'focusCompleted': focusCompleted,
      'taskId': taskId,
      'isReview': isReview,
      'reviewStage': reviewStage,
    };
  }

  /// Reads a snapshot, falling back to a fresh idle focus phase for anything
  /// that is missing or malformed. A corrupt snapshot must never block start-up.
  static TimerSnapshot? fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) return null;

    final SessionType phase = SessionType.values.firstWhere(
      (SessionType value) => value.name == raw['phase'],
      orElse: () => SessionType.focus,
    );
    final TimerStatus status = TimerStatus.values.firstWhere(
      (TimerStatus value) => value.name == raw['status'],
      orElse: () => TimerStatus.idle,
    );

    final int length = _int(raw['phaseLength'], 0);
    final int accumulated = _int(raw['accumulated'], 0);
    final int startedAt = _int(raw['phaseStartedAt'], 0);
    if (length <= 0 || startedAt <= 0) return null;

    final int? runStartedAt = raw['runStartedAt'] is num
        ? _int(raw['runStartedAt'], 0)
        : null;

    final int spent = accumulated < 0
        ? 0
        : (accumulated > length ? length : accumulated);

    return TimerSnapshot(
      phase: phase,
      status: status,
      phaseLength: Duration(seconds: length),
      accumulated: Duration(seconds: spent),
      phaseStartedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
      runStartedAt: runStartedAt == null || runStartedAt <= 0
          ? null
          : DateTime.fromMillisecondsSinceEpoch(runStartedAt),
      focusCompleted: _int(raw['focusCompleted'], 0),
      taskId: raw['taskId'] is num ? _int(raw['taskId'], 0) : null,
      isReview: raw['isReview'] == true,
      reviewStage:
          raw['reviewStage'] is num ? _int(raw['reviewStage'], 0) : null,
    );
  }

  static int _int(Object? value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }
}
