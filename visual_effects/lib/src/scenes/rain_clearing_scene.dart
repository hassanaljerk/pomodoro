import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// Rain that thins out as the phase runs, until the sky opens.
///
/// The drops are seeded and fall on their own offsets, so the shower never
/// repeats; the count follows the clock. Puddles darken at the bottom and a
/// warm break in the cloud grows from the corner. On a break it is already dry.
class RainClearingScene extends Scene {
  const RainClearingScene();

  @override
  String get id => 'rain_clearing';

  @override
  String name(SceneLabels l10n) => l10n.sceneRainClearing;

  @override
  double get thumbnailProgress => 0.72;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double floorY = h * 0.82;

    // 1. The cloud: a heavy wash at the top that lightens as it clears.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'cloud',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ink.withValues(alpha: dark ? 0.16 : 0.07),
              ink.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. The break: warm light growing from the upper corner.
    final Rect sun = Rect.fromCircle(
      center: Offset(w * 0.80, h * 0.18),
      radius: w * (0.20 + 0.55 * p),
    );
    canvas.drawRect(
      sun,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD79A).withValues(alpha: (0.06 + 0.22 * p) * (dark ? 1 : 0.8)),
            const Color(0xFFFFD79A).withValues(alpha: 0),
          ],
        ).createShader(sun),
    );

    // 3. The rain: fewer drops every second, each on its own offset.
    final int drops = (state.particleBudget * 0.55 * (1 - p)).round();
    final math.Random random = math.Random(state.seed ^ 0x2A17);
    final Paint rain = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < drops; i++) {
      final double x = random.nextDouble() * (w + 40) - 20;
      final double offset = random.nextDouble();
      final double length = h * (0.020 + random.nextDouble() * 0.030);
      final double travel = (offset + p * 2.6) % 1;
      final double y = travel * (h + length) - length;
      rain.color = ink.withValues(alpha: (dark ? 0.30 : 0.22) * (0.35 + 0.65 * (1 - p)));
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 3, y + length),
        rain,
      );
    }

    // 4. The ground and its puddles.
    canvas.drawLine(
      Offset(0, floorY),
      Offset(w, floorY),
      cache.get<Paint>(
        'floor',
        () => Paint()
          ..color = ink.withValues(alpha: 0.22)
          ..strokeWidth = 1,
      ),
    );
    final math.Random puddleSeed = math.Random(state.seed ^ 0x9B3);
    for (int i = 0; i < 3; i++) {
      final double cx = w * (0.16 + 0.34 * i) + puddleSeed.nextDouble() * w * 0.05;
      final double width = w * (0.10 + puddleSeed.nextDouble() * 0.10);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, floorY + h * 0.020),
          width: width * (0.7 + 0.3 * p),
          height: h * 0.012,
        ),
        Paint()..color = accent.withValues(alpha: 0.10 + 0.16 * p),
      );
    }

    // 5. The finale: one last drop falls into the nearest puddle.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5, floorY + h * 0.02),
          width: w * 0.05 * (1 + burst * 3),
          height: h * 0.006 * (1 + burst * 2),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.5 * (1 - burst)),
      );
    }
  }
}
