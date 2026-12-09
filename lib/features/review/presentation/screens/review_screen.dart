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
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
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
    final AppType type = context.type;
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
        Row(
          children: <Widget>[
            Text(l10n.review, style: type.overline),
            const Spacer(),
            if (due.isNotEmpty)
              Text(
                '${due.length}',
                style: type.caption.copyWith(color: t.warning),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        SegmentedControl<_ReviewTab>(
          values: const <_ReviewTab>[
            _ReviewTab.due,
            _ReviewTab.upcoming,
            _ReviewTab.mastered,
          ],
          labels: <String>[l10n.dueToday, l10n.upcoming, l10n.mastered],
          selected: _tab,
          onChanged: (_ReviewTab tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: AppSpacing.s4),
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
            _ReviewRow(
              entry: entry,
              now: now,
              onStart: () => unawaited(_start(context, ref, entry)),
            ),
        if (timelineEntry != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s6),
          _Timeline(entry: timelineEntry, now: now),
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
      backgroundColor: context.tokens.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.tokens.radius),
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
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppType type = context.type;
    final AppTokens t = context.tokens;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.hairline, width: t.borderWidth),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.title.copyWith(fontSize: 17),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  '${l10n.reviewStageOf(entry.stage)} · '
                  '${_dueLabel(context, entry, now)}',
                  style: type.caption.copyWith(
                    color: entry.overdue ? t.warning : t.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.s1),
                Text(
                  '${entry.suggestedMinutes} ${l10n.minutesShort}'
                  '${entry.estimated ? ' · ${l10n.estimatedDuration}' : ''}',
                  style: type.caption.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          _MiniButton(label: l10n.startReview, onTap: onStart),
        ],
      ),
    );
  }
}

/// The review timeline: completion, the five intervals, then mastery.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.entry, required this.now});

  final ReviewEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppType type = context.type;
    final AppTokens t = context.tokens;
    final int completed = entry.review.completedCount;
    final bool mastered = entry.mastered;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.hairline, width: t.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.reviewTimeline, style: type.label),
          const SizedBox(height: AppSpacing.s3),
          _TimelineLine(
            label: l10n.taskCompleted,
            detail: _date(context, entry.review.createdAt),
            state: _StepState.done,
          ),
          for (int stage = 1; stage <= ReviewSchedule.stageCount; stage++)
            _TimelineLine(
              label: l10n.reviewDay(ReviewSchedule.daysForStage(stage)),
              detail: _stageDetail(context, stage),
              state: stage <= completed
                  ? _StepState.done
                  : (stage == entry.stage && !mastered
                      ? _StepState.current
                      : _StepState.upcoming),
              last: false,
            ),
          _TimelineLine(
            label: l10n.mastered,
            detail: mastered ? l10n.done : '',
            state: mastered ? _StepState.done : _StepState.upcoming,
            last: true,
          ),
        ],
      ),
    );
  }

  String _stageDetail(BuildContext context, int stage) {
    final AppLocalizations l10n = context.l10n;
    if (stage <= entry.review.completedCount) return l10n.done;
    if (stage == entry.stage && entry.dueAt != null) {
      return _date(context, entry.dueAt!);
    }
    return '';
  }
}

enum _StepState { done, current, upcoming }

class _TimelineLine extends StatelessWidget {
  const _TimelineLine({
    required this.label,
    required this.detail,
    required this.state,
    this.last = false,
  });

  final String label;
  final String detail;
  final _StepState state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final bool done = state == _StepState.done;
    final bool current = state == _StepState.current;
    final Color color = done || current ? t.accent : t.tickOff;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 22,
          child: Column(
            children: <Widget>[
              Container(
                width: 12,
                height: 12,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? t.accent : const Color(0x00000000),
                  border: Border.all(
                    color: color,
                    width: current ? 2 : 1,
                  ),
                ),
                child: done
                    ? AppIcon(
                        AppIconType.check,
                        size: 8,
                        color: t.onAccent,
                        strokeWidth: 2,
                      )
                    : null,
              ),
              if (!last)
                Container(
                  width: 1,
                  height: 26,
                  color: done ? t.accent : t.hairline,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s3),
            child: Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.caption.copyWith(
                      color: current ? t.ink : t.muted,
                    ),
                  ),
                ),
                if (detail.isNotEmpty) ...<Widget>[
                  const SizedBox(width: AppSpacing.s2),
                  Flexible(
                    flex: 2,
                    child: Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: type.caption.copyWith(
                        color: current ? t.accent : t.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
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
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: Column(
        children: <Widget>[
          AppIcon(AppIconType.review, size: 26, color: t.tickOff),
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
