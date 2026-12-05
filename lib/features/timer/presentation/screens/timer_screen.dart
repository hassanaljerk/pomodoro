import 'package:flutter/material.dart';
import 'package:pomodoro/core/constants/app_constants.dart';

/// Home screen for the scaffolding milestone.
///
/// Intentionally dumb: the interactive timer (progress ring, start/pause/reset/
/// skip, task selector) is built in Tasks 4–9. Keeping the screen static now
/// lets the theme, constants and folder structure be reviewed on their own.
class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Chip(
                label: const Text('Focus'),
                backgroundColor: scheme.secondaryContainer,
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
                side: BorderSide.none,
              ),
              const SizedBox(height: 24),
              Text(
                _format(AppConstants.defaultFocusDuration),
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w300,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Scaffolding ready',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Timer, tasks and activity log arrive in the next tasks.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `mm:ss` — sessions never exceed an hour in Phase 1.
  static String _format(Duration duration) {
    final int totalSeconds = duration.inSeconds;
    final String minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final String seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
