import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A tumbler filling to a mark.
///
/// The level is the progress, drawn as a clipped fill with a surface line and a
/// shallow ellipse so the glass reads as round. Bubbles rise inside the liquid,
/// seeded so they never line up, and a measure scale on the right shows how far
/// the phase has come. The last drop falls when it reaches the mark; on a break
/// the glass is empty and a single drop hangs at the lip.
class FillingGlassScene extends Scene {
  const FillingGlassScene();

  @override
  String get id => 'filling_glass';

  @override
  String name(SceneLabels l10n) => l10n.sceneFillingGlass;

  @override
  double get thumbnailProgress => 0.6;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double glassW = math.min(w * 0.26, h * 0.22);
    final double glassH = glassW * 1.55;
    final double left = (w - glassW) / 2;
    final double top = h * 0.44;
    final double bottom = top + glassH;

    // 1. The table: one hairline the glass stands on.
    canvas.drawLine(
      Offset(w * 0.22, bottom + 2),
      Offset(w * 0.78, bottom + 2),
      Paint()
        ..color = ink.withValues(alpha: 0.20)
        ..strokeWidth = 1,
    );

    // 2. The glass, with a slight taper: wider at the lip.
    final Path glass = Path()
      ..moveTo(left, top)
      ..lineTo(left + glassW * 0.06, bottom - glassW * 0.10)
      ..quadraticBezierTo(
        left + glassW * 0.10,
        bottom,
        left + glassW * 0.24,
        bottom,
      )
      ..lineTo(left + glassW * 0.76, bottom)
      ..quadraticBezierTo(
        left + glassW * 0.90,
        bottom,
        left + glassW * 0.94,
        bottom - glassW * 0.10,
      )
      ..lineTo(left + glassW, top);

    // 3. The liquid, clipped to the glass.
    final double level = bottom - (bottom - top) * 0.86 * p;
    canvas.save();
    canvas.clipPath(glass);
    canvas.drawRect(
      Rect.fromLTRB(left, level, left + glassW, bottom),
      Paint()..color = accent.withValues(alpha: 0.34),
    );
    // A denser band just under the surface gives it a little depth.
    canvas.drawRect(
      Rect.fromLTRB(left, level, left + glassW, level + glassH * 0.035),
      Paint()..color = accent.withValues(alpha: 0.16),
    );
    canvas.restore();

    // 4. The surface: a line and a shallow ellipse, both in the accent.
    if (p > 0.01) {
      canvas.drawLine(
        Offset(left, level),
        Offset(left + glassW, level),
        Paint()
          ..color = accent.withValues(alpha: 0.85)
          ..strokeWidth = 1.4,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(left + glassW / 2, level),
          width: glassW,
          height: glassH * 0.045,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.35),
      );
    }

    // 5. Bubbles rising through whatever liquid there is.
    if (p > 0.08 && !state.isBreak) {
      final math.Random random = math.Random(state.seed ^ 0x6B1D);
      final int count = (state.particleBudget * 0.10).round();
      final Paint bubble = Paint();
      for (int i = 0; i < count; i++) {
        final double bx = left + glassW * (0.18 + 0.64 * random.nextDouble());
        final double speed = 0.7 + random.nextDouble() * 1.1;
        final double offset = random.nextDouble();
        final double travel = (offset + p * speed) % 1;
        final double by = level + (bottom - level) * (1 - travel);
        if (by < level + 2) continue;
        bubble.color = accent.withValues(alpha: 0.35 * (1 - travel * 0.6));
        canvas.drawCircle(Offset(bx, by), 1 + random.nextDouble() * 1.1, bubble);
      }
    }

    // 6. The glass outline and a highlight down the left wall.
    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink.withValues(alpha: dark ? 0.42 : 0.26),
    );
    canvas.drawPath(
      Path()
        ..moveTo(left + glassW * 0.16, top + glassH * 0.10)
        ..lineTo(left + glassW * 0.20, bottom - glassH * 0.16),
      Paint()
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = ink.withValues(alpha: dark ? 0.16 : 0.08),
    );

    // 7. The measure: five ticks outside the right wall, lit up to the level.
    final Paint tick = Paint()..strokeWidth = 1;
    for (int i = 1; i <= 5; i++) {
      final double y = bottom - (bottom - top) * 0.17 * i;
      final bool passed = level <= y;
      tick.color = passed
          ? accent.withValues(alpha: 0.65)
          : ink.withValues(alpha: dark ? 0.16 : 0.10);
      final double len = i == 5 ? w * 0.030 : w * 0.018;
      canvas.drawLine(
        Offset(left + glassW + 5, y),
        Offset(left + glassW + 5 + len, y),
        tick,
      );
    }

    // 8. The last drop: falls in as the glass reaches the mark.
    if (state.isBreak) {
      canvas.drawCircle(
        Offset(left + glassW * 0.5, top + h * 0.02),
        glassW * 0.022,
        Paint()..color = accent.withValues(alpha: 0.55),
      );
    } else if (state.isFinale) {
      final double burst = ((p - 0.90) / 0.10).clamp(0.0, 1.0);
      final double dropY = top + h * 0.02 + (level - top - h * 0.02) * burst;
      canvas.drawCircle(
        Offset(left + glassW * 0.5, dropY),
        glassW * 0.022,
        Paint()..color = accent.withValues(alpha: 0.75),
      );
      if (burst > 0.85) {
        final double ring = (burst - 0.85) / 0.15;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(left + glassW * 0.5, level),
            width: glassW * (0.2 + 0.7 * ring),
            height: glassH * (0.02 + 0.06 * ring),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = accent.withValues(alpha: 0.45 * (1 - ring)),
        );
      }
    }
  }
}
