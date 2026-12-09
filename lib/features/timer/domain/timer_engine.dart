import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';

/// Where the countdown is.
enum TimerStatus { idle, running, paused }

/// A phase that has just ended, handed to the caller so it can be logged.
class CompletedPhase {
  const CompletedPhase({
    required this.type,
    required this.startedAt,
    required this.endedAt,
    required this.planned,
    required this.actual,
    required this.completed,
    this.taskId,
    this.isReview = false,
    this.reviewStage,
  });

  final SessionType type;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration planned;
  final Duration actual;

  /// True when the countdown reached zero, false when the user skipped.
  final bool completed;

  final int? taskId;

  /// True when the phase was a spaced-repetition review.
  final bool isReview;

  /// The review stage (1–5) this phase belonged to.
  final int? reviewStage;

  @override
  String toString() => 'CompletedPhase(${type.name}, $actual, '
      'completed: $completed${isReview ? ', review $reviewStage' : ''})';
}

/// The timer as a pure state machine: no widgets, no timers, no I/O.
///
/// Time is passed in on every call and never read from the system clock, so a
/// backgrounded app, a missed frame or a test that jumps an hour forward all
/// produce the same answer. `start` records the wall-clock instant; the
/// remaining time is always derived from it.
class TimerEngine {
  TimerEngine({required PomodoroSettings settings, required DateTime now})
      : _settings = settings,
        _phaseLength = settings.focusDuration,
        _phaseStartedAt = now;

  PomodoroSettings _settings;

  SessionType _phase = SessionType.focus;
  Duration _phaseLength;
  DateTime _phaseStartedAt;
  TimerStatus _status = TimerStatus.idle;

  /// Time already spent in this phase, excluding the current run.
  Duration _accumulated = Duration.zero;

  /// When the current uninterrupted run began, or null when not running.
  DateTime? _runStartedAt;

  int _focusCompleted = 0;

  /// The task the current phases are logged against, or null for none.
  int? taskId;

  /// Review mode: a focus phase with a custom length and a stage to advance.
  bool _isReview = false;
  int? _reviewStage;

  SessionType get phase => _phase;

  TimerStatus get status => _status;

  bool get isRunning => _status == TimerStatus.running;

  bool get isReview => _isReview;

  int? get reviewStage => _reviewStage;

  Duration get phaseLength => _phaseLength;

  /// How many focus phases have been completed in the current cycle.
  int get focusCompleted => _focusCompleted;

  /// A frozen copy of everything needed to rebuild this engine later.
  ///
  /// Taken on every transition rather than on every tick: the remaining time is
  /// derived from [TimerSnapshot.runStartedAt], so a second-by-second write
  /// would be pure waste.
  TimerSnapshot snapshot() {
    return TimerSnapshot(
      phase: _phase,
      status: _status,
      phaseLength: _phaseLength,
      accumulated: _accumulated,
      phaseStartedAt: _phaseStartedAt,
      runStartedAt: _runStartedAt,
      focusCompleted: _focusCompleted,
      taskId: taskId,
      isReview: _isReview,
      reviewStage: _reviewStage,
    );
  }

  /// Puts the engine back where [snapshot] left it.
  ///
  /// A snapshot claiming to be running without a start instant is treated as
  /// paused, so a half-written record can never produce a timer that cannot
  /// reach zero.
  void restore(TimerSnapshot snapshot) {
    _phase = snapshot.phase;
    _phaseLength = snapshot.phaseLength;
    _phaseStartedAt = snapshot.phaseStartedAt;
    _accumulated = snapshot.accumulated;
    _focusCompleted = snapshot.focusCompleted;
    taskId = snapshot.taskId;
    _isReview = snapshot.isReview;
    _reviewStage = snapshot.reviewStage;

    final DateTime? started = snapshot.runStartedAt;
    if (snapshot.isRunning && started != null) {
      _runStartedAt = started;
      _status = TimerStatus.running;
    } else {
      _runStartedAt = null;
      _status = snapshot.status == TimerStatus.idle
          ? TimerStatus.idle
          : TimerStatus.paused;
    }
  }

  /// How many of the four dots are filled.
  int get cyclePosition {
    final int every = _settings.longBreakEvery;
    if (every <= 0) return 0;
    if (_phase == SessionType.longBreak) return every;
    return _focusCompleted % every;
  }

  Duration elapsed(DateTime now) {
    Duration value = _accumulated;
    final DateTime? started = _runStartedAt;

    if (_status == TimerStatus.running && started != null) {
      final Duration delta = now.difference(started);
      if (!delta.isNegative) value += delta;
    }

    return value > _phaseLength ? _phaseLength : value;
  }

