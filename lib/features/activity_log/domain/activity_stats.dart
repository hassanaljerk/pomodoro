import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';

/// One calendar day of focus work.
class DaySummary {
  const DaySummary({
    required this.day,
    required this.sessions,
    required this.focus,
    this.reviewSessions = 0,
    this.reviewFocus = Duration.zero,
  });

  /// Local midnight of the day.
  final DateTime day;

  final int sessions;
  final Duration focus;

  /// Review sessions logged on this day, kept separate from focus work.
  final int reviewSessions;
  final Duration reviewFocus;

  /// "Today", "Yesterday", or "Wed 3 Dec". [today] is the reference date.
  String label(DateTime today) {
    final int diff = _dateOnly(today).difference(_dateOnly(day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';

    const List<String> weekdays = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]}';
  }
}

/// Aggregates over the activity log.
class ActivityStats {
  const ActivityStats({
    required this.days,
    required this.todaySessions,
    required this.todayFocus,
    required this.totalSessions,
    required this.totalFocus,
    this.bestDay,
    this.streak = 0,
    this.week = const <DaySummary>[],
    this.todayReviewSessions = 0,
    this.todayReviewFocus = Duration.zero,
    this.totalReviewSessions = 0,
    this.totalReviewFocus = Duration.zero,
  });

  static const ActivityStats empty = ActivityStats(
    days: <DaySummary>[],
    todaySessions: 0,
    todayFocus: Duration.zero,
    totalSessions: 0,
    totalFocus: Duration.zero,
  );

  /// Newest day first.
  final List<DaySummary> days;

  final int todaySessions;
  final Duration todayFocus;
  final int totalSessions;
  final Duration totalFocus;

  /// The day with the most focus time, or null when nothing is logged.
  final DaySummary? bestDay;

  /// Consecutive days with at least one session, counting back from today
  /// (or from yesterday, so the streak survives until the day is over).
  final int streak;

  /// The last seven days, oldest first, with empty days filled in.
  final List<DaySummary> week;

  /// Review work, kept out of the focus totals.
  final int todayReviewSessions;
  final Duration todayReviewFocus;
  final int totalReviewSessions;
  final Duration totalReviewFocus;

  bool get isEmpty => days.isEmpty;

  /// Only completed focus phases count: breaks are not work, and a skipped
  /// phase is not a finished pomodoro.
  factory ActivityStats.fromSessions(
    List<PomodoroSession> sessions, {
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final DateTime today = _dateOnly(reference);

    final Map<DateTime, int> sessionCounts = <DateTime, int>{};
    final Map<DateTime, int> seconds = <DateTime, int>{};
    final Map<DateTime, int> reviewCounts = <DateTime, int>{};
    final Map<DateTime, int> reviewSeconds = <DateTime, int>{};
    int totalSessions = 0;
    int totalSeconds = 0;
    int totalReviewSessions = 0;
    int totalReviewSeconds = 0;

    for (final PomodoroSession session in sessions) {
      if (session.type != SessionType.focus) continue;
      if (session.actualSeconds <= 0) continue;

      final DateTime day = _dateOnly(session.startedAt.toLocal());

      if (session.isReview) {
        reviewCounts.update(day, (int v) => v + 1, ifAbsent: () => 1);
        reviewSeconds.update(
          day,
          (int v) => v + session.actualSeconds,
          ifAbsent: () => session.actualSeconds,
        );
        totalReviewSessions += 1;
        totalReviewSeconds += session.actualSeconds;
        continue;
      }

      sessionCounts.update(day, (int v) => v + 1, ifAbsent: () => 1);
      seconds.update(
        day,
        (int v) => v + session.actualSeconds,
        ifAbsent: () => session.actualSeconds,
      );

      totalSessions += 1;
      totalSeconds += session.actualSeconds;
    }

    final List<DaySummary> days = <DaySummary>[
      for (final MapEntry<DateTime, int> entry in sessionCounts.entries)
        DaySummary(
          day: entry.key,
          sessions: entry.value,
          focus: Duration(seconds: seconds[entry.key] ?? 0),
          reviewSessions: reviewCounts[entry.key] ?? 0,
          reviewFocus: Duration(seconds: reviewSeconds[entry.key] ?? 0),
        ),
    ]..sort((DaySummary a, DaySummary b) => b.day.compareTo(a.day));

    DaySummary? todaySummary;
    for (final DaySummary summary in days) {
      if (summary.day == today) {
        todaySummary = summary;
        break;
      }
    }

    DaySummary? best;
    for (final DaySummary summary in days) {
      if (best == null || summary.focus > best.focus) best = summary;
    }

    int streak = 0;
    DateTime cursor =
        sessionCounts.containsKey(today) ? today : today.subtract(_oneDay);
    while (sessionCounts.containsKey(cursor)) {
      streak += 1;
      cursor = cursor.subtract(_oneDay);
    }

    final List<DaySummary> week = <DaySummary>[
      for (int i = 6; i >= 0; i--)
        _summaryFor(days, today.subtract(Duration(days: i))),
    ];

    return ActivityStats(
      days: List<DaySummary>.unmodifiable(days),
      todaySessions: todaySummary?.sessions ?? 0,
      todayFocus: todaySummary?.focus ?? Duration.zero,
      totalSessions: totalSessions,
      totalFocus: Duration(seconds: totalSeconds),
      bestDay: best,
      streak: streak,
      week: List<DaySummary>.unmodifiable(week),
      todayReviewSessions: reviewCounts[today] ?? 0,
      todayReviewFocus: Duration(seconds: reviewSeconds[today] ?? 0),
      totalReviewSessions: totalReviewSessions,
      totalReviewFocus: Duration(seconds: totalReviewSeconds),
    );
  }
}

/// UTC midnight of the calendar date, which makes day differences immune to
/// daylight-saving shifts.
///
/// A `DaySummary.day` is already a UTC date, so it is taken as-is; anything
/// else is converted to local time first so its calendar date is the one the
/// user saw.
DateTime _dateOnly(DateTime value) {
  if (value.isUtc) return DateTime.utc(value.year, value.month, value.day);
  final DateTime local = value.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

/// `45m`, `1h`, `2h 05m`.
String formatFocusDuration(Duration duration) {
  final int minutes = duration.inMinutes;
  if (minutes < 60) return '${minutes}m';

  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  return rest == 0
      ? '${hours}h'
      : '${hours}h ${rest.toString().padLeft(2, '0')}m';
}

const Duration _oneDay = Duration(days: 1);

/// A zero-filled summary for [day], so a chart can draw every slot.
DaySummary _summaryFor(List<DaySummary> days, DateTime day) {
  for (final DaySummary summary in days) {
    if (summary.day == day) return summary;
  }
  return DaySummary(day: day, sessions: 0, focus: Duration.zero);
}
