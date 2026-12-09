import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/core/notifications/notification_service.dart';
import 'package:pomodoro/features/activity_log/application/activity_controller.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_repository.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';
import 'package:pomodoro/features/timer/data/timer_snapshot_store.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// How often the running timer re-reads the clock. Overridable so tests do not
/// have to wait a real second.
final Provider<Duration> tickIntervalProvider =
    Provider<Duration>((ref) => const Duration(seconds: 1));

/// Where the running phase is remembered between launches.
final Provider<TimerSnapshotStore> timerSnapshotStoreProvider =
    Provider<TimerSnapshotStore>((ref) => PrefsTimerSnapshotStore());

final NotifierProvider<TimerController, TimerState> timerProvider =
    NotifierProvider<TimerController, TimerState>(TimerController.new);

/// Drives [TimerEngine] from the UI and persists finished focus sessions.
///
/// The engine is the source of truth; this class only schedules ticks, converts
/// the engine to a [TimerState] and writes to the database.
class TimerController extends Notifier<TimerState> {
  late TimerEngine _engine;
  Timer? _ticker;
  bool _disposed = false;
  bool _permissionRequested = false;
  int _pulse = 0;

  DateTime _now() => ref.read(clockProvider)();

  @override
  TimerState build() {
    _disposed = false;
    _stopTicker();

    // Read once and listen, instead of watching: a duration change must not
    // rebuild the controller, or the current phase, task and elapsed time
    // would be thrown away.
    final PomodoroSettings settings = ref.read(settingsProvider);
    _engine = TimerEngine(settings: settings, now: _now());

    ref.listen<PomodoroSettings>(settingsProvider,
        (PomodoroSettings? previous, PomodoroSettings next) {
      if (_disposed) return;
      _engine.updateSettings(next);
      state = _snapshot();
    });

    ref.onDispose(() {
      _disposed = true;
      _stopTicker();
    });

    // The snapshot is read after the first frame is scheduled: a restored timer
    // must not delay start-up, and a missing snapshot is not an error.
    unawaited(_restore());

    return _snapshot();
  }

  /// Brings back the phase that was running when the process last stopped.
  ///
  /// If the end timestamp has already passed, the phase is finished here and
  /// logged once, which is the whole point of storing an instant rather than a
  /// countdown: time keeps moving while the app does not.
  Future<void> _restore() async {
    final TimerSnapshot? snapshot;
    try {
      snapshot = await ref.read(timerSnapshotStoreProvider).load();
    } catch (_) {
      return;
    }
    if (snapshot == null || _disposed) return;

    _engine.restore(snapshot);

    CompletedPhase? finished;
    if (_engine.status == TimerStatus.running) {
      finished = _engine.tick(_now());
    }
    if (_disposed) return;

    state = _snapshot();
    _schedule();
    if (finished != null) {
      await _handleFinished(finished);
    }
    if (_engine.status == TimerStatus.running) {
      _showOngoing();
    } else {
      unawaited(ref.read(notificationServiceProvider).cancelOngoing());
    }
    _save();
  }

  /// Writes the current phase to storage. Best effort, never awaited by the UI.
  void _save() {
    final TimerSnapshot snapshot = _engine.snapshot();
    unawaited(() async {
      try {
        await ref.read(timerSnapshotStoreProvider).save(snapshot);
      } catch (_) {
        // Forgetting the timer is never worse than interrupting it.
      }
    }());
  }

  /// Keeps a silent countdown in the shade, with the end instant baked in.
  void _showOngoing() {
    if (!ref.read(settingsProvider).notificationsEnabled) return;
    if (_engine.status != TimerStatus.running) return;

    final AppLocalizations l10n =
        localizationsFor(ref.read(settingsProvider).language);
    final DateTime endsAt = _now().add(_engine.remaining(_now()));
    final String title = switch (_engine.phase) {
      SessionType.focus => l10n.focus,
      SessionType.shortBreak => l10n.shortBreak,
      SessionType.longBreak => l10n.longBreak,
    };

    unawaited(
      ref.read(notificationServiceProvider).showOngoing(
            title: title,
            body: l10n.ongoingBody,
            endsAt: endsAt,
          ),
    );
  }

