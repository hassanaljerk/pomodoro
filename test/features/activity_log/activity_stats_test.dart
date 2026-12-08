import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/activity_log/domain/activity_stats.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';

PomodoroSession session({
  required DateTime at,
  SessionType type = SessionType.focus,
  int seconds = 1500,
  int? taskId,
}) {
  return PomodoroSession(
    type: type,
    startedAt: at,
    endedAt: at.add(Duration(seconds: seconds)),
    plannedSeconds: seconds,
    actualSeconds: seconds,
    taskId: taskId,
  );
}

void main() {
  final DateTime today = DateTime(2026, 12, 6, 12);

  test('no sessions produces an empty summary', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      const <PomodoroSession>[],
      now: today,
    );

    expect(stats.isEmpty, isTrue);
    expect(stats.todaySessions, 0);
    expect(stats.todayFocus, Duration.zero);
    expect(stats.totalSessions, 0);
  });

  test('focus sessions are grouped by local day, newest first', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[
        session(at: DateTime(2026, 12, 6, 9)),
        session(at: DateTime(2026, 12, 6, 10)),
        session(at: DateTime(2026, 12, 5, 8)),
      ],
      now: today,
    );

    expect(stats.days, hasLength(2));
    expect(stats.days.first.sessions, 2);
    expect(stats.days.first.focus, const Duration(minutes: 50));
    expect(stats.days.last.sessions, 1);
    expect(stats.todaySessions, 2);
    expect(stats.todayFocus, const Duration(minutes: 50));
    expect(stats.totalSessions, 3);
    expect(stats.totalFocus, const Duration(minutes: 75));
  });

  test('breaks are not counted as focus time', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[
        session(at: DateTime(2026, 12, 6, 9)),
        session(at: DateTime(2026, 12, 6, 9, 30), type: SessionType.shortBreak),
        session(at: DateTime(2026, 12, 6, 9, 40), type: SessionType.longBreak),
      ],
      now: today,
    );

    expect(stats.totalSessions, 1);
    expect(stats.totalFocus, const Duration(minutes: 25));
  });

  test('a skipped phase with no elapsed time is ignored', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[session(at: DateTime(2026, 12, 6, 9), seconds: 0)],
      now: today,
    );

    expect(stats.isEmpty, isTrue);
  });

  test('day labels read Today, Yesterday, then the date', () {
    final DaySummary summary = DaySummary(
      day: DateTime.utc(2026, 12, 6),
      sessions: 1,
      focus: const Duration(minutes: 25),
    );

    expect(summary.label(DateTime(2026, 12, 6, 12)), 'Today');
    expect(summary.label(DateTime(2026, 12, 7, 12)), 'Yesterday');
    expect(summary.label(DateTime(2026, 12, 10, 12)), 'Sun 6 Dec');
  });

  test('durations are formatted for a small stat block', () {
    expect(formatFocusDuration(const Duration(minutes: 0)), '0m');
    expect(formatFocusDuration(const Duration(minutes: 45)), '45m');
    expect(formatFocusDuration(const Duration(minutes: 60)), '1h');
    expect(formatFocusDuration(const Duration(minutes: 125)), '2h 05m');
  });

  test('the best day is the one with the most focus time', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[
        session(at: DateTime(2026, 12, 6, 9)),
        session(at: DateTime(2026, 12, 5, 9)),
        session(at: DateTime(2026, 12, 5, 10)),
        session(at: DateTime(2026, 12, 5, 11)),
      ],
      now: today,
    );

    expect(stats.bestDay, isNotNull);
    expect(stats.bestDay!.day, DateTime.utc(2026, 12, 5));
    expect(stats.bestDay!.focus, const Duration(minutes: 75));
  });

  test('the streak counts back from today', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[
        session(at: DateTime(2026, 12, 6, 9)),
        session(at: DateTime(2026, 12, 5, 9)),
        session(at: DateTime(2026, 12, 4, 9)),
        session(at: DateTime(2026, 12, 2, 9)),
      ],
      now: today,
    );

    expect(stats.streak, 3);
  });

  test('the streak survives until today has a session', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[
        session(at: DateTime(2026, 12, 5, 9)),
        session(at: DateTime(2026, 12, 4, 9)),
      ],
      now: today,
    );

    expect(stats.streak, 2);
    expect(stats.week, hasLength(7));
  });

  test('the week always has seven slots, oldest first', () {
    final ActivityStats stats = ActivityStats.fromSessions(
      <PomodoroSession>[session(at: DateTime(2026, 12, 6, 9))],
      now: today,
    );

    expect(stats.week, hasLength(7));
    expect(stats.week.last.day, DateTime.utc(2026, 12, 6));
    expect(stats.week.last.focus, const Duration(minutes: 25));
    expect(stats.week.first.day, DateTime.utc(2026, 11, 30));
    expect(stats.week.first.focus, Duration.zero);
  });
}
