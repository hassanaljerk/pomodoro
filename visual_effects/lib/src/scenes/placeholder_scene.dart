import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// The scene that ships with the engine.
///
/// A disc sinks toward a hairline horizon while the phase runs, and the water
/// below the line rises with it. It uses only the mode accent and the ink, so it
/// is legible in every skin and never fights the dial on top of it.
class PlaceholderScene extends Scene {
  const PlaceholderScene();

  @override
  String get id => 'placeholder';

  @override
  String name(SceneLabels l10n) => l10n.background;

  @override
  double get thumbnailProgress => 0.55;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double horizon = h * 0.70;
    final double radius = w * 0.17;
    final double centreY = h * 0.16 + (horizon - h * 0.16 - radius) * p;

    // The water: a soft accent wash whose surface rises with progress.
    final double surface = horizon - h * 0.12 * p;
    final Rect water = Rect.fromLTRB(0, surface, w, h);
    canvas.drawRect(
      water,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0.02),
          ],
        ).createShader(water),
    );

    // The disc, with a thin ring that only appears in the last moments.
    canvas.drawCircle(
      Offset(w / 2, centreY),
      radius,
      Paint()..color = accent.withValues(alpha: 0.20),
    );
    if (state.isFinale) {
      final double burst = (p - 0.92) / 0.08;
      canvas.drawCircle(
        Offset(w / 2, centreY),
        radius * (1 + 0.5 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.5 * (1 - burst)),
      );
    }

    // The horizon: one hairline, the only hard edge in the picture. It does not
    // depend on progress, so it is built once per size.
    canvas.drawLine(
      Offset(0, horizon),
      Offset(w, horizon),
      cache.get<Paint>('horizon', () => Paint()
        ..color = ink.withValues(alpha: 0.22)
        ..strokeWidth = 1),
    );

    // A tick on the horizon marks the water line, so the fill has a scale.
    final double markX = w * 0.5 + math.sin(p * math.pi * 2) * w * 0.16;
    canvas.drawLine(
      Offset(markX, horizon - 4),
      Offset(markX, horizon + 4),
      Paint()
        ..color = accent.withValues(alpha: 0.6)
        ..strokeWidth = 1,
    );
  }
}
