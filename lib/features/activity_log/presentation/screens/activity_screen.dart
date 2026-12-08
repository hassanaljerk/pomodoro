import 'dart:ui' show TextDirection;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_panel.dart';
import 'package:pomodoro/features/activity_log/application/activity_controller.dart';
import 'package:pomodoro/features/activity_log/domain/activity_stats.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The activity tab: today's numbers on top, the day-by-day log underneath.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ActivityStats> async = ref.watch(activityProvider);
    final ActivityStats stats = async.value ?? ActivityStats.empty;
    final DateTime today = ref.watch(clockProvider)();
    final AppLocalizations l10n = context.l10n;

    return Padding(
      key: const ValueKey<String>('activity-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        AppSpacing.x2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.activity, style: AppTextStyles.overline),
          const SizedBox(height: AppSpacing.x2),
          Text(l10n.yourFocusHistory, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.x3),
          GlassPanel(
            child: Row(
              children: <Widget>[
                _Stat(value: '${stats.todaySessions}', label: l10n.today),
                const _StatDivider(),
                _Stat(
                  value: formatDurationShort(l10n, stats.todayFocus),
                  label: l10n.focus,
                ),
                const _StatDivider(),
                _Stat(value: '${stats.totalSessions}', label: l10n.allTime),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          Expanded(
            child: async.when(
              data: (ActivityStats value) => value.isEmpty
                  ? const _EmptyHistory()
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                      itemCount: value.days.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const _DayDivider(),
                      itemBuilder: (BuildContext context, int index) =>
                          _DayRow(summary: value.days[index], today: today),
                    ),
              loading: () => const _EmptyHistory(),
              error: (Object error, StackTrace stack) => const _EmptyHistory(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.summary, required this.today});

  final DaySummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(_dayLabel(context, summary.day, today), style: AppTextStyles.body),
                const SizedBox(height: 2),
                Text(
                  l10n.sessionsCount(summary.sessions),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Text(
            formatDurationShort(l10n, summary.focus),
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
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

class _DayDivider extends StatelessWidget {
  const _DayDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.hairline,
      color: AppColors.border,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.title.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w300,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.half),
          Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.hairline,
      height: 36,
      color: AppColors.border,
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AppIcon(
            AppIconType.activity,
            size: 26,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            l10n.nothingLogged,
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.half),
          Text(
            l10n.completedSessionsHere,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
