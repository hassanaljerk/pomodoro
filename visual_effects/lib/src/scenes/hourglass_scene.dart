import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// An hourglass, because the phase is exactly that.
///
/// Sand leaves the upper bulb, runs as a single thread and piles up below; the
/// pile is a cone, not a flat line, so the last grains look like they land on
/// something. On a break the glass is empty and still, with the full pile
/// underneath.
class HourglassScene extends Scene {
  const HourglassScene();

  @override
  String get id => 'hourglass';

  @override
  String name(SceneLabels l10n) => l10n.sceneHourglass;

  @override
  double get thumbnailProgress => 0.4;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double frameW = math.min(w * 0.34, h * 0.20);
    final double cx = w / 2;
    final double top = h * 0.34;
    final double bottom = h * 0.74;
    final double mid = (top + bottom) / 2;
    final double left = cx - frameW / 2;
    final double right = cx + frameW / 2;
    final double neck = frameW * 0.06;

    // 1. The glass: two triangles, drawn as one stroked outline.
    final Path glass = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(cx + neck, mid)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..lineTo(cx - neck, mid)
      ..close();

    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: 0.34),
    );

    // 2. The upper bulb: sand drains from the top down.
    final double upperLevel = top + (mid - top) * p;
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(left + 1, top + 1)
        ..lineTo(right - 1, top + 1)
        ..lineTo(cx + neck, mid)
        ..lineTo(cx - neck, mid)
        ..close(),
    );
    canvas.drawRect(
      Rect.fromLTRB(left, upperLevel, right, mid),
      Paint()..color = accent.withValues(alpha: 0.55),
    );
    canvas.restore();

    // 3. The lower bulb: a cone of sand that grows from the middle out.
    final double pileHeight = (bottom - mid) * 0.62 * p;
    final double pileY = bottom - pileHeight;
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(cx - neck, mid)
        ..lineTo(cx + neck, mid)
        ..lineTo(right - 1, bottom - 1)
        ..lineTo(left + 1, bottom - 1)
        ..close(),
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx - frameW * 0.34 * p, bottom)
        ..lineTo(cx + frameW * 0.34 * p, bottom)
        ..lineTo(cx, pileY)
        ..close(),
      Paint()..color = accent.withValues(alpha: 0.55),
    );
    canvas.restore();

    // 4. The thread between the bulbs, only while there is sand left.
    if (p < 0.995 && !state.isBreak) {
      canvas.drawLine(
        Offset(cx, mid),
        Offset(cx, pileY),
        Paint()
          ..color = accent.withValues(alpha: 0.75)
          ..strokeWidth = 1,
      );
    }

    // 5. The frame: two flat caps and a hairline stand.
    final Paint cap = Paint()..color = ink.withValues(alpha: 0.55);
    canvas.drawRect(
      Rect.fromLTWH(left - 6, top - 3, frameW + 12, 2),
      cap,
    );
    canvas.drawRect(
      Rect.fromLTWH(left - 6, bottom + 1, frameW + 12, 2),
      cap,
    );
    canvas.drawLine(
      Offset(cx, bottom + 3),
      Offset(cx, bottom + h * 0.02),
      Paint()
        ..color = ink.withValues(alpha: 0.22)
        ..strokeWidth = 1,
    );

    // 6. The finale: the last grain lands and a ring answers.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, bottom - 2),
          width: frameW * (0.3 + 0.5 * burst),
          height: h * 0.01 * (1 + burst),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.5 * (1 - burst)),
      );
    }

    // 7. A little grit on the inside wall, seeded, so the glass is not empty.
    final math.Random random = math.Random(state.seed ^ 0x4A17);
    for (int i = 0; i < 5; i++) {
      final double y = top + (bottom - top) * random.nextDouble();
      final double x = left + frameW * (0.06 + 0.88 * random.nextDouble());
      canvas.drawCircle(
        Offset(x, y),
        0.8,
        Paint()..color = accent.withValues(alpha: dark ? 0.35 : 0.25),
      );
    }
  }
}
