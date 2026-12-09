import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A small village under falling snow.
///
/// Five houses on a hill, windows lit in the mode colour, smoke from two
/// chimneys, and snow that drifts sideways as it falls. The drift slows as the
/// phase ends, so the scene settles rather than stops.
class SnowyVillageScene extends Scene {
  const SnowyVillageScene();

  @override
  String get id => 'snowy_village';

  @override
  String name(SceneLabels l10n) => l10n.sceneSnowyVillage;

  @override
  double get thumbnailProgress => 0.55;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;
    final Color snow = dark ? const Color(0xFFEDF3FF) : const Color(0xFF7D8BA6);

    final double groundY = h * 0.76;

    // 1. Night air, a little heavier at the top.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'air',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ink.withValues(alpha: dark ? 0.10 : 0.04),
              accent.withValues(alpha: 0.05),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. The hill: two overlapping curves, the snow lying on top of them.
    final Path hill = Path()..moveTo(0, h);
    hill.lineTo(0, groundY + h * 0.02);
    for (double x = 0; x <= w; x += 10) {
      hill.lineTo(
        x,
        groundY + h * 0.02 - math.sin(x / w * math.pi * 1.3 + 0.6) * h * 0.035,
      );
    }
    hill
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = ink.withValues(alpha: dark ? 0.18 : 0.06));
    canvas.drawPath(
      hill,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = snow.withValues(alpha: 0.35),
    );

    // 3. The houses, seeded along the ridge.
    final math.Random random = math.Random(state.seed ^ 0x5A0F);
    for (int i = 0; i < 5; i++) {
      final double baseX = w * (0.10 + 0.20 * i) + (random.nextDouble() - 0.5) * w * 0.03;
      final double houseW = w * (0.075 + random.nextDouble() * 0.030);
      final double houseH = houseW * (0.62 + random.nextDouble() * 0.20);
      final double baseY =
          groundY + h * 0.02 - math.sin(baseX / w * math.pi * 1.3 + 0.6) * h * 0.035;

      final Rect body = Rect.fromLTWH(
        baseX - houseW / 2,
        baseY - houseH,
        houseW,
        houseH,
      );
      canvas.drawRect(body, Paint()..color = ink.withValues(alpha: dark ? 0.55 : 0.16));
      canvas.drawRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = snow.withValues(alpha: 0.30),
      );

      // Roof: a triangle with a snow cap on its left slope.
      final double roofH = houseW * 0.42;
      final Path roof = Path()
        ..moveTo(body.left - houseW * 0.08, body.top)
        ..lineTo(body.center.dx, body.top - roofH)
        ..lineTo(body.right + houseW * 0.08, body.top)
        ..close();
      canvas.drawPath(roof, Paint()..color = ink.withValues(alpha: dark ? 0.70 : 0.22));
      canvas.drawLine(
        Offset(body.left - houseW * 0.08, body.top),
        Offset(body.center.dx, body.top - roofH),
        Paint()
          ..strokeWidth = 1
          ..color = snow.withValues(alpha: 0.55),
      );

      // Two windows, lit, one per house sometimes dark.
      final bool lit = i != 2;
      final double winW = houseW * 0.20;
      final double winH = houseH * 0.26;
      for (int k = 0; k < 2; k++) {
        final Rect window = Rect.fromLTWH(
          body.left + houseW * (0.22 + 0.40 * k),
          body.top + houseH * 0.30,
          winW,
          winH,
        );
        canvas.drawRect(
          window,
          Paint()
            ..color = lit
                ? accent.withValues(alpha: 0.85)
                : ink.withValues(alpha: 0.18),
        );
      }

      // Smoke from two of the chimneys, curling with the clock.
      if (i.isEven) {
        final Path smoke = Path()
          ..moveTo(body.center.dx + houseW * 0.10, body.top - roofH);
        for (int s = 1; s <= 3; s++) {
          smoke.relativeQuadraticBezierTo(
            (s.isEven ? -1 : 1) * houseW * 0.10,
            -houseH * 0.18,
            houseW * 0.02,
            -houseH * 0.30,
          );
        }
        canvas.drawPath(
          smoke,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = snow.withValues(alpha: 0.22),
        );
      }
    }

    // 4. Snow: seeded flakes falling on their own offsets and drifts.
    final int flakes = state.particleBudget;
    final Paint flake = Paint();
    for (int i = 0; i < flakes; i++) {
      final double x = random.nextDouble() * w;
      final double speed = 0.4 + random.nextDouble() * 0.9;
      final double offset = random.nextDouble();
      final double travel = (offset + p * speed) % 1;
      final double drift =
          math.sin((travel + offset) * math.pi * 4) * w * 0.012 * (1 - p);
      final double y = travel * (h + 20) - 10;
      final double radius = 0.7 + random.nextDouble() * 1.3;
      flake.color = snow.withValues(alpha: 0.25 + random.nextDouble() * 0.45);
      canvas.drawCircle(Offset(x + drift, y), radius, flake);
    }

    // 5. The finale: the snow thickens for one breath, then settles.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTRB(0, 0, w, h),
        Paint()..color = snow.withValues(alpha: 0.05 * (1 - burst)),
      );
    }
  }
}
