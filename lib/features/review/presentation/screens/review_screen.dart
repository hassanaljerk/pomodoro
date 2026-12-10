import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50; the
// bottom sheet itself is behaviour we are allowed to reuse.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/design/focusflow.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/review/domain/review_schedule.dart';
import 'package:pomodoro/features/shell/application/shell_providers.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/l10n/l10n.dart';

enum _ReviewTab { due, upcoming, mastered }

/// The review tab: what is due, what is coming, and what is mastered.
///
/// A review is always the original task plus a schedule; this screen never
/// creates a second task. Starting one hands a review phase to the existing
/// timer, which is what records it in History and advances the stage.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  _ReviewTab _tab = _ReviewTab.due;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ReviewEntry>> async = ref.watch(reviewsProvider);
    final List<ReviewEntry> all = async.value ?? const <ReviewEntry>[];
    final DateTime now = ref.watch(clockProvider)();
    final AppLocalizations l10n = context.l10n;
    final AppTokens t = context.tokens;

    final List<ReviewEntry> due =
        all.where((ReviewEntry e) => !e.mastered && e.dueToday).toList();
    final List<ReviewEntry> upcoming =
        all.where((ReviewEntry e) => !e.mastered && !e.dueToday).toList();
    final List<ReviewEntry> mastered =
        all.where((ReviewEntry e) => e.mastered).toList();

    final List<ReviewEntry> visible = switch (_tab) {
      _ReviewTab.due => due,
      _ReviewTab.upcoming => upcoming,
      _ReviewTab.mastered => mastered,
    };

    final ReviewEntry? timelineEntry = due.isNotEmpty
        ? due.first
        : (upcoming.isNotEmpty ? upcoming.first : null);

    return ListView(
      key: const ValueKey<String>('review-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.s2,
        AppSpacing.screen,
        AppSpacing.s8,
      ),
      children: <Widget>[
        FfHeader(
          title: l10n.review,
          actions: <Widget>[
            if (due.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: FfBadge(count: '${due.length}'),
              ),
          ],
        ),
        SegmentedControl<_ReviewTab>(
          values: const <_ReviewTab>[
            _ReviewTab.due,
            _ReviewTab.upcoming,
            _ReviewTab.mastered,
          ],
          labels: <String>[l10n.dueToday, l10n.upcoming, l10n.mastered],
          badges: <String?>[
            due.isEmpty ? null : '${due.length}',
            null,
            null,
          ],
          selected: _tab,
          onChanged: (_ReviewTab tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: 14),
        if (async.isLoading)
          const _ReviewLoading()
        else if (all.isEmpty)
          _ReviewEmpty(message: l10n.reviewEmpty)
        else if (visible.isEmpty)
          _ReviewEmpty(
            message: switch (_tab) {
              _ReviewTab.due => l10n.noReviewsDue,
              _ReviewTab.upcoming => l10n.noUpcomingReviews,
              _ReviewTab.mastered => l10n.noMasteredTasks,
            },
          )
        else
          for (final ReviewEntry entry in visible)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: _ReviewRow(
                entry: entry,
                now: now,
                onStart: () => unawaited(_start(context, ref, entry)),
              ),
            ),
        if (timelineEntry != null) ...<Widget>[
          const SizedBox(height: 4),
          _ScheduleCard(entry: timelineEntry),
          const SizedBox(height: 12),
          _SmartTimerCard(entry: timelineEntry),
        ],
      ],
    );
  }

  /// Opens the duration sheet, then hands the chosen length to the timer.
  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    ReviewEntry entry,
  ) async {
    final int? minutes = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: context.tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      builder: (BuildContext sheetContext) => _ReviewSheet(entry: entry),
    );

    if (minutes == null || !context.mounted) return;

    ref.read(timerProvider.notifier).startReview(
          taskId: entry.review.taskId,
          stage: entry.stage,
          minutes: minutes,
        );
    ref.read(selectedTabProvider.notifier).select(0);
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.entry,
    required this.now,
    required this.onStart,
  });

  final ReviewEntry entry;
  final DateTime now;
  final VoidCallback onStart;

  @override
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppTokens t = context.tokens;

    final bool overdue = entry.overdue && !entry.mastered;
    final bool mastered = entry.mastered;
    final Color tagColor = mastered
        ? Ff.green
        : (overdue ? Ff.orange : (entry.dueToday ? t.accent : t.accent));
    final String tag = mastered
        ? l10n.mastered
        : (overdue ? l10n.reviewOverdue : (entry.dueToday ? l10n.dueToday : l10n.upcoming));

    return FfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(child: FfPill(label: tag, color: tagColor)),
              const Spacer(),
              AppIcon(AppIconType.clock, size: 14, color: t.muted),
              const SizedBox(width: 4),
              Text(
                '${entry.suggestedMinutes} ${l10n.minutesShort}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: t.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.task.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: t.fontHeading,
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: t.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.reviewStageOf(entry.stage)} · '
            '${_dueLabel(context, entry, now)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: overdue ? Ff.orange : t.muted,
            ),
          ),
          const SizedBox(height: 12),
          if (mastered)
            Text(
              l10n.masteredBody,
              style: TextStyle(fontSize: 12.5, color: t.muted),
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.reviewMinutesFrom(entry.originalMinutes),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: t.muted),
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  onTap: onStart,
                  scale: 0.95,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: <Color>[t.accent, t.accentAlt],
                      ),
                      boxShadow: t.ffShadowSoft,
                    ),
                    child: Text(
                      l10n.startReview,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: t.onAccent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
/// the completed stages filled and the current one ringed.
class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.entry});

  final ReviewEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppTokens t = context.tokens;
    final int completed = entry.review.completedCount;
    final Color track = t.accentAlt.withValues(alpha: 0.25);

    return FfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppIcon(AppIconType.review, size: 18, color: t.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reviewTimeline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: t.fontHeading,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: t.ink,
                  ),
                ),
              ),
              Text(
                '$completed/${ReviewSchedule.stageCount}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 1; i <= ReviewSchedule.stageCount; i++)
                Expanded(
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 20,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Positioned(
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 2,
                                color: i <= completed ? t.accent : track,
                              ),
                            ),
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i <= completed ? t.accent : t.surface,
                                border: Border.all(
                                  color: i <= completed
                                      ? t.accent
                                      : (i == entry.stage && !entry.mastered
                                          ? t.accent
                                          : track),
                                  width: 2,
                                ),
                              ),
                              child: i <= completed
                                  ? Center(
                                      child: AppIcon(
                                        AppIconType.check,
                                        size: 11,
                                        color: t.onAccent,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.reviewDay(ReviewSchedule.daysForStage(i)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: i == entry.stage
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i <= completed ? t.accent : t.muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              entry.mastered
                  ? l10n.masteredBody
                  : '${l10n.nextReview}: '
                      '${entry.dueAt == null ? '—' : _date(context, entry.dueAt!)}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the suggested review length means, in FocusFlow's lavender box.
class _SmartTimerCard extends StatelessWidget {
  const _SmartTimerCard({required this.entry});

  final ReviewEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppTokens t = context.tokens;

    return FfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const AppIcon(AppIconType.bolt, size: 20, color: Ff.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reviewDuration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: t.fontHeading,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: t.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.softFill,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l10n.reviewMinutesFrom(entry.originalMinutes),
              style: TextStyle(fontSize: 13, height: 1.35, color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}


class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.entry});

  final ReviewEntry entry;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late int _minutes = widget.entry.suggestedMinutes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppType type = context.type;
    final AppTokens t = context.tokens;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.entry.task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.title,
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.reviewStageOf(widget.entry.stage),
              style: type.caption.copyWith(color: t.muted),
            ),
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: <Widget>[
                Expanded(child: Text(l10n.reviewDuration, style: type.body)),
                const SizedBox(width: AppSpacing.s2),
                StepperControl(
                  value: _minutes,
                  suffix: l10n.minutesShort,
                  min: 5,
                  max: 90,
                  onChanged: (int value) => setState(() => _minutes = value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              widget.entry.originalMinutes == null
                  ? l10n.estimatedDuration
                  : l10n.reviewMinutesFrom(widget.entry.originalMinutes!),
              style: type.caption.copyWith(color: t.muted),
            ),
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.startReview,
              icon: AppIconType.play,
              onTap: () => Navigator.of(context).pop(_minutes),
            ),
            const SizedBox(height: AppSpacing.s2),
            _TextAction(
              label: l10n.cancel,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t.accent,
          borderRadius: BorderRadius.circular(t.radius),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: type.caption.copyWith(
            color: t.onAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: Center(
          child: Text(
            label,
            style: context.type.caption.copyWith(color: context.tokens.muted),
          ),
        ),
      ),
    );
  }
}

class _ReviewEmpty extends StatelessWidget {
  const _ReviewEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      child: Column(
        children: <Widget>[
          SizedBox(
            width: 92,
            height: 92,
            child: CustomPaint(
              painter: CalendarClockPainter(
                accent: t.accent,
                accentAlt: t.accentAlt,
                soft: t.softFill,
                surface: t.surface,
                ink: t.ink,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            message,
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _ReviewLoading extends StatelessWidget {
  const _ReviewLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: Center(child: SizedBox.shrink()),
    );
  }
}

String _dueLabel(BuildContext context, ReviewEntry entry, DateTime now) {
  final AppLocalizations l10n = context.l10n;
  if (entry.overdue) return l10n.reviewOverdue;
  if (entry.dueToday) return l10n.dueToday;
  final DateTime? due = entry.dueAt;
  if (due == null) return l10n.done;
  return _date(context, due);
}

String _date(BuildContext context, DateTime value) {
  return MaterialLocalizations.of(context).formatMediumDate(value);
}
