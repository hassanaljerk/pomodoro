import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/features/activity_log/application/activity_controller.dart';
import 'package:pomodoro/features/activity_log/domain/activity_stats.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The activity tab: today's number, the record, the last seven days, then the
/// day-by-day log.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ActivityStats> async = ref.watch(activityProvider);
    final ActivityStats stats = async.value ?? ActivityStats.empty;
    final DateTime today = ref.watch(clockProvider)();
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    // A sliver list, not a Column with an Expanded child: at 1.3 text on a
    // 360x640 screen the header block alone is taller than the page, and a
    // Column would overflow instead of scrolling.
    final List<Widget> header = <Widget>[
      Text(l10n.activity, style: type.overline),
      const SizedBox(height: AppSpacing.s5),
      Text(
        stats.todaySessions == 0 ? l10n.noSessionsToday : l10n.todayFocus,
        style: type.caption.copyWith(color: t.muted),
      ),
      const SizedBox(height: AppSpacing.s1),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Flexible(
            child: _CountUp(
              value: stats.todayFocus.inMinutes,
              style: type.display.copyWith(
                fontSize: 84,
                height: 0.95,
                color: t.ink,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Text(
            l10n.minutesShort,
            style: type.label.copyWith(color: t.muted),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s5),
      Row(
        children: <Widget>[
          _Cell(value: stats.totalSessions, label: l10n.allTime),
          const _CellDivider(),
          _Cell(
            value: stats.bestDay == null
                ? '—'
                : formatDurationShort(l10n, stats.bestDay!.focus),
            label: l10n.bestDay,
          ),
          const _CellDivider(),
          _Cell(value: stats.streak, label: l10n.dayStreak),
        ],
      ),
      const SizedBox(height: AppSpacing.s3),
      Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.reviewSessions,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.caption.copyWith(color: t.muted),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Text(
            '${stats.totalReviewSessions} · '
            '${formatDurationShort(l10n, stats.totalReviewFocus)}',
            style: type.label.copyWith(
              color: t.muted,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s5),
      _WeekChart(
        week: stats.week,
        record: stats.bestDay?.focus ?? Duration.zero,
        today: today,
      ),
      const SizedBox(height: AppSpacing.s5),
      Container(height: AppSpacing.hairline, color: t.hairline),
      const SizedBox(height: AppSpacing.s3),
    ];

    final Widget days = async.when(
      data: (ActivityStats value) => value.isEmpty
          ? const SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyHistory(),
            )
          : SliverPadding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s6),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) =>
                      _DayRow(summary: value.days[index], today: today),
                  childCount: value.days.length,
                ),
              ),
            ),
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: _EmptyHistory(),
      ),
      error: (Object error, StackTrace stack) => const SliverFillRemaining(
        hasScrollBody: false,
        child: _EmptyHistory(),
      ),
    );

    return CustomScrollView(
      key: const ValueKey<String>('activity-screen'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screen,
            AppSpacing.s2,
            AppSpacing.screen,
            0,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate(header),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            0,
          ),
          sliver: days,
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.value, required this.label});

  /// A number counts up; anything else (a duration, a dash) is printed as is.
  final Object value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (value is int)
            _CountUp(
              value: value as int,
              style: type.title.copyWith(
                fontSize: 22,
                color: t.ink,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            )
          else
            Text(
              value.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.title.copyWith(
                fontSize: 22,
                color: t.ink,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.caption.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _CellDivider extends StatelessWidget {
  const _CellDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.hairline,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
      color: context.tokens.hairline,
    );
  }
}

/// Seven bars, one dashed line at the record.
class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.week,
    required this.record,
    required this.today,
  });

  final List<DaySummary> week;
  final Duration record;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 84,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: context.motion(const Duration(milliseconds: 700)),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double grow, Widget? child) {
              return CustomPaint(
                painter: _WeekPainter(
                  values: <int>[
                    for (final DaySummary day in week) day.focus.inMinutes,
                  ],
                  record: record.inMinutes,
                  barColor: t.tickOff,
                  todayColor: t.accent,
                  recordColor: t.muted.withValues(alpha: 0.55),
                  flip: rtl,
                  grow: grow,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Row(
          children: <Widget>[
            for (int i = 0; i < week.length; i++)
              Expanded(
                child: Text(
                  DateFormat('d', locale).format(week[i].day),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: type.caption.copyWith(
                    color: i == week.length - 1 ? t.ink : t.muted,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WeekPainter extends CustomPainter {
  const _WeekPainter({
    required this.values,
    required this.record,
    required this.barColor,
    required this.todayColor,
    required this.recordColor,
    required this.flip,
    required this.grow,
  });

  final List<int> values;
  final int record;
  final Color barColor;
  final Color todayColor;
  final Color recordColor;
  final bool flip;

  /// 0 draws nothing, 1 draws every bar; each bar starts a beat after the last.
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const double gap = 6;
    final double slot = (size.width - gap * (values.length - 1)) / values.length;
    int tallest = 0;
    for (final int value in values) {
      if (value > tallest) tallest = value;
    }
    final int peak = math.max(1, math.max(tallest, record));

    final Paint bar = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < values.length; i++) {
      final int index = flip ? values.length - 1 - i : i;
      final bool isToday = index == values.length - 1;
      final double ratio = values[index] / peak;
      final double shown =
          ((grow - index * 0.05) / 0.7).clamp(0.0, 1.0).toDouble();
      final double height = values[index] == 0
          ? 1.5 * shown
          : (ratio * size.height * shown);

      bar.color = isToday && values[index] > 0 ? todayColor : barColor;

      final double left = i * (slot + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - height, slot, height),
          const Radius.circular(2),
        ),
        bar,
      );
    }

    if (record <= 0) return;

    final double y = size.height - (record / peak) * size.height;
    final Paint dash = Paint()
      ..color = recordColor
      ..strokeWidth = 1;

    double x = 0;
    while (x < size.width) {
      final double end = math.min(x + 5, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), dash);
      x += 9;
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) {
    return old.record != record ||
        old.flip != flip ||
        old.grow != grow ||
        old.barColor != barColor ||
        old.todayColor != todayColor ||
        old.recordColor != recordColor ||
        !_sameValues(old.values, values);
  }

  bool _sameValues(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.summary, required this.today});

  final DaySummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.hairline, width: t.borderWidth),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(_dayLabel(context, summary.day, today), style: type.body),
                const SizedBox(height: 2),
                Text(
                  summary.reviewSessions > 0
                      ? '${l10n.sessionsCount(summary.sessions)} · '
                          '${l10n.reviewSessionsCount(summary.reviewSessions)}'
                      : l10n.sessionsCount(summary.sessions),
                  style: type.caption.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          Text(
            formatDurationShort(l10n, summary.focus),
            style: type.label.copyWith(
              color: t.muted,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Today", "Yesterday", then a locale-aware date.
String _dayLabel(BuildContext context, DateTime day, DateTime today) {
  final AppLocalizations l10n = context.l10n;
  final int diff = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(day.year, day.month, day.day))
      .inDays;

  if (diff == 0) return l10n.today;
  if (diff == 1) return l10n.yesterday;

  final String locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat('EEE d MMM', locale).format(day);
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(AppIconType.activity, size: 26, color: t.tickOff),
            const SizedBox(height: AppSpacing.s3),
            Text(l10n.nothingLogged, style: type.body.copyWith(color: t.muted)),
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.completedSessionsHere,
              textAlign: TextAlign.center,
              style: type.caption.copyWith(color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// A number that counts up from zero on first build.
class _CountUp extends StatelessWidget {
  const _CountUp({required this.value, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: context.motion(const Duration(milliseconds: 700)),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double v, Widget? child) {
        return Text(
          '${v.round()}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.ltr,
          style: style,
        );
      },
    );
  }
}
