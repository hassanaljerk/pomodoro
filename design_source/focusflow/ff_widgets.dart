import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ff_theme.dart';

class FCard extends StatelessWidget {
  final FF t;
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  const FCard({
    super.key,
    required this.t,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? t.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: t.border.withOpacity(.6)),
        ),
        child: child,
      );
}

class FButton extends StatelessWidget {
  final FF t;
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool filled;
  final double height;
  const FButton({
    super.key,
    required this.t,
    required this.label,
    this.icon,
    this.onTap,
    this.filled = true,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : t.text;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: filled ? t.primaryGradient : null,
          color: filled ? null : t.card2,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: filled
              ? [BoxShadow(color: t.primary.withOpacity(.45), blurRadius: 18, offset: const Offset(0, 6))]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
            Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

/// حلقة المؤقت الدائرية
class RingPainter extends CustomPainter {
  final double progress; // 0..1
  final Color color;
  final Color track;
  final double stroke;
  RingPainter({required this.progress, required this.color, required this.track, this.stroke = 14});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - stroke;
    final rect = Rect.fromCircle(center: center, radius: r);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(center, r, p);
    p.shader = SweepGradient(
      colors: [color.withOpacity(.55), color],
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress.clamp(0.0, 1.0), false, p);
  }

  @override
  bool shouldRepaint(covariant RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// تبويبات على شكل أقراص (All / Active / Completed ...)
class PillTabs extends StatelessWidget {
  final FF t;
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const PillTabs({super.key, required this.t, required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(30)),
        child: Row(
          children: List.generate(labels.length, (i) {
            final sel = i == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: sel ? t.primaryGradient : null,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Text(labels[i],
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                          color: sel ? Colors.white : t.text)),
                ),
              ),
            );
          }),
        ),
      );
}

class FHeader extends StatelessWidget {
  final FF t;
  final String title;
  final List<Widget> actions;
  const FHeader({super.key, required this.t, required this.title, this.actions = const []});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(title, style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w700)),
          const Spacer(),
          ...actions,
        ],
      );
}

class RoundIcon extends StatelessWidget {
  final FF t;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;
  const RoundIcon({super.key, required this.t, required this.icon, this.filled = false, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            color: filled ? t.primary : t.card2,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 19, color: filled ? Colors.white : t.primaryLight),
        ),
      );
}

class Badge extends StatelessWidget {
  final String text;
  final Color color;
  const Badge(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color.withOpacity(.18), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

class FBottomNav extends StatelessWidget {
  final FF t;
  final int index;
  final ValueChanged<int> onTap;
  final int reviewBadge;
  const FBottomNav({super.key, required this.t, required this.index, required this.onTap, this.reviewBadge = 0});

  static const _items = [
    [Icons.home_rounded, 'Home'],
    [Icons.check_box_outlined, 'Tasks'],
    [Icons.sync_rounded, 'Review'],
    [Icons.bar_chart_rounded, 'History'],
  ];

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        decoration: BoxDecoration(
          color: t.card,
          border: Border(top: BorderSide(color: t.border.withOpacity(.5))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: List.generate(_items.length, (i) {
              final sel = i == index;
              final color = sel ? t.primaryLight : t.sub;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(clipBehavior: Clip.none, children: [
                        Icon(_items[i][0] as IconData, color: color, size: 24),
                        if (i == 2 && reviewBadge > 0)
                          Positioned(
                            right: -6,
                            top: -4,
                            child: Container(
                              width: 14,
                              height: 14,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: t.red, shape: BoxShape.circle),
                              child: Text('$reviewBadge',
                                  style: const TextStyle(color: Colors.white, fontSize: 9)),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 3),
                      Text(_items[i][1] as String, style: TextStyle(color: color, fontSize: 11)),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 2.5,
                        width: sel ? 28 : 0,
                        decoration: BoxDecoration(color: t.primary, borderRadius: BorderRadius.circular(2)),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      );
}
