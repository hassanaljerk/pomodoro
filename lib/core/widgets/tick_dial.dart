import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_theme.dart';

/// The tick dial: 60 hairlines, every fifth longer, elapsed ticks in the track
/// colour and remaining ticks in the mode colour, plus a needle at the edge.
///
/// The needle is tweened over one second so it never jumps when the timer's
/// one-second snapshot arrives. In RTL the dial runs counter-clockwise, so the
/// needle and the "next tick" both follow the reading direction.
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
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final Widget child;
  final double size;
  final bool isRunning;
  final bool reduceMotion;

  @override
  State<TickDial> createState() => _TickDialState();
}

class _TickDialState extends State<TickDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(TickDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRunning != widget.isRunning ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncPulse();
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool clockwise = Directionality.of(context) != TextDirection.rtl;
    final double target = widget.progress.clamp(0.0, 1.0).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: widget.isRunning
          ? const Duration(seconds: 1)
          : const Duration(milliseconds: 250),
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
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double pulse;
  final bool running;
  final bool clockwise;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double outer = size.shortestSide / 2 - 4;
    final int nextTick = (progress * 60).ceil().clamp(0, 59);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    for (int i = 0; i < 60; i++) {
      final double fraction = i / 60;
      final double angle = -math.pi / 2 +
          (clockwise ? 1 : -1) * fraction * math.pi * 2;
      final bool elapsed = fraction < progress;
      final bool major = i % 5 == 0;
      final bool pulsing = running && i == nextTick;

      double length = major ? 12 : 7;
      double width = major ? 1.6 : 1;

      if (pulsing) {
        length += 3;
        width = 1.8;
      }

      paint
        ..color = pulsing
            ? color.withValues(alpha: 0.35 + 0.45 * pulse)
            : (elapsed ? trackColor : color)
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
        ..color = color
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
        oldDelegate.clockwise != clockwise;
  }
}
