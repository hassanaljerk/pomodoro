import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:pomodoro/core/constants/app_constants.dart';

/// Home screen for the scaffolding milestone.
///
/// Visual direction follows `docs/design.md`: a quiet field, one numeral that
/// carries the weight, and four ticks showing where you are in the cycle.
/// The controls and the live countdown arrive with the timer logic (Tasks 4–9).
class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _CycleTicks(
                  completed: 0,
                  total: AppConstants.defaultSessionsBeforeLongBreak,
                ),
                const SizedBox(height: 28),
                Text(
                  _format(AppConstants.defaultFocusDuration),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 96,
                    fontWeight: FontWeight.w300,
                    height: 1,
                    color: scheme.onSurface,
                    // Tabular figures keep the digits from shifting as time runs.
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Focus',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Timer controls arrive with the timer logic.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// `mm:ss` — Phase 1 sessions never exceed an hour.
  static String _format(Duration duration) {
    final int totalSeconds = duration.inSeconds;
    final String minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final String seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Four dots: filled as focus sessions complete, because the cycle really is a
/// sequence of four. Decorative numbering would not survive the same test.
class _CycleTicks extends StatelessWidget {
  const _CycleTicks({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(total, (int index) {
        final bool isDone = index < completed;
        return Container(
          width: 7,
          height: 7,
          margin: EdgeInsets.only(right: index == total - 1 ? 0 : 10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? scheme.secondary : Colors.transparent,
            border: Border.all(
              color: isDone ? scheme.secondary : scheme.outline,
              width: 1,
            ),
          ),
        );
      }),
    );
  }
}
