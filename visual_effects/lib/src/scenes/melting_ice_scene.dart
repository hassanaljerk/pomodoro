import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A block of ice that gives itself up over the phase.
///
/// The block loses height, its corners round off, and the water it leaves
/// spreads into a puddle with a wet rim. Three drips fall on their own rhythm
/// and stop when the block is gone. On a break the block is already a puddle
/// and the water is still, so the scene reads as rest rather than progress.
class MeltingIceScene extends Scene {
  const MeltingIceScene();

  @override
  String get id => 'melting_ice';

  @override
  String name(SceneLabels l10n) => l10n.sceneMeltingIce;

  @override
  double get thumbnailProgress => 0.42;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;

    final Color ice = dark ? const Color(0xFFCFE9F7) : const Color(0xFF7FB6D2);

    // Everything is staged in the lower half: the dial owns the centre.
    final double floorY = h * 0.78;
    final double iceBottom = floorY - h * 0.005;

    // 1. The air: a cold wash at the bottom, warm at the top.
    canvas.drawRect(
      Offset.zero & size,
      cache.get<Paint>(
        'air',
        () => Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              accent.withValues(alpha: 0.03),
              accent.withValues(alpha: 0.10),
            ],
          ).createShader(Offset.zero & size),
      ),
    );

    // 2. The puddle: two ellipses and a rim, wider as the block gives way.
    final double puddleW = w * (0.16 + 0.52 * p);
    final double puddleH = math.max(6.0, h * 0.018 + h * 0.022 * p);
    final Rect puddle = Rect.fromCenter(
      center: Offset(w / 2, floorY),
      width: puddleW,
      height: puddleH,
    );
    canvas.drawOval(puddle, Paint()..color = accent.withValues(alpha: 0.16));
    canvas.drawOval(
      puddle.deflate(puddleH * 0.22),
      Paint()..color = accent.withValues(alpha: 0.12),
    );
    canvas.drawOval(
      puddle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.38),
    );

    // 3. The block. It narrows, shortens and rounds as it melts.
    final double blockW = w * 0.30 * (1 - 0.42 * p);
    final double blockH = blockW * 1.12 * (1 - 0.30 * p);
    final double radius = blockW * (0.05 + 0.30 * p);
    final Rect block = Rect.fromLTRB(
      w / 2 - blockW / 2,
      iceBottom - blockH,
      w / 2 + blockW / 2,
      iceBottom,
    );

    // Its shadow, so it sits on the puddle instead of hovering.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, iceBottom),
        width: blockW * 0.9,
        height: puddleH * 0.5,
      ),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.10),
    );

    final RRect body = RRect.fromRectAndRadius(block, Radius.circular(radius));
    canvas.drawRRect(body, Paint()..color = ice.withValues(alpha: 0.30));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ice.withValues(alpha: 0.85),
    );

    // 4. A facet and a highlight: two flat planes, no gradient shading.
    final Path facet = Path()
      ..moveTo(block.left, block.top + blockH * 0.28)
      ..lineTo(block.left + blockW * 0.52, block.top)
      ..lineTo(block.left + blockW * 0.30, block.top + blockH * 0.62)
      ..close();
    canvas.drawPath(facet, Paint()..color = ice.withValues(alpha: 0.14));

    canvas.drawLine(
      Offset(block.left + blockW * 0.16, block.top + blockH * 0.18),
      Offset(block.left + blockW * 0.16, block.top + blockH * 0.44),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.55 : 0.7)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.square,
    );

    // 5. Two cracks, seeded so they never move.
    final math.Random random = math.Random(state.seed ^ 0x51ED);
    for (int i = 0; i < 2; i++) {
      final double startX = block.left + blockW * (0.55 + 0.25 * random.nextDouble());
      final double startY = block.top + blockH * (0.10 + 0.30 * random.nextDouble());
      canvas.drawPath(
        Path()
          ..moveTo(startX, startY)
          ..lineTo(startX - blockW * 0.10, startY + blockH * 0.18)
          ..lineTo(startX - blockW * 0.02, startY + blockH * 0.34),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = ice.withValues(alpha: 0.45),
      );
    }

    // 6. Drips: each one on its own loop, gone when the block is gone.
    if (p < 0.98) {
      final Paint drip = Paint()..color = ice.withValues(alpha: 0.75);
      for (int i = 0; i < 3; i++) {
        final double offset = (i * 0.37 + state.seed % 7 * 0.05) % 1;
        final double t = (p * 2.4 + offset) % 1;
        final double x = w / 2 + (i - 1) * blockW * 0.26;
        final double y = iceBottom + (floorY - iceBottom) * t;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 2, height: 6),
            const Radius.circular(1),
          ),
          drip,
        );
      }
    }

    // 7. The finale: one ring leaving the puddle.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      canvas.drawOval(
        puddle.inflate(puddleW * 0.16 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.45 * (1 - burst)),
      );
    }
  }
}
