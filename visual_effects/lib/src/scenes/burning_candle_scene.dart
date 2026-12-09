import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A candle burning down for the length of the phase.
///
/// The wax shortens, its pool widens, and the flame flickers on a slow sine so
/// it never looks looped. The halo is the only light in the scene. On a break
/// the flame is out and a single thread of smoke is all that moves.
class BurningCandleScene extends Scene {
  const BurningCandleScene();

  @override
  String get id => 'burning_candle';

  @override
  String name(SceneLabels l10n) => l10n.sceneBurningCandle;

  @override
  double get thumbnailProgress => 0.46;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color ink = state.tokens.ink;

    final double floorY = h * 0.80;
    final double bodyW = w * 0.10;
    final double fullH = h * 0.24;
    final double bodyH = fullH * (state.isBreak ? 0.35 : (1 - 0.55 * p));
    final double topY = floorY - bodyH;
    final double left = w / 2 - bodyW / 2;
    final Rect body = Rect.fromLTRB(left, topY, left + bodyW, floorY);

    // Flicker: two sines at different rates, so the shape never repeats.
    final double flicker = state.isBreak || !state.running
        ? 0
        : math.sin(p * math.pi * 96) * 0.5 + math.sin(p * math.pi * 37) * 0.5;

    // 1. Warmth in the air around the flame.
    if (!state.isBreak) {
      final double haloY = topY - h * 0.045;
      final Rect halo = Rect.fromCircle(
        center: Offset(w / 2, haloY),
        radius: w * (0.34 + 0.02 * flicker),
      );
      canvas.drawRect(
        halo,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFFB65C).withValues(alpha: dark ? 0.18 : 0.13),
              const Color(0xFFFFB65C).withValues(alpha: 0),
            ],
          ).createShader(halo),
      );
    }

    // 2. The wax pool at the base, spreading as it burns.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, floorY + h * 0.006),
        width: bodyW * (1.4 + 0.9 * p),
        height: h * 0.012,
      ),
      Paint()..color = ink.withValues(alpha: 0.10),
    );

    // 3. The body: flat fill, one hairline, one lit edge.
    canvas.drawRect(body, Paint()..color = ink.withValues(alpha: 0.07));
    canvas.drawRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: 0.30),
    );
    canvas.drawRect(
      Rect.fromLTRB(body.left + 1, body.top + 2, body.left + bodyW * 0.22, body.bottom - 2),
      Paint()..color = ink.withValues(alpha: 0.05),
    );

    // 4. Drips down one side, seeded so they stay put.
    final math.Random random = math.Random(state.seed ^ 0xCA11);
    for (int i = 0; i < 2; i++) {
      final double x = body.left + bodyW * (0.62 + 0.22 * random.nextDouble());
      final double length = bodyH * (0.18 + 0.22 * random.nextDouble());
      canvas.drawLine(
        Offset(x, body.top + 1),
        Offset(x, body.top + length),
        Paint()
          ..color = ink.withValues(alpha: 0.22)
          ..strokeWidth = 1,
      );
    }

    // 5. The wick.
    canvas.drawLine(
      Offset(w / 2, topY),
      Offset(w / 2, topY - h * 0.012),
      Paint()
        ..color = ink.withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );

    if (state.isBreak) {
      // A thread of smoke, drifting on the same slow curve.
      final Path smoke = Path()..moveTo(w / 2, topY - h * 0.014);
      for (int i = 1; i <= 4; i++) {
        smoke.relativeQuadraticBezierTo(
          (i.isEven ? 1 : -1) * w * 0.018,
          -h * 0.022,
          w * 0.004,
          -h * 0.044,
        );
      }
      canvas.drawPath(
        smoke,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = ink.withValues(alpha: 0.18),
      );
      return;
    }

    // 6. The flame: an outer teardrop and a pale core.
    final double flameH = h * 0.075 * (1 + 0.10 * flicker);
    final double flameW = w * 0.045 * (1 + 0.06 * flicker);
    final double baseY = topY - h * 0.010;

    Path flame(double width, double height) {
      return Path()
        ..moveTo(w / 2, baseY - height)
        ..quadraticBezierTo(
          w / 2 + width,
          baseY - height * 0.45,
          w / 2 + width * 0.55,
          baseY - height * 0.06,
        )
        ..quadraticBezierTo(w / 2, baseY + height * 0.10, w / 2 - width * 0.55,
            baseY - height * 0.06)
        ..quadraticBezierTo(w / 2 - width, baseY - height * 0.45, w / 2,
            baseY - height);
    }

    canvas.drawPath(
      flame(flameW, flameH),
      Paint()..color = const Color(0xFFFF8A3D).withValues(alpha: 0.92),
    );
    canvas.drawPath(
      flame(flameW * 0.55, flameH * 0.62),
      Paint()..color = const Color(0xFFFFE1A3).withValues(alpha: 0.95),
    );

    // 7. The finale: the flame leans and the halo widens once.
    if (state.isFinale) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(w / 2, baseY - flameH * 0.4),
        w * (0.06 + 0.10 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFFFB65C).withValues(alpha: 0.5 * (1 - burst)),
      );
    }
  }
}
