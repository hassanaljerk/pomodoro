import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/design/focusflow.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/review/application/review_controller.dart';
import 'package:pomodoro/features/shell/application/shell_providers.dart';
import 'package:pomodoro/features/tasks/application/tasks_controller.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// Which slice of the list is on screen.
enum _TaskTab { today, week, overdue }

/// The tasks tab.
///
/// Three slices, hairline rows, and an add form that only takes the room it
/// needs: a single line until you tap it, then the day, the time and the length
/// appear in place. Nothing is a card.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  _TaskTab _tab = _TaskTab.today;
  bool _adding = false;

  /// Play: focus on this task at its own length, then jump to the dial.
  Future<void> _start(TaskItem task) async {
    final int? id = task.id;
    if (id == null) return;

    final TimerController timer = ref.read(timerProvider.notifier);
    await timer.startTask(id, task.durationMinutes);
    if (!mounted) return;
    ref.read(selectedTabProvider.notifier).select(0);
    timer.start();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TaskItem>> async = ref.watch(tasksProvider);
    final List<TaskItem> tasks = async.value ?? const <TaskItem>[];
    final DateTime now = ref.watch(clockProvider)();
    final AppLocalizations l10n = context.l10n;
    final AppType type = context.type;
    final AppTokens t = context.tokens;
    final int open = tasks.where((TaskItem task) => !task.completed).length;

    return Padding(
      key: const ValueKey<String>('tasks-screen'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.s2,
        AppSpacing.screen,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FfHeader(
            title: l10n.tasks,
            actions: <Widget>[
              if (open > 0)
                Text(
                  l10n.openTasks(open),
                  style: type.caption.copyWith(color: t.muted),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          SegmentedControl<_TaskTab>(
            values: const <_TaskTab>[
              _TaskTab.today,
              _TaskTab.week,
              _TaskTab.overdue,
            ],
            labels: <String>[l10n.today, l10n.week, l10n.overdue],
            selected: _tab,
            onChanged: (_TaskTab tab) => setState(() => _tab = tab),
          ),
          const SizedBox(height: AppSpacing.s3),
          _AddBar(
            expanded: _adding,
            onToggle: () => setState(() => _adding = !_adding),
            onAdd: (String title, DateTime? day, int duration) {
              unawaited(
                ref.read(tasksProvider.notifier).add(
                      title,
                      scheduledAt: day,
                      durationMinutes: duration,
                    ),
              );
              setState(() => _adding = false);
            },
          ),
          const SizedBox(height: AppSpacing.s1),
          if (_tab == _TaskTab.today) ...<Widget>[
            _ReviewDueStrip(
              onStart: (ReviewEntry entry) {
                ref.read(timerProvider.notifier).startReview(
                      taskId: entry.review.taskId,
                      stage: entry.stage,
                      minutes: entry.suggestedMinutes,
                    );
                ref.read(selectedTabProvider.notifier).select(0);
              },
            ),
            const SizedBox(height: AppSpacing.s1),
          ],
          Expanded(
            child: async.when(
              data: (List<TaskItem> rows) => _TaskList(
                rows: _filter(rows, now),
                tab: _tab,
                onStart: (TaskItem task) => unawaited(_start(task)),
                onToggle: (TaskItem task) => unawaited(
                  ref.read(tasksProvider.notifier).toggle(task),
                ),
                onRemove: (TaskItem task) => unawaited(
                  ref.read(tasksProvider.notifier).remove(task),
                ),
                onRename: (TaskItem task) => _rename(task),
                onMoveToToday: (TaskItem task) => unawaited(
                  ref
                      .read(tasksProvider.notifier)
                      .moveToDay(task, _dayStart(now)),
                ),
                allEmpty: rows.isEmpty,
              ),
              loading: () => const _Loading(),
              error: (Object error, StackTrace stack) => _LoadError(
                onRetry: () => ref.invalidate(tasksProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TaskItem> _filter(List<TaskItem> rows, DateTime now) {
    final DateTime today = _dayStart(now);
    final DateTime tomorrow = today.add(const Duration(days: 1));
    final DateTime weekEnd = today.add(const Duration(days: 8));

    final List<TaskItem> picked = switch (_tab) {
      // Unscheduled work is "someday" — it belongs with today, not nowhere.
      _TaskTab.today => rows
          .where((TaskItem task) =>
              task.scheduledAt == null || _sameDay(task.scheduledAt!, today))
          .toList(),
      _TaskTab.week => rows
          .where((TaskItem task) =>
              task.scheduledAt != null &&
              !task.scheduledAt!.isBefore(tomorrow) &&
              task.scheduledAt!.isBefore(weekEnd))
          .toList(),
      _TaskTab.overdue => rows
          .where((TaskItem task) =>
              !task.completed &&
              task.scheduledAt != null &&
              task.scheduledAt!.isBefore(today))
          .toList(),
    };

    picked.sort((TaskItem a, TaskItem b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      final DateTime? sa = a.scheduledAt;
      final DateTime? sb = b.scheduledAt;
      if (sa != null && sb != null && sa != sb) return sa.compareTo(sb);
      if (sa == null && sb != null) return 1;
      if (sa != null && sb == null) return -1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return picked;
  }

  Future<void> _rename(TaskItem task) async {
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => _RenameDialog(initial: task.title),
    );

    if (title == null) return;
    unawaited(ref.read(tasksProvider.notifier).rename(task, title));
  }
}

DateTime _dayStart(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The add affordance: one hairline line that grows into a small form.
class _AddBar extends StatefulWidget {
  const _AddBar({
    required this.expanded,
    required this.onToggle,
    required this.onAdd,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final void Function(String title, DateTime? day, int duration) onAdd;

  @override
  State<_AddBar> createState() => _AddBarState();
}

class _AddBarState extends State<_AddBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  _TaskTab _day = _TaskTab.today;
  int _timeIndex = 0;
  int _duration = 25;

  static const List<int> _durations = <int>[15, 25, 45, 60, 90];
  static const List<int> _timeSlots = <int>[
    8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, //
  ];

  @override
  void didUpdateWidget(_AddBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded && !oldWidget.expanded) {
      _focus.requestFocus();
    } else if (!widget.expanded && oldWidget.expanded) {
      _focus.unfocus();
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final String title = _controller.text.trim();
    if (title.isEmpty) return;
    widget.onAdd(title, _scheduledAt(), _duration);
    _controller.clear();
  }

  /// Today at the chosen hour, tomorrow at it, or nothing at all.
  DateTime? _scheduledAt() {
    if (_day == _TaskTab.overdue) return null;
    final DateTime now = DateTime.now();
    final int hour = _timeSlots[_timeIndex];
    return DateTime(now.year, now.month, now.day + (_day == _TaskTab.week ? 1 : 0))
        .add(Duration(hours: hour));
  }

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return AnimatedSize(
      duration: AppMotion.base,
      curve: AppMotion.ease,
      alignment: AlignmentDirectional.topStart,
      child: FfCard(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                FfCircleIcon(
                  icon:
                      widget.expanded ? AppIconType.close : AppIconType.plus,
                  filled: !widget.expanded,
                  margin: EdgeInsets.zero,
                  onTap: widget.onToggle,
                  label: widget.expanded ? l10n.cancel : l10n.addTask,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Pressable(
                    onTap: widget.expanded ? null : widget.onToggle,
                    child: Text(
                      l10n.addTask,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: t.fontBody,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: widget.expanded ? t.ink : t.muted,
                      ),
                    ),
                  ),
                ),
                if (widget.expanded)
                  Pressable(
                    key: const ValueKey<String>('add-task-submit'),
                    onTap: _submit,
                    scale: 0.9,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: <Color>[t.accent, t.accentAlt],
                        ),
                        boxShadow: t.ffShadowSoft,
                      ),
                      child: Center(
                        child: AppIcon(
                          AppIconType.send,
                          size: 20,
                          color: t.onAccent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (widget.expanded) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: t.softFill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  autofocus: true,
                  style: type.body.copyWith(color: t.ink),
                  cursorColor: t.accent,
                  cursorWidth: 1.6,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (String _) => _submit(),
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  decoration: InputDecoration.collapsed(
                    hintText: l10n.taskTitle,
                    hintStyle: type.body.copyWith(color: t.muted),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SegmentedControl<_TaskTab>(
                values: const <_TaskTab>[
                  _TaskTab.today,
                  _TaskTab.week,
                  _TaskTab.overdue,
                ],
                labels: <String>[l10n.today, l10n.tomorrow, l10n.someday],
                selected: _day,
                onChanged: (_TaskTab day) => setState(() => _day = day),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  _CycleChip(
                    label: _day == _TaskTab.overdue
                        ? l10n.startTime
                        : _timeLabel(context),
                    enabled: _day != _TaskTab.overdue,
                    onTap: () => setState(
                      () =>
                          _timeIndex = (_timeIndex + 1) % _timeSlots.length,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  _CycleChip(
                    label: '$_duration ${l10n.minutesShort}',
                    onTap: () => setState(() {
                      final int next = _durations.indexOf(_duration) + 1;
                      _duration = _durations[next % _durations.length];
                    }),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  String _timeLabel(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime slot =
        DateTime(now.year, now.month, now.day).add(Duration(hours: _timeSlots[_timeIndex]));
    return DateFormat.Hm(Localizations.localeOf(context).toLanguageTag())
        .format(slot);
  }
}

/// A hairline pill that cycles its value on tap.
class _CycleChip extends StatelessWidget {
  const _CycleChip({
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: enabled ? onTap : null,
        scale: 0.96,
        child: Container(
          height: 40,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: enabled ? t.softFill : t.surface,
            border: enabled
                ? null
                : Border.all(color: t.hairline, width: t.borderWidth),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: type.caption.copyWith(
                  color: enabled ? t.ink : t.muted,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              AppIcon(
                AppIconType.chevronDown,
                size: 12,
                color: enabled ? t.accent : t.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Due reviews, shown inside Today's Tasks without becoming a second task.
///
/// The row is a view of the original task plus its schedule; completing the
/// review removes the row and reschedules the next stage.
class _ReviewDueStrip extends ConsumerWidget {
  const _ReviewDueStrip({required this.onStart});

  final ValueChanged<ReviewEntry> onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ReviewEntry> all =
        ref.watch(reviewsProvider).value ?? const <ReviewEntry>[];
    final List<ReviewEntry> due = all
        .where((ReviewEntry entry) => !entry.mastered && entry.dueToday)
        .toList();
    if (due.isEmpty) return const SizedBox.shrink();

    final AppLocalizations l10n = context.l10n;
    final AppTokens t = context.tokens;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: FfCard(
        color: t.softFill,
        shadow: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppIcon(AppIconType.review, size: 16, color: t.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.reviewsDue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: t.accent,
                    ),
                  ),
                ),
                FfBadge(count: '${due.length}'),
              ],
            ),
            const SizedBox(height: 6),
            for (final ReviewEntry entry in due.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            entry.task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: t.fontBody,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: t.ink,
                            ),
                          ),
                          Text(
                            '${l10n.reviewStageOf(entry.stage)} · '
                            '${entry.overdue ? l10n.reviewOverdue : l10n.dueToday}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: entry.overdue ? Ff.orange : t.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Pressable(
                      onTap: () => onStart(entry),
                      scale: 0.95,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            colors: <Color>[t.accent, t.accentAlt],
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AppIcon(
                              AppIconType.play,
                              size: 12,
                              color: t.onAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.startReview,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: t.onAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.rows,
    required this.tab,
    required this.onStart,
    required this.onToggle,
    required this.onRemove,
    required this.onRename,
    required this.onMoveToToday,
    required this.allEmpty,
  });

  final List<TaskItem> rows;
  final _TaskTab tab;
  final ValueChanged<TaskItem> onStart;
  final ValueChanged<TaskItem> onToggle;
  final ValueChanged<TaskItem> onRemove;
  final ValueChanged<TaskItem> onRename;
  final ValueChanged<TaskItem> onMoveToToday;
  final bool allEmpty;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return _Empty(
        title: switch (tab) {
          _TaskTab.today => allEmpty
              ? context.l10n.noTasksYet
              : context.l10n.noTasksHere,
          _TaskTab.week => context.l10n.noTasksHere,
          _TaskTab.overdue => context.l10n.noOverdueTasks,
        },
        hint: switch (tab) {
          _TaskTab.today => context.l10n.addOneAbove,
          _TaskTab.week => context.l10n.addOneAbove,
          _TaskTab.overdue => null,
        },
      );
    }

    final AppTokens t = context.tokens;
    final List<Widget> children = <Widget>[];
    final List<TaskItem> bucket = <TaskItem>[];
    DateTime? lastDay;

    void flush() {
      if (bucket.isEmpty) return;
      final List<TaskItem> group = List<TaskItem>.of(bucket);
      bucket.clear();
      children.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 12),
          child: FfCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < group.length; i++) ...<Widget>[
                  _Stagger(
                    index: children.length + i,
                    child: _TaskRow(
                      key: ValueKey<String>(
                        'task-${group[i].id ?? group[i].title}',
                      ),
                      task: group[i],
                      showDate: tab == _TaskTab.overdue,
                      onStart: () => onStart(group[i]),
                      onToggle: () => onToggle(group[i]),
                      onRemove: () => onRemove(group[i]),
                      onRename: () => onRename(group[i]),
                      onMoveToToday: () => onMoveToToday(group[i]),
                    ),
                  ),
                  if (i != group.length - 1)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 54),
                      child: Container(height: 1, color: t.softFill),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    for (final TaskItem task in rows) {
      if (tab == _TaskTab.week) {
        final DateTime day = _dayStart(task.scheduledAt ?? task.createdAt);
        if (lastDay == null || !_sameDay(lastDay, day)) {
          flush();
          children.add(_DayHeader(day: day));
          lastDay = day;
        }
      }
      bucket.add(task);
    }
    flush();

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s6),
      children: children,
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateTime now = DateTime.now();

    final String label = _sameDay(day, now.add(const Duration(days: 1)))
        ? context.l10n.tomorrow
        : DateFormat('EEEE d MMM', locale).format(day);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        0,
        AppSpacing.s4,
        0,
        AppSpacing.s1,
      ),
      child: Text(label, style: type.overline.copyWith(color: t.muted)),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    super.key,
    required this.task,
    required this.showDate,
    required this.onStart,
    required this.onToggle,
    required this.onRemove,
    required this.onRename,
    required this.onMoveToToday,
  });

  final TaskItem task;
  final bool showDate;
  final VoidCallback onStart;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final VoidCallback onRename;
  final VoidCallback onMoveToToday;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).toLanguageTag();

    final List<String> meta = <String>[
      if (showDate && task.scheduledAt != null)
        DateFormat('d MMM', locale).format(task.scheduledAt!),
      if (task.scheduledAt != null)
        DateFormat.Hm(locale).format(task.scheduledAt!),
      '${task.durationMinutes} ${l10n.minutesShort}',
      if (task.pomodoroCount > 0) '×${task.pomodoroCount}',
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
      child: Row(
        children: <Widget>[
          Pressable(
            onTap: onToggle,
            scale: 0.9,
            child: Semantics(
              button: true,
              toggled: task.completed,
              label: task.title,
              child: FfCheckDot(on: task.completed),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Pressable(
              onTap: onRename,
              scale: 0.99,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The strike fades in through the decoration colour; a plain
                  // Text would swap it on in one frame.
                  AnimatedDefaultTextStyle(
                    duration: context.motion(AppMotion.base),
                    curve: AppMotion.ease,
                    style: TextStyle(
                      fontFamily: t.fontBody,
                      fontSize: 16,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: task.completed ? t.muted : t.ink,
                      decoration: task.completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: task.completed
                          ? t.muted
                          : const Color(0x00000000),
                    ),
                    child: Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          meta.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: t.muted),
                        ),
                      ),
                      if (showDate) ...<Widget>[
                        const SizedBox(width: 8),
                        Pressable(
                          onTap: onMoveToToday,
                          child: Text(
                            l10n.moveToToday,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: t.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!task.completed)
            Pressable(
              onTap: onStart,
              scale: 0.9,
              child: Semantics(
                button: true,
                label: '${l10n.start} ${task.title}',
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.softFill,
                  ),
                  child: Center(
                    child: AppIcon(
                      AppIconType.play,
                      size: 14,
                      color: t.accent,
                    ),
                  ),
                ),
              ),
            ),
          Pressable(
            onTap: onRemove,
            scale: 0.85,
            child: Semantics(
              button: true,
              label: l10n.delete,
              child: SizedBox(
                width: 36,
                height: 48,
                child: Center(
                  child: AppIcon(AppIconType.close, size: 14, color: t.muted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A hairline square whose tick is drawn on, not swapped in.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        context.l10n.loading,
        style: context.type.caption.copyWith(color: context.tokens.muted),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            context.l10n.couldNotLoadTasks,
            style: type.body.copyWith(color: t.muted),
          ),
          const SizedBox(height: AppSpacing.s2),
          Pressable(
            onTap: onRetry,
            child: Text(
              context.l10n.tryAgain,
              style: type.label.copyWith(color: t.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(AppIconType.tasks, size: 26, color: t.tickOff),
            const SizedBox(height: AppSpacing.s3),
            Text(title, style: type.body.copyWith(color: t.muted)),
            if (hint != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s1),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: type.caption.copyWith(color: t.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Material's [AlertDialog] — barrier, focus trap, escape handling and the
/// keyboard inset come from the framework — dressed in the app's surface, radius
/// and type.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return AlertDialog(
      backgroundColor: t.surfaceRaised,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radius),
        side: BorderSide(color: t.hairline, width: t.borderWidth),
      ),
      titlePadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s5,
        AppSpacing.s4,
        AppSpacing.s5,
        0,
      ),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s5,
        AppSpacing.s3,
        AppSpacing.s5,
        0,
      ),
      actionsPadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s3,
        AppSpacing.s3,
        AppSpacing.s3,
        AppSpacing.s2,
      ),
      title: Text(l10n.renameTask, style: type.overline),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: type.body.copyWith(color: t.ink),
        cursorColor: t.accent,
        cursorWidth: 1.6,
        maxLines: 1,
        textInputAction: TextInputAction.done,
        onSubmitted: (String _) => _save(),
        decoration: InputDecoration(
          hintText: l10n.taskTitle,
          hintStyle: type.body.copyWith(color: t.muted),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(t.radius),
            borderSide: BorderSide(color: t.hairline, width: t.borderWidth),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(t.radius),
            borderSide: BorderSide(color: t.hairline, width: t.borderWidth),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(t.radius),
            borderSide: BorderSide(color: t.accent, width: t.borderWidth),
          ),
        ),
      ),
      actions: <Widget>[
        _DialogAction(
          label: l10n.cancel,
          onTap: () => Navigator.of(context).pop(),
        ),
        _DialogAction(label: l10n.save, onTap: _save, emphasized: true),
      ],
    );
  }
}

/// A dialog action in the app's type, so the dialog does not end up with
/// Material's all-caps text buttons.
class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    return Pressable(
      onTap: onTap,
      scale: 0.94,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        child: Text(
          label,
          style: type.label.copyWith(
            color: emphasized ? t.accent : t.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts a row in, each one a beat after the one above it.
///
/// The delay is an [Interval] on a single tween rather than a timer, so no
/// pending timer can outlive the widget.
class _Stagger extends StatelessWidget {
  const _Stagger({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final int step = index.clamp(0, 8);
    final int total = 260 + step * 60;
    final double delay = (step * 60) / total;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: context.motion(Duration(milliseconds: total)),
      curve: Interval(delay, 1, curve: Curves.easeOutCubic),
      builder: (BuildContext context, double t, Widget? child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
