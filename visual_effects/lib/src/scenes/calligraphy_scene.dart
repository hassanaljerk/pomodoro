import 'dart:math' as math;
import 'dart:ui' show PathMetric, PathMetrics, Tangent;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// One calligraphic stroke, written by an invisible hand as the phase runs.
///
/// The stroke is a cubic curve sampled with `PathMetrics`, and its width is a
/// function of position along the curve, so it swells in the belly and tapers
/// to a point at both ends — the way a reed pen behaves. The nib sits at the
/// growing tip. A dot waits below and lands when the stroke is finished. On a
/// break the stroke is already complete and still.
class CalligraphyScene extends Scene {
  const CalligraphyScene();

  @override
  String get id => 'calligraphy';

  @override
  String name(SceneLabels l10n) => l10n.sceneCalligraphy;

  @override
  double get thumbnailProgress => 0.55;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double maxWidth = math.min(w * 0.055, h * 0.045);

    // 1. The baseline: a hairline the stroke sits on, like ruled paper.
    final double baseY = h * 0.74;
    canvas.drawLine(
      Offset(w * 0.12, baseY),
      Offset(w * 0.88, baseY),
      Paint()
        ..color = ink.withValues(alpha: dark ? 0.14 : 0.08)
        ..strokeWidth = 1,
    );

    // 2. The stroke: one cubic from the left, swelling and rising to the right.
    final Path spine = Path()
      ..moveTo(w * 0.14, baseY - h * 0.02)
      ..cubicTo(
        w * 0.26,
        h * 0.30,
        w * 0.52,
        h * 0.22,
        w * 0.66,
        h * 0.40,
      )
      ..cubicTo(
        w * 0.76,
        h * 0.54,
        w * 0.80,
        h * 0.62,
        w * 0.86,
        h * 0.50,
      );

    final PathMetrics metrics = spine.computeMetrics();
    final PathMetric metric = metrics.first;
    final double total = metric.length;
    final double drawn = total * p;

    // Sample the visible part, then build a ribbon with a tapered width.
    const double step = 3;
    final List<Offset> points = <Offset>[];
    final List<double> tangents = <double>[];
    for (double d = 0; d <= drawn; d += step) {
      final Tangent? tangent = metric.getTangentForOffset(d);
      if (tangent == null) continue;
      points.add(tangent.position);
      tangents.add(tangent.angle);
    }

    if (points.length > 1) {
      final Path ribbon = Path();
      final List<Offset> left = <Offset>[];
      final List<Offset> right = <Offset>[];
      for (int i = 0; i < points.length; i++) {
        final double t = (i * step) / total;
        final double width =
            maxWidth * math.pow(math.sin(math.pi * t.clamp(0.02, 0.98)), 0.65).toDouble();
        final Offset normal = Offset(
          math.cos(tangents[i] + math.pi / 2),
          math.sin(tangents[i] + math.pi / 2),
        );
        left.add(points[i] + normal * (width * 0.5));
        right.add(points[i] - normal * (width * 0.5));
      }
      ribbon
        ..moveTo(left.first.dx, left.first.dy)
        ..lineTo(right.first.dx, right.first.dy);
      for (int i = 1; i < left.length; i++) {
        ribbon.lineTo(right[i].dx, right[i].dy);
      }
      for (int i = left.length - 1; i >= 0; i--) {
        ribbon.lineTo(left[i].dx, left[i].dy);
      }
      ribbon.close();
      canvas.drawPath(ribbon, Paint()..color = accent.withValues(alpha: 0.90));
    }

    // 3. The nib, at the tip of whatever is drawn.
    if (points.isNotEmpty && p < 0.995) {
      final Offset tip = points.last;
      final double angle = tangents.last;
      final Offset dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        tip - dir * (maxWidth * 0.5),
        tip + dir * (maxWidth * 0.7),
        Paint()
          ..color = ink.withValues(alpha: 0.55)
          ..strokeWidth = 1,
      );
    }

    // 4. The dot: it belongs under the stroke and lands at the end.
    final double dot = ((p - 0.84) / 0.16).clamp(0.0, 1.0);
    if (dot > 0) {
      final double radius = maxWidth * 0.30 * Curves.easeOutBack.transform(dot);
      canvas.drawCircle(
        Offset(w * 0.30, baseY + h * 0.035),
        radius.clamp(0.0, maxWidth * 0.42),
        Paint()..color = accent.withValues(alpha: 0.90),
      );
    }

    // 5. The finale: the ink dries, and a faint ring marks the end of the line.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawCircle(
        points.isEmpty ? Offset(w * 0.86, h * 0.50) : points.last,
        maxWidth * (0.4 + 1.8 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.40 * (1 - burst)),
      );
    }
  }
}
