import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A crescent moon that rises over two dark hills while the stars turn.
///
/// Stars are placed from the seed and only their brightness moves, so the sky
/// is the same sky every session. On a break the moon is full and high — the
/// night at its calmest.
class MoonNightScene extends Scene {
  const MoonNightScene();

  @override
  String get id => 'moon_night';

  @override
  String name(SceneLabels l10n) => l10n.sceneMoonNight;

  @override
  double get thumbnailProgress => 0.5;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final Color moon = dark ? const Color(0xFFF2F4FF) : const Color(0xFFB9C0E8);
    final double rise = state.isBreak ? 1 : Curves.easeInOut.transform(p);

    // 1. The sky: a cool wash from the top, deeper at the bottom.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'sky',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              accent.withValues(alpha: 0.06),
              ink.withValues(alpha: dark ? 0.10 : 0.04),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. Stars: seeded, twinkling on their own phases.
    final math.Random random = math.Random(state.seed ^ 0x5701);
    final int count = (state.particleBudget * 0.28).round();
    final Paint star = Paint();
    for (int i = 0; i < count; i++) {
      final double x = random.nextDouble() * w;
      final double y = random.nextDouble() * h * 0.62;
      final double base = 0.20 + random.nextDouble() * 0.55;
      final double phase = random.nextDouble() * math.pi * 2;
      final double twinkle = state.reduceMotion
          ? 1
          : 0.65 + 0.35 * math.sin(p * math.pi * 6 + phase);
      star.color = moon.withValues(alpha: (base * twinkle).clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), 0.9 + random.nextDouble() * 0.9, star);
    }

    // 3. The moon: rises from behind the hills to the upper third.
    final double radius = w * 0.085;
    final Offset centre = Offset(
      w * 0.62,
      h * 0.70 - h * 0.30 * rise,
    );

    final Rect glow = Rect.fromCircle(center: centre, radius: radius * 3.4);
    canvas.drawRect(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            moon.withValues(alpha: dark ? 0.14 : 0.10),
            moon.withValues(alpha: 0),
          ],
        ).createShader(glow),
    );

    if (state.isBreak) {
      canvas.drawCircle(centre, radius, Paint()..color = moon.withValues(alpha: 0.92));
    } else {
      // A crescent: one disc with another bitten out of it. Even-odd filling
      // does the subtraction without a second path operation.
      final Path crescent = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: centre, radius: radius))
        ..addOval(
          Rect.fromCircle(
            center: centre + Offset(radius * 0.62, -radius * 0.20),
            radius: radius * 0.92,
          ),
        );
      canvas.drawPath(crescent, Paint()..color = moon.withValues(alpha: 0.92));
    }

    // 4. Two hills, the nearer one darker.
    void hill(double baseY, double height, double offset, double alpha) {
      final Path path = Path()..moveTo(0, h);
      path.lineTo(0, baseY);
      for (double x = 0; x <= w; x += 12) {
        path.lineTo(
          x,
          baseY -
              math.sin((x / w + offset) * math.pi * 1.6) * height -
              math.sin((x / w + offset) * math.pi * 3.1) * height * 0.35,
        );
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = ink.withValues(alpha: alpha));
    }

    hill(h * 0.78, h * 0.05, 0.0, dark ? 0.16 : 0.07);
    hill(h * 0.86, h * 0.04, 0.35, dark ? 0.24 : 0.10);

    // 5. The finale: a shooting star crosses once.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      final Offset from = Offset(w * (0.10 + 0.55 * burst), h * 0.10 + h * 0.06 * burst);
      canvas.drawLine(
        from,
        from - Offset(w * 0.10, h * 0.02),
        Paint()
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = moon.withValues(alpha: 0.75 * (1 - burst)),
      );
    }
  }
}