  Duration remaining(DateTime now) {
    final Duration left = _phaseLength - elapsed(now);
    return left.isNegative ? Duration.zero : left;
  }

  double progress(DateTime now) {
    final int total = _phaseLength.inMilliseconds;
    if (total <= 0) return 0;
    return (elapsed(now).inMilliseconds / total).clamp(0.0, 1.0).toDouble();
  }

  /// Switches phase manually and restarts its countdown. The cycle count is
  /// kept: choosing a break by hand does not complete a focus session.
  /// Applies new durations without losing the current phase or elapsed time.
  void updateSettings(PomodoroSettings settings) {
    _settings = settings;
    // A review phase has its own length; changing the focus setting must not
    // silently resize a review that is already running.
    if (_isReview) return;
    _phaseLength = _lengthOf(_phase);
  }

  void setPhase(SessionType type, DateTime now) {
    _phase = type;
    _phaseLength = _lengthOf(type);
    _phaseStartedAt = now;
    _accumulated = Duration.zero;
    _runStartedAt = null;
    _status = TimerStatus.idle;
    _isReview = false;
    _reviewStage = null;
  }

  /// Puts the timer into review mode: a focus phase of [length] linked to
  /// [taskId] and [stage]. The caller starts it like any other phase.
  void setReviewPhase({
    required Duration length,
    required int taskId,
    required int stage,
    required DateTime now,
  }) {
    _phase = SessionType.focus;
    _phaseLength = length;
    _phaseStartedAt = now;
    _accumulated = Duration.zero;
    _runStartedAt = null;
    _status = TimerStatus.idle;
    this.taskId = taskId;
    _isReview = true;
    _reviewStage = stage;
  }

  /// Leaves review mode without changing the phase. Used when the user links a
  /// different task to the running timer.
  void clearReview() {
    _isReview = false;
    _reviewStage = null;
  }

  void start(DateTime now) {
    if (_status == TimerStatus.running) return;

    if (_status == TimerStatus.idle) {
      // A fresh phase: the wall clock starts here.
      _accumulated = Duration.zero;
      _phaseStartedAt = now;
    }

    _runStartedAt = now;
    _status = TimerStatus.running;
  }

  void pause(DateTime now) {
    if (_status != TimerStatus.running) return;

    _accumulated = elapsed(now);
    _runStartedAt = null;
    _status = TimerStatus.paused;
  }

  void reset(DateTime now) {
    _accumulated = Duration.zero;
    _runStartedAt = null;
    _status = TimerStatus.idle;
    _phaseStartedAt = now;
  }

  /// Returns the finished phase when the countdown ran out, otherwise null.
  CompletedPhase? tick(DateTime now) {
    if (_status != TimerStatus.running) return null;
    if (remaining(now) > Duration.zero) return null;
    return _finish(now, completed: true);
  }

  /// Ends the phase early. The result is flagged as not completed, so callers
  /// can decide not to log it.
  CompletedPhase? skip(DateTime now) => _finish(now, completed: false);

  CompletedPhase _finish(DateTime now, {required bool completed}) {
    final Duration actual = completed ? _phaseLength : elapsed(now);

    final CompletedPhase finished = CompletedPhase(
      type: _phase,
      startedAt: _phaseStartedAt,
      endedAt: now,
      planned: _phaseLength,
      actual: actual,
      completed: completed,
      taskId: taskId,
      isReview: _isReview,
      reviewStage: _reviewStage,
    );

    if (completed && _phase == SessionType.focus) {
      _focusCompleted += 1;
    }

    // Review mode belongs to the phase that just ended; the break that follows
    // is an ordinary break.
    _isReview = false;
    _reviewStage = null;

    final SessionType next = _advancePhase();

    _phase = next;
    _phaseLength = _lengthOf(next);
    _phaseStartedAt = now;
    _accumulated = Duration.zero;
    _runStartedAt = null;
    _status = TimerStatus.idle;

    if (_settings.autoStartNext) {
      _runStartedAt = now;
      _status = TimerStatus.running;
    }

    return finished;
  }

  SessionType _advancePhase() {
    if (_phase == SessionType.focus) {
      final int every = _settings.longBreakEvery;
      final bool longBreakDue =
          every > 0 && _focusCompleted > 0 && _focusCompleted % every == 0;
      return longBreakDue ? SessionType.longBreak : SessionType.shortBreak;
    }

    if (_phase == SessionType.longBreak) {
      // A long break closes the cycle.
      _focusCompleted = 0;
    }

    return SessionType.focus;
  }

  Duration _lengthOf(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return _settings.focusDuration;
      case SessionType.shortBreak:
        return _settings.shortBreakDuration;
      case SessionType.longBreak:
        return _settings.longBreakDuration;
    }
  }
}
