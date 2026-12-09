import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A cup seen from above, cooling.
///
/// The steam is three curls that thin out as the phase runs and are gone by the
/// end, when the surface is still and only the ring of the cup is left. On a
/// break the coffee is cold: no steam at all.
class CoolingCoffeeScene extends Scene {
  const CoolingCoffeeScene();

  @override
  String get id => 'cooling_coffee';

  @override
  String name(SceneLabels l10n) => l10n.sceneCoolingCoffee;

  @override
  double get thumbnailProgress => 0.30;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final Offset centre = Offset(w / 2, h * 0.66);
    final double cupR = math.min(w * 0.20, h * 0.13);

    // 1. The saucer: one ring, no fill.
    canvas.drawCircle(
      centre,
      cupR * 1.32,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: 0.16),
    );

    // 2. The cup wall.
    canvas.drawCircle(
      centre,
      cupR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink.withValues(alpha: 0.34),
    );

    // 3. The coffee: a warm disc, lighter at the rim where it catches light.
    final Color coffee = dark ? const Color(0xFF6B4226) : const Color(0xFF8A5A34);
    canvas.drawCircle(
      centre,
      cupR * 0.88,
      Paint()..color = coffee.withValues(alpha: 0.85),
    );
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: cupR * 0.74),
      -math.pi * 0.85,
      math.pi * 0.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFE7C9).withValues(alpha: dark ? 0.16 : 0.28),
    );

    // 4. Steam: three curls rising from the surface, fading as it cools.
    final double heat = (1 - p * 1.25).clamp(0.0, 1.0);
    if (heat > 0.02 && !state.isBreak) {
      final math.Random random = math.Random(state.seed ^ 0x0C0F);
      for (int i = 0; i < 3; i++) {
        final double baseX = centre.dx + (i - 1) * cupR * 0.42;
        final double rise = h * 0.16;
        final double sway = math.sin(p * math.pi * 5 + i * 1.9) * w * 0.016;
        final double top = centre.dy - cupR - rise * (0.55 + 0.45 * heat);

        final Path curl = Path()..moveTo(baseX, centre.dy - cupR * 0.86);
        const int segments = 3;
        for (int s = 1; s <= segments; s++) {
          final double t = s / segments;
          final double y = centre.dy - cupR * 0.86 + (top - (centre.dy - cupR * 0.86)) * t;
          final double x = baseX + sway * math.sin(t * math.pi) * (s.isEven ? 1 : 0.4);
          curl.quadraticBezierTo(
            x + (s.isEven ? 1 : -1) * w * 0.012,
            y + rise * 0.10,
            x,
            y,
          );
        }

        canvas.drawPath(
          curl,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFFFFFFF)
                .withValues(alpha: 0.20 * heat * (0.6 + 0.4 * random.nextDouble())),
        );
      }
    }

    // 5. A ripple left on the surface: the last thing to move.
    final double ripple = (0.4 + 0.6 * math.sin(p * math.pi * 3)).abs();
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: cupR * 0.46),
      0,
      math.pi * 2 * ripple,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.18 * (1 - p)),
    );

    // 6. The finale: the last wisp leaves.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(centre.dx, centre.dy - cupR * 1.6),
        cupR * (0.10 + 0.30 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.30 * (1 - burst)),
      );
    }
  }
}
