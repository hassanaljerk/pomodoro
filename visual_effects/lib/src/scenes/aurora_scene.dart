import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// Aurora ribbons over a dark ridge.
///
/// Three bands are built from sine curves and filled with a vertical gradient,
/// so they glow at the top edge and dissolve downward. Their hues are taken from
/// the mode colour and rotated, which keeps the scene tied to the skin instead
/// of importing a second palette. They drift with the clock, so no two phases
/// look alike. On a break the sky is still and the bands hang low.
class AuroraScene extends Scene {
  const AuroraScene();

  @override
  String get id => 'aurora';

  @override
  String name(SceneLabels l10n) => l10n.sceneAurora;

  @override
  double get thumbnailProgress => 0.6;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0.35 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final HSLColor base = HSLColor.fromColor(accent);
    final List<Color> bands = <Color>[
      base.withHue((base.hue + 22) % 360).withSaturation(0.55).toColor(),
      base.toColor(),
      base.withHue((base.hue + 300) % 360).withSaturation(0.50).toColor(),
    ];
    final double strength = dark ? 1.0 : 0.55;

    // 1. The sky: a deep wash, heavier at the top.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'sky',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ink.withValues(alpha: dark ? 0.20 : 0.05),
              ink.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. A few stars, only in the dark, above the ridge.
    if (dark) {
      final math.Random random = math.Random(state.seed ^ 0x7A11);
      final int stars = (state.particleBudget * 0.18).round();
      final Paint star = Paint();
      for (int i = 0; i < stars; i++) {
        final double x = random.nextDouble() * w;
        final double y = random.nextDouble() * h * 0.58;
        final double twinkle = 0.5 + 0.5 * math.sin(p * math.pi * 7 + i * 1.3);
        star.color = ink.withValues(alpha: 0.16 + 0.34 * twinkle);
        canvas.drawCircle(Offset(x, y), 0.8, star);
      }
    }

    // 3. The ribbons, back to front.
    final double ridgeY = h * 0.78;
    for (int i = 0; i < bands.length; i++) {
      final double phase = p * math.pi * 2 * (0.6 + 0.25 * i) + i * 1.7;
      final double baseY = h * (0.16 + 0.10 * i) + math.sin(phase) * h * 0.02;
      final double amp = h * (0.035 + 0.015 * i);
      final double thickness = h * (0.16 - 0.03 * i);

      final Path band = Path()..moveTo(-10, baseY);
      for (double x = -10; x <= w + 10; x += 8) {
        band.lineTo(
          x,
          baseY +
              math.sin(x / w * math.pi * (2.2 + i * 0.7) + phase) * amp +
              math.sin(x / w * math.pi * 6.1 + phase * 1.3) * amp * 0.35,
        );
      }
      // Close the band downward with a softer curve, so it fades into the sky.
      for (double x = w + 10; x >= -10; x -= 8) {
        band.lineTo(
          x,
          baseY +
              thickness +
              math.sin(x / w * math.pi * (1.6 + i * 0.5) - phase * 0.8) * amp * 0.8,
        );
      }
      band.close();

      final Rect box = Rect.fromLTRB(0, baseY - amp, w, baseY + thickness + amp);
      canvas.drawPath(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              bands[i].withValues(alpha: 0.20 * strength),
              bands[i].withValues(alpha: 0.06 * strength),
              bands[i].withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.55, 1],
          ).createShader(box),
      );

      // The bright edge at the top of each band is what sells the aurora.
      final Path edge = Path();
      for (double x = -10; x <= w + 10; x += 8) {
        final double y = baseY +
            math.sin(x / w * math.pi * (2.2 + i * 0.7) + phase) * amp +
            math.sin(x / w * math.pi * 6.1 + phase * 1.3) * amp * 0.35;
        if (x <= -10 + 8) {
          edge.moveTo(x, y);
        } else {
          edge.lineTo(x, y);
        }
      }
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = bands[i].withValues(alpha: 0.34 * strength),
      );
    }

    // 4. The ridge: a single dark curve, the only solid shape in the frame.
    final Path ridge = Path()..moveTo(0, ridgeY);
    for (double x = 0; x <= w; x += 12) {
      ridge.lineTo(
        x,
        ridgeY - math.sin(x / w * math.pi * 1.4 + 0.4) * h * 0.05,
      );
    }
    ridge
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ridge, Paint()..color = ink.withValues(alpha: dark ? 0.55 : 0.20));

    // 5. The finale: one arc flares across the sky.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.90) / 0.10).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 1.10), radius: h * 0.86),
        math.pi * 1.12,
        math.pi * 0.76,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.30 * (1 - burst)),
      );
    }
  }
}
