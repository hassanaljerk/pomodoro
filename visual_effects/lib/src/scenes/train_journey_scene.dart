import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A train that holds the middle of the frame while the country scrolls past.
///
/// Keeping the train still and moving the world is what makes a long phase feel
/// like travel: sleepers, poles and hills all slide left at the same speed, and
/// their positions come from the clock, so the loop is as long as the phase.
/// The headlight widens as it gets dark; on a break the train waits at a
/// platform with the windows still lit.
class TrainJourneyScene extends Scene {
  const TrainJourneyScene();

  @override
  String get id => 'train_journey';

  @override
  String name(SceneLabels l10n) => l10n.sceneTrainJourney;

  @override
  double get thumbnailProgress => 0.5;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double horizon = h * 0.68;
    final double railTop = h * 0.80;
    final double railBottom = h * 0.83;
    final double travel = p * 3.2; // in screen widths, so the loop never lands

    // 1. Two distant ridges, slowest to move.
    for (int layer = 0; layer < 2; layer++) {
      final Path ridge = Path()..moveTo(0, horizon);
      for (double x = 0; x <= w; x += 10) {
        final double t = (x / w + travel * (0.06 + 0.04 * layer)) % 1;
        ridge.lineTo(
          x,
          horizon -
              h * (0.05 + 0.03 * layer) * (0.6 + 0.4 * math.sin(t * math.pi * 2.3 + layer)),
        );
      }
      ridge
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(
        ridge,
        Paint()..color = ink.withValues(alpha: (dark ? 0.10 : 0.05) * (1 - 0.3 * layer)),
      );
    }

    // 2. Poles: thin masts with one crossbar, passing at the speed of the train.
    final Paint pole = Paint()
      ..color = ink.withValues(alpha: dark ? 0.24 : 0.14)
      ..strokeWidth = 1;
    for (int i = 0; i < 3; i++) {
      final double x = ((i / 3 + 0.18 - travel * 0.34) % 1) * (w + 40) - 20;
      canvas.drawLine(Offset(x, horizon - h * 0.02), Offset(x, railTop), pole);
      canvas.drawLine(
        Offset(x - w * 0.018, horizon + h * 0.005),
        Offset(x + w * 0.018, horizon + h * 0.005),
        pole,
      );
    }

    // 3. The track: two rails and sleepers that scroll under the train.
    final Paint rail = Paint()
      ..color = ink.withValues(alpha: 0.30)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, railTop), Offset(w, railTop), rail);
    canvas.drawLine(Offset(0, railBottom), Offset(w, railBottom), rail);
    final Paint sleeper = Paint()
      ..color = ink.withValues(alpha: dark ? 0.16 : 0.10)
      ..strokeWidth = 2;
    final double spacing = w * 0.06;
    final double shift = (travel * spacing * 3) % spacing;
    for (double x = -spacing; x < w + spacing; x += spacing) {
      canvas.drawLine(
        Offset(x - shift, railTop + h * 0.006),
        Offset(x - shift, railBottom - h * 0.006),
        sleeper,
      );
    }

    // 4. The train: body, windows, wheels, all held in the middle.
    final double cx = w * 0.52;
    final double bodyH = h * 0.085;
    final double bodyTop = railTop - bodyH - h * 0.008;
    final double half = math.min(w * 0.30, h * 0.30);

    final RRect body = RRect.fromRectAndCorners(
      Rect.fromLTRB(cx - half, bodyTop, cx + half, railTop - h * 0.008),
      topLeft: Radius.circular(bodyH * 0.22),
      topRight: Radius.circular(bodyH * 0.22),
      bottomLeft: Radius.circular(bodyH * 0.10),
      bottomRight: Radius.circular(bodyH * 0.10),
    );
    canvas.drawRRect(body, Paint()..color = ink.withValues(alpha: dark ? 0.50 : 0.14));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: dark ? 0.70 : 0.26),
    );

    // A stripe in the mode colour along the waist.
    canvas.drawRect(
      Rect.fromLTRB(
        body.left + 2,
        bodyTop + bodyH * 0.72,
        body.right - 2,
        bodyTop + bodyH * 0.76,
      ),
      Paint()..color = accent.withValues(alpha: 0.80),
    );

    // Windows: four lit, one dark, so it is not a pattern.
    final double winW = half * 0.13;
    final double winH = bodyH * 0.34;
    for (int i = 0; i < 5; i++) {
      final double left = cx - half * 0.78 + i * half * 0.34;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, bodyTop + bodyH * 0.20, winW, winH),
          const Radius.circular(1.5),
        ),
        Paint()
          ..color = i == 3
              ? ink.withValues(alpha: 0.18)
              : accent.withValues(alpha: 0.80),
      );
    }

    // Wheels: dark discs with a light hub.
    for (int i = 0; i < 4; i++) {
      final Offset wheel = Offset(cx - half * 0.72 + i * half * 0.48, railTop - h * 0.004);
      canvas.drawCircle(wheel, h * 0.010, Paint()..color = ink.withValues(alpha: 0.55));
      canvas.drawCircle(wheel, h * 0.003, Paint()..color = accent.withValues(alpha: 0.70));
    }

    // 5. Smoke: three puffs that trail back and up as the phase runs.
    if (!state.isBreak) {
      final double chimneyX = cx + half * 0.62;
      for (int i = 0; i < 3; i++) {
        final double phase = (p * 4 + i / 3) % 1;
        final double px = chimneyX - phase * w * 0.10;
        final double py = bodyTop - phase * h * 0.10;
        final double radius = h * 0.010 + phase * h * 0.014;
        canvas.drawCircle(
          Offset(px, py),
          radius,
          Paint()..color = ink.withValues(alpha: 0.10 * (1 - phase)),
        );
      }
    }

    // 6. The headlight: a wedge that widens as the phase darkens.
    final double beam = (0.4 + 0.6 * p) * (dark ? 1.0 : 0.5);
    canvas.drawPath(
      Path()
        ..moveTo(cx - half, bodyTop + bodyH * 0.55)
        ..lineTo(0, bodyTop + bodyH * 0.20)
        ..lineTo(0, bodyTop + bodyH * 0.95)
        ..close(),
      Paint()..color = accent.withValues(alpha: 0.05 * beam),
    );

    // 7. The finale: the train reaches the end of the line and slows to a stop.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTRB(0, railBottom, w, railBottom + h * 0.004),
        Paint()..color = accent.withValues(alpha: 0.30 * (1 - burst)),
      );
    }
  }
}
