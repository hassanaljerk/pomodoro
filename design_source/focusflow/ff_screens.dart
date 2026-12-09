import 'dart:async';
import 'package:flutter/material.dart';
import 'ff_theme.dart';
import 'ff_widgets.dart';

class TaskItem {
  String title;
  int minutes;
  String tag;
  bool done;
  TaskItem(this.title, this.minutes, {this.tag = 'Focus', this.done = false});
}

// ───────────────────────── Home ─────────────────────────
class HomeScreen extends StatefulWidget {
  final FF t;
  final String taskTitle;
  final String nextUp;
  const HomeScreen({super.key, required this.t, required this.taskTitle, required this.nextUp});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int total = 25 * 60;
  int left = total;
  Timer? _timer;
  bool get running => _timer != null;

  void _start() {
    if (running) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left <= 1) {
        _timer?.cancel();
        _timer = null;
        setState(() => left = total);
      } else {
        setState(() => left--);
      }
    });
    setState(() {});
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
    setState(() {});
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    setState(() => left = total);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock =>
      '${(left ~/ 60).toString().padLeft(2, '0')}:${(left % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(children: [
        Row(children: [
          Icon(Icons.menu_rounded, color: t.text),
          const Spacer(),
          Column(children: [
            Text('FocusFlow', style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700)),
            Text('Focus • Plan • Achieve', style: TextStyle(color: t.sub, fontSize: 11)),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: () => ffDarkMode.value = !ffDarkMode.value,
            child: Icon(Icons.settings_rounded, color: t.text),
          ),
        ]),
        const SizedBox(height: 26),
        SizedBox(
          width: 270,
          height: 270,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(
              size: const Size(270, 270),
              painter: RingPainter(
                progress: left / total,
                color: t.primaryLight,
                track: t.card2,
                stroke: 16,
              ),
            ),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_clock,
                  style: TextStyle(color: t.text, fontSize: 54, fontWeight: FontWeight.w700, letterSpacing: 1)),
              Text('Focus Time', style: TextStyle(color: t.sub, fontSize: 15)),
              const SizedBox(height: 6),
              Icon(Icons.bar_chart_rounded, color: t.primaryLight, size: 18),
            ]),
          ]),
        ),
        const SizedBox(height: 26),
        FCard(
          t: t,
          color: t.card2,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(6)),
              child: const Icon(Icons.view_column_rounded, size: 14, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.taskTitle, style: TextStyle(color: t.text, fontSize: 15))),
            Icon(Icons.chevron_right_rounded, color: t.text),
          ]),
        ),
        const SizedBox(height: 12),
        FButton(t: t, label: 'Start', icon: Icons.play_arrow_rounded, height: 52, onTap: _start),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: FButton(t: t, label: 'Pause', icon: Icons.pause_rounded, filled: false, onTap: _pause)),
          const SizedBox(width: 12),
          Expanded(child: FButton(t: t, label: 'Reset', icon: Icons.refresh_rounded, filled: false, onTap: _reset)),
        ]),
        const SizedBox(height: 14),
        FCard(
          t: t,
          child: Row(children: [
            Icon(Icons.bolt_rounded, color: t.gold, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Next Up', style: TextStyle(color: t.sub, fontSize: 12)),
                Text(widget.nextUp, style: TextStyle(color: t.text, fontSize: 14)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: t.text),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── Tasks ─────────────────────────
class TasksScreen extends StatefulWidget {
  final FF t;
  final List<TaskItem> tasks;
  final VoidCallback onChanged;
  const TasksScreen({super.key, required this.t, required this.tasks, required this.onChanged});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int tab = 0;
  final _ctrl = TextEditingController();

  void _add() {
    final v = _ctrl.text.trim();
    if (v.isEmpty) return;
    widget.tasks.add(TaskItem(v, 25));
    _ctrl.clear();
    widget.onChanged();
    setState(() {});
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final list = widget.tasks.where((e) => tab == 0 || (tab == 1 ? !e.done : e.done)).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FHeader(t: t, title: 'Tasks', actions: [
          RoundIcon(t: t, icon: Icons.search_rounded),
          RoundIcon(t: t, icon: Icons.add_rounded, filled: true),
        ]),
        const SizedBox(height: 14),
        PillTabs(t: t, labels: const ['All', 'Active', 'Completed'], index: tab, onChanged: (i) => setState(() => tab = i)),
        const SizedBox(height: 14),
        FCard(
          t: t,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final task in list)
                InkWell(
                  onTap: () {
                    setState(() => task.done = !task.done);
                    widget.onChanged();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: task.done ? t.primary : Colors.transparent,
                          border: Border.all(color: task.done ? t.primary : t.border, width: 2),
                        ),
                        child: task.done ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(task.title,
                              style: TextStyle(
                                  color: t.text,
                                  fontSize: 15,
                                  decoration: task.done ? TextDecoration.lineThrough : null)),
                          Text('${task.minutes} min • ${task.tag}', style: TextStyle(color: t.sub, fontSize: 12)),
                        ]),
                      ),
                      Icon(Icons.more_vert_rounded, color: t.sub, size: 20),
                    ]),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FCard(
          t: t,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.link_rounded, color: t.primaryLight),
              const SizedBox(width: 10),
              Text('Quick Add Task', style: TextStyle(color: t.text, fontSize: 14)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  style: TextStyle(color: t.text, fontSize: 14),
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(
                    hintText: 'Enter a task...',
                    hintStyle: TextStyle(color: t.sub),
                    isDense: true,
                    filled: true,
                    fillColor: t.card2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _add,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(gradient: t.primaryGradient, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── Review ─────────────────────────
class ReviewScreen extends StatefulWidget {
  final FF t;
  const ReviewScreen({super.key, required this.t});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int tab = 0;

  Widget _reviewCard(FF t, String badge, Color badgeColor, String title, String sub, String time,
      String action, bool filled) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FCard(
        t: t,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Badge(badge, badgeColor),
            const Spacer(),
            Icon(Icons.event_rounded, color: t.sub, size: 18),
          ]),
          const SizedBox(height: 6),
          Text(title, style: TextStyle(color: t.text, fontSize: 17, fontWeight: FontWeight.w600)),
          Text(sub, style: TextStyle(color: t.sub, fontSize: 12)),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.access_time_rounded, size: 15, color: t.sub),
            const SizedBox(width: 5),
            Text(time, style: TextStyle(color: t.sub, fontSize: 12)),
            const Spacer(),
            SizedBox(
              width: 130,
              child: FButton(
                t: t,
                label: action,
                icon: filled ? Icons.play_arrow_rounded : null,
                filled: filled,
                height: 36,
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FHeader(t: t, title: 'Review', actions: [
          RoundIcon(t: t, icon: Icons.info_outline_rounded),
          RoundIcon(t: t, icon: Icons.calendar_month_rounded),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: t.primaryGradient, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            const Icon(Icons.psychology_rounded, color: Colors.white, size: 34),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Spaced Repetition',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                Text('Review tasks at optimal intervals\nto remember longer.',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        PillTabs(t: t, labels: const ['Due Today', 'Upcoming', 'All'], index: tab, onChanged: (i) => setState(() => tab = i)),
        const SizedBox(height: 14),
        if (tab != 1) ...[
          _reviewCard(t, 'Overdue', t.red, 'Read a Book', 'Review #1 • 1 day ago', '~ 7 min (25%)', 'Start Review', true),
          _reviewCard(t, 'Due Today', t.primaryLight, 'Study for Exam', 'Review #2 • 3 days ago', '~ 8 min (30%)', 'Start Review', true),
        ],
        if (tab != 0)
          _reviewCard(t, 'Upcoming', t.teal, 'Work on Project', 'Review #1 • in 2 days', '~ 12 min (25%)', 'View', false),
        const SizedBox(height: 4),
        Text('Review Progress', style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        const _Steps(done: 3, labels: ['Day 1', 'Day 3', 'Day 7', 'Day 14', 'Day 30']),
      ]),
    );
  }
}

class _Steps extends StatelessWidget {
  final int done;
  final List<String> labels;
  const _Steps({required this.done, required this.labels});

  @override
  Widget build(BuildContext context) {
    final t = FF(ffDarkMode.value);
    return Row(
      children: List.generate(labels.length * 2 - 1, (k) {
        if (k.isOdd) {
          return Expanded(child: Container(height: 2, color: k ~/ 2 < done - 1 ? t.primary : t.border));
        }
        final i = k ~/ 2;
        final ok = i < done;
        return Column(children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ok ? t.primary : Colors.transparent,
              border: Border.all(color: ok ? t.primary : t.border, width: 2),
            ),
            child: ok ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
          ),
          const SizedBox(height: 4),
          Text(labels[i], style: TextStyle(color: t.sub, fontSize: 10)),
        ]);
      }),
    );
  }
}

// ───────────────────────── History ─────────────────────────
class HistoryScreen extends StatefulWidget {
  final FF t;
  const HistoryScreen({super.key, required this.t});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int tab = 0;

  Widget _stat(FF t, IconData icon, Color c, String big, String label) => Expanded(
        child: FCard(
          t: t,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(children: [
            Icon(icon, color: c, size: 24),
            const SizedBox(height: 4),
            Text(big, style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700)),
            Text(label, textAlign: TextAlign.center, style: TextStyle(color: t.sub, fontSize: 11)),
          ]),
        ),
      );

  Widget _session(FF t, Color c, String title, String when, String dur) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 5)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: t.text, fontSize: 14)),
              Text(when, style: TextStyle(color: t.sub, fontSize: 11)),
            ]),
          ),
          Text(dur, style: TextStyle(color: t.text, fontSize: 13)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FHeader(t: t, title: 'History', actions: [
          Icon(Icons.bar_chart_rounded, color: t.primaryLight),
        ]),
        const SizedBox(height: 14),
        PillTabs(t: t, labels: const ['Daily', 'Weekly', 'Monthly'], index: tab, onChanged: (i) => setState(() => tab = i)),
        const SizedBox(height: 14),
        Row(children: [
          _stat(t, Icons.access_time_rounded, t.primaryLight, '18', 'Focus\nSessions'),
          const SizedBox(width: 10),
          _stat(t, Icons.sync_rounded, t.teal, '6', 'Review\nSessions'),
          const SizedBox(width: 10),
          _stat(t, Icons.emoji_events_rounded, t.gold, '5', 'Mastered\nTasks'),
        ]),
        const SizedBox(height: 14),
        FCard(
          t: t,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Time Overview', style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(
                width: 110,
                height: 110,
                child: Stack(alignment: Alignment.center, children: [
                  CustomPaint(
                    size: const Size(110, 110),
                    painter: RingPainter(progress: .75, color: t.primary, track: t.card2, stroke: 12),
                  ),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('75%', style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w700)),
                    Text('Focus', style: TextStyle(color: t.sub, fontSize: 11)),
                  ]),
                ]),
              ),
              const SizedBox(width: 24),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(radius: 4, backgroundColor: t.primaryLight),
                  const SizedBox(width: 8),
                  Text('Focus Time\n12h 30m', style: TextStyle(color: t.text, fontSize: 12)),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  CircleAvatar(radius: 4, backgroundColor: t.teal),
                  const SizedBox(width: 8),
                  Text('Review Time\n2h 10m', style: TextStyle(color: t.text, fontSize: 12)),
                ]),
              ]),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text('Recent Sessions', style: TextStyle(color: t.text, fontSize: 14, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('See All >', style: TextStyle(color: t.primaryLight, fontSize: 12)),
        ]),
        const SizedBox(height: 6),
        FCard(
          t: t,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(children: [
            _session(t, t.primaryLight, 'Focus Session', 'Today, 9:20 AM', '25 min'),
            _session(t, t.teal, 'Review Session', 'Today, 8:15 AM', '7 min'),
            _session(t, t.primaryLight, 'Focus Session', 'Yesterday, 7:45 PM', '25 min'),
          ]),
        ),
      ]),
    );
  }
}
