import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pomodoro/features/scenes/domain/scene.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The sun crosses the sky for the length of the phase.
///
/// It rises at the left edge, passes overhead and sets at the right, warming as
/// it climbs and cooling as it falls, with its light lying on the water in a
/// broken column. On a break the sun sits low and still, the sky already cool.
class SunJourneyScene extends Scene {
  const SunJourneyScene();

  @override
  String get id => 'sun_journey';

  @override
  String name(AppLocalizations l10n) => l10n.sceneSunJourney;

  @override
  double get thumbnailProgress => 0.38;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0.94 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;

    final double horizon = h * 0.76;
    final double cx = w / 2;
    final double radius = math.min(w * 0.44, h * 0.34);

    // The arc: pi at the left horizon, 0 at the right.
    final double angle = math.pi * (1 - p);
    final double sunX = cx + radius * math.cos(angle);
    final double sunY = horizon - radius * math.sin(angle);

    // Dawn, noon and dusk, blended by how high the sun is.
    final double height = math.sin(angle).clamp(0.0, 1.0);
    final Color dawn = const Color(0xFFFFB877);
    final Color noon = const Color(0xFFFFF1C2);
    final Color sun = Color.lerp(dawn, noon, height)!;

    // 1. Sky: warm at the sun's height, cool at the top.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'sky',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              state.tokens.accent.withValues(alpha: 0.02),
              sun.withValues(alpha: dark ? 0.16 : 0.12),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. Glow: three translucent discs, no blur in the hot path.
    for (int i = 3; i >= 1; i--) {
      canvas.drawCircle(
        Offset(sunX, sunY),
        w * 0.055 * (1 + i * 0.85),
        Paint()..color = sun.withValues(alpha: 0.05 * (4 - i) / 3),
      );
    }

    // 3. The disc, with a hairline rim so it reads as a drawn object.
    canvas.drawCircle(
      Offset(sunX, sunY),
      w * 0.055,
      Paint()..color = sun.withValues(alpha: 0.92),
    );
    canvas.drawCircle(
      Offset(sunX, sunY),
      w * 0.055,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF000000).withValues(alpha: 0.10),
    );

    // 4. Two flat clouds, drifting a little faster than the sun.
    final math.Random random = math.Random(state.seed ^ 0x5C10);
    for (int i = 0; i < 2; i++) {
      final double baseY = horizon - h * (0.34 + 0.10 * i);
      final double drift = (p * (0.06 + 0.03 * i) + random.nextDouble()) % 1;
      final double barW = w * (0.20 + 0.10 * i);
      final double x = (drift * (w + barW)) - barW;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseY, barW, h * 0.010),
          const Radius.circular(2),
        ),
        Paint()
          ..color = state.tokens.ink.withValues(alpha: dark ? 0.10 : 0.07),
      );
    }

    // 5. The water: a flat fill, then the horizon hairline on top of it.
    final Rect water = Rect.fromLTRB(0, horizon, w, h);
    canvas.drawRect(
      water,
      Paint()..color = state.tokens.accent.withValues(alpha: 0.10),
    );

    // 6. The sun's reflection: three broken bars under it, thinning downward.
    final Paint shine = Paint()
      ..color = sun.withValues(alpha: 0.30)
      ..strokeCap = StrokeCap.square;
    for (int i = 0; i < 3; i++) {
      final double y = horizon + h * (0.018 + 0.030 * i);
      final double wobble =
          math.sin(p * math.pi * 6 + i * 1.7) * w * 0.012;
      final double half = w * (0.045 - 0.010 * i);
      canvas.drawLine(
        Offset(sunX - half + wobble, y),
        Offset(sunX + half + wobble, y),
        shine..strokeWidth = 2 - i * 0.5,
      );
    }

    canvas.drawLine(
      Offset(0, horizon),
      Offset(w, horizon),
      cache.get<Paint>(
        'horizon',
        () => Paint()
          ..color = state.tokens.ink.withValues(alpha: 0.20)
          ..strokeWidth = 1,
      ),
    );

    // 7. The finale: the sun touches the water and the line brightens.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(w * 0.18, horizon),
        Offset(w * 0.82, horizon),
        Paint()
          ..color = sun.withValues(alpha: 0.55 * burst)
          ..strokeWidth = 1,
      );
    }
  }
}
