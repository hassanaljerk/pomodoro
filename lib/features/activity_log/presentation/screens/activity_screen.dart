import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_panel.dart';
import 'package:pomodoro/features/activity_log/application/activity_controller.dart';
import 'package:pomodoro/features/activity_log/domain/activity_stats.dart';

/// The activity tab: today's numbers on top, the day-by-day log underneath.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ActivityStats> async = ref.watch(activityProvider);
    final ActivityStats stats = async.value ?? ActivityStats.empty;
    final DateTime today = ref.watch(clockProvider)();

    return Padding(
      key: const ValueKey<String>('activity-screen'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.x2,
        AppSpacing.x3,
        AppSpacing.x2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Activity', style: AppTextStyles.overline),
          const SizedBox(height: AppSpacing.x2),
          const Text('Your focus history', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.x3),
          GlassPanel(
            child: Row(
              children: <Widget>[
                _Stat(value: '${stats.todaySessions}', label: 'Today'),
                const _StatDivider(),
                _Stat(
                  value: formatFocusDuration(stats.todayFocus),
                  label: 'Focus',
                ),
                const _StatDivider(),
                _Stat(value: '${stats.totalSessions}', label: 'All time'),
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
    final String sessions = summary.sessions == 1 ? '1 session' : '${summary.sessions} sessions';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(summary.label(today), style: AppTextStyles.body),
                const SizedBox(height: 2),
                Text(sessions, style: AppTextStyles.caption),
              ],
            ),
          ),
          Text(
            formatFocusDuration(summary.focus),
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider();

  @override
  Widget build(BuildContext context) {
    return const Container(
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
            style: AppTextStyles.title.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w300,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.half),
          Text(label, style: AppTextStyles.caption),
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
            'Nothing logged yet',
            style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.half),
          const Text(
            'Completed sessions show up here, grouped by day.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
