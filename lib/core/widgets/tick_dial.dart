import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_motion.dart';

/// The tick dial: 60 hairlines, every fifth longer, elapsed ticks in the track
/// colour and remaining ticks in the mode colour, plus a needle at the edge.
///
/// The needle is tweened over one second so it never jumps when the timer's
/// one-second snapshot arrives. In RTL the dial runs counter-clockwise, so the
/// needle and the "next tick" both follow the reading direction.
///
/// Three animations live here and each is switched off by reduced motion: the
/// sweep that draws the ticks in on mount (and after a reset), the pulse on the
/// next tick while running, and one beat when a phase completes.
class TickDial extends StatefulWidget {
  const TickDial({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.child,
    this.size = 280,
    this.isRunning = false,
    this.reduceMotion = false,
    this.pulse = 0,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final Widget child;
  final double size;
  final bool isRunning;
  final bool reduceMotion;

  /// Increments once per completed phase; each new value plays one beat.
  final int pulse;

  @override
  State<TickDial> createState() => _TickDialState();
}

class _TickDialState extends State<TickDial> with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
    if (!widget.reduceMotion) {
      _sweep.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(TickDial oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isRunning != widget.isRunning ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncPulse();
    }

    // A reset or a new phase drops progress back to zero: draw the dial again.
    if (widget.progress < 0.02 && oldWidget.progress > 0.5) {
      if (widget.reduceMotion) {
        _sweep.value = 1;
      } else {
        _sweep.forward(from: 0);
      }
    }

    if (widget.pulse != oldWidget.pulse && !widget.reduceMotion) {
      _beat.forward(from: 0);
    }
  }

  void _syncPulse() {
    if (widget.isRunning && !widget.reduceMotion) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _sweep.dispose();
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool clockwise = Directionality.of(context) != TextDirection.rtl;
    final double target = widget.progress.clamp(0.0, 1.0).toDouble();

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_sweep, _beat]),
      builder: (BuildContext context, Widget? _) {
        final double beat = 1 + 0.035 * math.sin(_beat.value * math.pi);
        return Transform.scale(
          scale: beat,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: target),
            duration: widget.reduceMotion
                ? Duration.zero
                : (widget.isRunning
                    ? const Duration(seconds: 1)
                    : AppMotion.base),
            curve: widget.isRunning ? Curves.linear : Curves.easeOutCubic,
            builder: (BuildContext context, double progress, Widget? child) {
              return AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, Widget? _) {
                  return CustomPaint(
                    size: Size.square(widget.size),
                    painter: _DialPainter(
                      progress: progress,
                      color: widget.color,
                      trackColor: widget.trackColor,
                      pulse: _pulse.value,
                      running: widget.isRunning && !widget.reduceMotion,
                      clockwise: clockwise,
                      reveal: _sweep.value,
                    ),
                    child: child,
                  );
                },
                child: child,
              );
            },
            child: SizedBox.square(
              dimension: widget.size,
              child: Center(child: widget.child),
            ),
          ),
        );
      },
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.pulse,
    required this.running,
    required this.clockwise,
    required this.reveal,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double pulse;
  final bool running;
  final bool clockwise;

  /// 0 hides the ticks, 1 shows all sixty. Each tick trails the one before it.
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double outer = size.shortestSide / 2 - 4;
    final int nextTick = (progress * 60).ceil().clamp(0, 59);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    for (int i = 0; i < 60; i++) {
      final double shown =
          ((reveal - (i / 60) * 0.4) / 0.6).clamp(0.0, 1.0).toDouble();
      if (shown <= 0) continue;

      final double fraction = i / 60;
      final double angle = -math.pi / 2 +
          (clockwise ? 1 : -1) * fraction * math.pi * 2;
      final bool elapsed = fraction < progress;
      final bool major = i % 5 == 0;
      final bool pulsing = running && i == nextTick;

      double length = (major ? 12 : 7) * shown;
      double width = major ? 1.6 : 1;

      if (pulsing) {
        length += 3;
        width = 1.8;
      }

      final Color base = elapsed ? trackColor : color;
      paint
        ..color = pulsing
            ? color.withValues(alpha: 0.35 + 0.45 * pulse)
            : base.withValues(alpha: base.a * shown)
        ..strokeWidth = width;

      final Offset direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (outer - length),
        center + direction * outer,
        paint,
      );
    }

    // The needle: a short, thick mark at the outer edge.
    final double needleAngle = -math.pi / 2 +
        (clockwise ? 1 : -1) * progress * math.pi * 2;
    final Offset direction =
        Offset(math.cos(needleAngle), math.sin(needleAngle));
    canvas.drawLine(
      center + direction * (outer - 24),
      center + direction * (outer - 1),
      Paint()
        ..color = color.withValues(alpha: reveal)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.pulse != pulse ||
        oldDelegate.running != running ||
        oldDelegate.clockwise != clockwise ||
        oldDelegate.reveal != reveal;
  }
}
