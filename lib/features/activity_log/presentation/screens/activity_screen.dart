import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/glass_panel.dart';

/// The activity tab: today's numbers on top, history underneath.
///
/// The numbers are placeholders until the session log exists (Task 7); the
/// layout is already the final one.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          Text('Activity', style: AppTextStyles.overline),
          const SizedBox(height: AppSpacing.x2),
          Text('Your focus history', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.x3),
          GlassPanel(
            child: Row(
              children: const <Widget>[
                _Stat(value: '0', label: 'Sessions'),
                _StatDivider(),
                _Stat(value: '0m', label: 'Focus time'),
                _StatDivider(),
                _Stat(value: '0', label: 'Tasks'),
              ],
            ),
          ),
          const Spacer(),
          const _EmptyHistory(),
          const Spacer(flex: 2),
        ],
      ),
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
    return Column(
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
        Text(
          'Completed sessions show up here, grouped by day.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
