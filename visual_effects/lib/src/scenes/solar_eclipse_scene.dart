import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// The moon crossing the sun, reaching totality exactly as the phase ends.
///
/// The sun is a flat disc in the mode colour; the moon is a disc in the
/// background colour, so it occludes rather than blends. The corona is a
/// gradient ring whose strength follows the coverage, stars fade in as the light
/// goes, and the horizon keeps one hairline so the scene has a floor. On a break
/// the eclipse is over and the sun is whole again.
class SolarEclipseScene extends Scene {
  const SolarEclipseScene();

  @override
  String get id => 'solar_eclipse';

  @override
  String name(SceneLabels l10n) => l10n.sceneSolarEclipse;

  @override
  double get thumbnailProgress => 0.8;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;
    final Color sky = state.tokens.background;

    final Offset sun = Offset(w * 0.5, h * 0.52);
    final double r = math.min(w * 0.20, h * 0.14);

    // Coverage: nothing at the start, total at the very end.
    final double coverage = Curves.easeInOut.transform(
      ((p - 0.05) / 0.95).clamp(0.0, 1.0),
    );

    // 1. The sky: a wash that deepens as the light goes.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'sky',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ink.withValues(alpha: dark ? 0.14 : 0.06),
              ink.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. The stars, only once the sun is nearly gone.
    final double starAlpha = ((coverage - 0.72) / 0.28).clamp(0.0, 1.0);
    if (starAlpha > 0) {
      final math.Random random = math.Random(state.seed ^ 0x3C1E);
      final int stars = (state.particleBudget * 0.22).round();
      final Paint star = Paint();
      for (int i = 0; i < stars; i++) {
        final double x = random.nextDouble() * w;
        final double y = random.nextDouble() * h * 0.72;
        if ((Offset(x, y) - sun).distance < r * 2.6) continue;
        final double twinkle = 0.5 + 0.5 * math.sin(p * math.pi * 9 + i);
        star.color = ink.withValues(alpha: starAlpha * (0.18 + 0.42 * twinkle));
        canvas.drawCircle(Offset(x, y), 0.9, star);
      }
    }

    // 3. The corona: a ring of light that swells toward totality.
    final double corona = math.pow(coverage, 2.2).toDouble();
    if (corona > 0.01) {
      final Rect halo = Rect.fromCircle(center: sun, radius: r * (1.5 + 0.7 * corona));
      canvas.drawRect(
        halo,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              accent.withValues(alpha: 0.32 * corona),
              accent.withValues(alpha: 0.10 * corona),
              accent.withValues(alpha: 0),
            ],
            stops: const <double>[0.42, 0.66, 1],
          ).createShader(halo),
      );
    }

    // 4. The sun, then the moon on top of it.
    canvas.drawCircle(sun, r, Paint()..color = accent.withValues(alpha: 0.92));

    // The moon slides in from the leading edge; at p = 1 it is almost centred.
    final double travel = (1 - coverage) * r * 2.9;
    final Offset moon = Offset(sun.dx - travel, sun.dy - travel * 0.10);
    // The moon sits on the same wash the sky has at that height, so it reads as
    // a hole in the light rather than a flat patch.
    final double wash =
        (dark ? 0.14 : 0.06) * (1 - (moon.dy / h).clamp(0.0, 1.0));
    canvas.drawCircle(
      moon,
      r * 1.02,
      Paint()..color = Color.alphaBlend(ink.withValues(alpha: wash), sky),
    );

    // 5. The rim: the last sliver of the sun, and the corona's sharp edge.
    if (coverage > 0.55 && coverage < 0.995) {
      canvas.drawCircle(
        sun,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = accent.withValues(alpha: 0.55 + 0.45 * coverage),
      );
    }
    if (coverage > 0.90) {
      canvas.drawCircle(
        sun,
        r * 1.04,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFFFF3D0).withValues(alpha: 0.30 * corona),
      );
    }

    // 6. The horizon: one hairline, with a thin band of light above it.
    final double horizon = h * 0.80;
    canvas.drawRect(
      Rect.fromLTRB(0, horizon - h * 0.03, w, horizon),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            accent.withValues(alpha: 0.05 * (1 - coverage)),
            accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTRB(0, horizon - h * 0.03, w, horizon)),
    );
    canvas.drawLine(
      Offset(0, horizon),
      Offset(w, horizon),
      Paint()
        ..color = ink.withValues(alpha: 0.22)
        ..strokeWidth = 1,
    );

    // 7. The finale: at totality, one ring leaves the corona.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawCircle(
        sun,
        r * (1.15 + 1.5 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.40 * (1 - burst)),
      );
    }
  }
}
