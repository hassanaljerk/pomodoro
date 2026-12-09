import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// The water climbs the screen for the length of the phase.
///
/// Three surface lines, each on its own sine, ride a fill that rises with the
/// clock; a gauge on the edge marks how far it has come. On a break the tide is
/// high and the surface is nearly still.
class RisingTideScene extends Scene {
  const RisingTideScene();

  @override
  String get id => 'rising_tide';

  @override
  String name(SceneLabels l10n) => l10n.sceneRisingTide;

  @override
  double get thumbnailProgress => 0.58;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double low = h * 0.86;
    final double high = h * 0.44;
    final double level =
        state.isBreak ? high : low - (low - high) * Curves.easeInOut.transform(p);

    final double calm = state.isBreak || !state.running ? 0.25 : 1;

    // 1. The body of water. The gradient is anchored to the tide's high-water
    // band, not to the moving surface, so it can be cached per size.
    final Rect water = Rect.fromLTRB(0, level, w, h);
    canvas.drawRect(
      water,
      cache.get<Paint>(
        'body',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              accent.withValues(alpha: 0.22),
              accent.withValues(alpha: 0.05),
            ],
          ).createShader(Rect.fromLTRB(0, high, w, h)),
      ),
    );

    // 2. Three surface lines: the tide does not arrive in one piece.
    for (int i = 0; i < 3; i++) {
      final double amplitude = h * (0.006 + 0.004 * i) * calm;
      final double phase = p * math.pi * (4 + i * 3) + i * 1.4;
      final Path surface = Path()..moveTo(0, level + i * 2.0);
      for (double x = 0; x <= w; x += 8) {
        surface.lineTo(
          x,
          level +
              i * 2.0 +
              math.sin(x / w * math.pi * (2 + i) + phase) * amplitude,
        );
      }
      canvas.drawPath(
        surface,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 0 ? 1.6 : 1
          ..color = accent.withValues(alpha: i == 0 ? 0.85 : 0.40 - i * 0.08),
      );
    }

    // 3. Foam: short dashes on the leading crest, thinning as it calms.
    final math.Random random = math.Random(state.seed ^ 0x71DE);
    final int foam = (6 * calm).round();
    // One paint for every dash: this runs every frame, so it must not allocate
    // inside the loop.
    final Paint foamPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.28 : 0.45)
      ..strokeWidth = 1;
    for (int i = 0; i < foam; i++) {
      final double x = random.nextDouble() * w;
      final double y = level + math.sin(x / w * math.pi * 2 + p * 8) * h * 0.006;
      canvas.drawLine(Offset(x, y), Offset(x + w * 0.02, y), foamPaint);
    }

    // 4. The gauge: a hairline with five marks and a travelling pointer.
    final double gaugeX = w - w * 0.06;
    canvas.drawLine(
      Offset(gaugeX, low),
      Offset(gaugeX, high - h * 0.02),
      Paint()
        ..color = ink.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );
    for (int i = 0; i <= 4; i++) {
      final double y = low - (low - high + h * 0.02) * i / 4;
      canvas.drawLine(
        Offset(gaugeX - w * 0.012, y),
        Offset(gaugeX, y),
        Paint()
          ..color = ink.withValues(alpha: 0.22)
          ..strokeWidth = 1,
      );
    }
    canvas.drawLine(
      Offset(gaugeX - w * 0.022, level),
      Offset(gaugeX + w * 0.004, level),
      Paint()
        ..color = accent
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.square,
    );

    // 5. The finale: one long ripple leaves the surface.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.42, level + h * 0.03),
          width: w * (0.2 + 0.6 * burst),
          height: h * 0.03 * (1 + burst),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.45 * (1 - burst)),
      );
    }
  }
}