  void _hideOngoing() {
    unawaited(ref.read(notificationServiceProvider).cancelOngoing());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _schedule() {
    _stopTicker();
    if (_disposed || _engine.status != TimerStatus.running) return;

    // A one-shot timer re-armed after every tick: no timer exists while the
    // clock is stopped, which keeps background usage and tests clean.
    _ticker = Timer(ref.read(tickIntervalProvider), _onTick);
  }

  void _onTick() {
    if (_disposed) return;

    final CompletedPhase? finished = _engine.tick(_now());
    if (finished != null) {
      unawaited(_handleFinished(finished));
    }

    state = _snapshot();
    _schedule();
  }

  TimerState _snapshot() {
    final DateTime now = _now();
    return TimerState(
      phase: _engine.phase,
      status: _engine.status,
      remaining: _engine.remaining(now),
      phaseLength: _engine.phaseLength,
      cyclePosition: _engine.cyclePosition,
      taskId: _engine.taskId,
      completionPulse: _pulse,
      isReview: _engine.isReview,
      reviewStage: _engine.reviewStage,
    );
  }

  void start() {
    if (!_permissionRequested) {
      _permissionRequested = true;
      unawaited(ref.read(notificationServiceProvider).requestPermission());
    }

    _engine.start(_now());
    state = _snapshot();
    _schedule();
    _save();
    _showOngoing();
  }

  void pause() {
    _engine.pause(_now());
    state = _snapshot();
    _stopTicker();
    _save();
    _hideOngoing();
  }

  void toggle() {
    if (_engine.status == TimerStatus.running) {
      pause();
    } else {
      start();
    }
  }

  void reset() {
    _engine.reset(_now());
    state = _snapshot();
    _stopTicker();
    _save();
    _hideOngoing();
  }

  Future<void> skip() async {
    final CompletedPhase? finished = _engine.skip(_now());

    state = _snapshot();
    _schedule();
    _save();
    _hideOngoing();

    if (finished != null) {
      await _handleFinished(finished);
    }
  }

  /// Switches the phase from the segmented control.
  void selectPhase(SessionType type) {
    _engine.setPhase(type, _now());
    state = _snapshot();
    _stopTicker();
    _save();
    _hideOngoing();
  }

  /// Prepares the timer for a task: focus phase, the task's length, linked.
  /// Used by the play button on a task row.
  Future<void> startTask(int taskId, int minutes) async {
    final int length = minutes.clamp(1, 90).toInt();
    if (ref.read(settingsProvider).focusMinutes != length) {
      await ref.read(settingsProvider.notifier).setFocusMinutes(length);
    }
    selectPhase(SessionType.focus);
    selectTask(taskId);
  }

  /// Starts a spaced-repetition review with its own length.
  ///
  /// Reuses the whole timer: the review is a focus phase that carries a flag
  /// and a stage. It is logged to History and advances the schedule only when
  /// the countdown reaches zero; a pause, reset or skip never advances it.
  void startReview({
    required int taskId,
    required int stage,
    required int minutes,
  }) {
    final int length = minutes.clamp(5, 180).toInt();
    _engine.setReviewPhase(
      length: Duration(minutes: length),
      taskId: taskId,
      stage: stage,
      now: _now(),
    );
    state = _snapshot();
    _stopTicker();
    _save();
    _hideOngoing();
    start();
  }

  /// Links the current (and following) focus phases to a task. Null clears it.
  /// Choosing a task by hand leaves review mode: the review belongs to the
  /// task the review was started from.
  void selectTask(int? taskId) {
    _engine.taskId = taskId;
    _engine.clearReview();
    state = _snapshot();
    _save();
  }

  /// A short vibration and the system alert tone, each behind its setting.
  ///
  /// Best effort: headless tests and desktop have no platform channel, and a
  /// missing channel must never take a finished phase down with it.
  void _playFeedback() {
    final PomodoroSettings settings = ref.read(settingsProvider);
    if (!settings.hapticsEnabled && !settings.soundEnabled) return;

    unawaited(() async {
      try {
        if (settings.hapticsEnabled) {
          await HapticFeedback.mediumImpact();
        }
        if (settings.soundEnabled) {
          await SystemSound.play(SystemSoundType.alert);
        }
      } catch (error) {
        debugPrint('phase feedback unavailable: $error');
      }
    }());
  }

  Future<void> _handleFinished(CompletedPhase finished) async {
    if (!finished.completed) return;

    // The countdown in the shade belonged to the phase that just ended.
    _hideOngoing();
    _save();

    // The dial beats once and the phone answers in the hand.
    _pulse += 1;
    if (!_disposed) state = _snapshot();
    _playFeedback();

    final bool isFocus = finished.type == SessionType.focus;

    final NotificationService notifications =
        ref.read(notificationServiceProvider);
    final SessionRepository sessions = ref.read(sessionRepositoryProvider);
    final TaskRepository tasks = ref.read(taskRepositoryProvider);

    final AppLocalizations l10n =
        localizationsFor(ref.read(settingsProvider).language);
    final String title = finished.type == SessionType.focus
        ? l10n.notificationFocusTitle
        : l10n.notificationBreakTitle;
    final String body = switch (_engine.phase) {
      SessionType.focus => l10n.notificationFocusNext,
      SessionType.shortBreak => l10n.notificationShortBreakBody,
      SessionType.longBreak => l10n.notificationLongBreakBody,
    };
    unawaited(
      notifications.showPhaseComplete(title: title, body: body),
    );

    if (!isFocus) {
      _afterFinish();
      return;
    }

    try {
      await sessions.add(
        PomodoroSession(
          type: finished.type,
          startedAt: finished.startedAt,
          endedAt: finished.endedAt,
          plannedSeconds: finished.planned.inSeconds,
          actualSeconds: finished.actual.inSeconds,
          taskId: finished.taskId,
          isReview: finished.isReview,
          reviewStage: finished.reviewStage,
        ),
      );

      final int? taskId = finished.taskId;
      if (finished.isReview) {
        // Only a review that reached zero gets here; a skip is filtered by the
        // `completed` guard above. Completing it advances the schedule exactly
        // once, in a transaction.
        if (taskId != null) {
          await ref
              .read(reviewRepositoryProvider)
              .complete(taskId, finished.endedAt);
          ref.invalidate(reviewsProvider);
        }
      } else if (taskId != null) {
        await tasks.incrementPomodoro(taskId);
      }
    } catch (_) {
      // A failed write must never take the timer down with it.
      _afterFinish();
      return;
    }

    _afterFinish();
  }

  /// Shared tail of [_handleFinished]: remember the new phase, keep the ongoing
  /// countdown alive when the next phase starts by itself, refresh the lists.
  void _afterFinish() {
    if (_disposed) return;
    _save();
    if (_engine.status == TimerStatus.running) {
      _showOngoing();
    }
    ref.invalidate(activityProvider);
    ref.invalidate(tasksProvider);
    ref.invalidate(reviewsProvider);
  }
}
