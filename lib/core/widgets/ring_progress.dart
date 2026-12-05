import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';

/// A thin progress arc with a soft glow, painted behind [child].
///
/// The glow is a wide, blurred stroke of the same arc — cheaper than a shader
/// and enough to lift the accent off the dark field.
class RingProgress extends StatelessWidget {
  const RingProgress({
    super.key,
    required this.progress,
    required this.child,
    this.size = 248,
    this.strokeWidth = 3,
    this.color = AppColors.accent,
    this.trackColor = AppColors.border,
  });

  /// 0..1 — clamped before painting.
  final double progress;
  final Widget child;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(
        progress: progress.clamp(0.0, 1.0).toDouble(),
        color: color,
        trackColor: trackColor,
        strokeWidth: strokeWidth,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(ui.Canvas canvas, Size size) {
    final ui.Rect rect = ui.Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      ui.Paint()
        ..color = trackColor
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;

    const double start = -math.pi / 2;
    final double sweep = math.pi * 2 * progress;

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      ui.Paint()
        ..color = const Color(0x4D6366F1)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 4
        ..strokeCap = ui.StrokeCap.round
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10),
    );

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      ui.Paint()
        ..color = color
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = ui.StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
