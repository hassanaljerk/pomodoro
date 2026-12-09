import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A jar of fireflies on a shelf.
///
/// Each firefly is seeded with its own orbit and blink phase, so the swarm
/// never repeats and the jar looks inhabited rather than scripted. They drift
/// faster in the middle of the phase and settle at the end, when the last one
/// brightens and holds. On a break the jar is dim, with only the glass catching
/// light.
class FirefliesJarScene extends Scene {
  const FirefliesJarScene();

  @override
  String get id => 'fireflies_jar';

  @override
  String name(SceneLabels l10n) => l10n.sceneFirefliesJar;

  @override
  double get thumbnailProgress => 0.6;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double jarW = math.min(w * 0.34, h * 0.26);
    final double jarH = jarW * 1.34;
    final double jarLeft = (w - jarW) / 2;
    final double jarTop = h * 0.46;
    final Rect jar = Rect.fromLTWH(jarLeft, jarTop, jarW, jarH);

    // 1. The shelf: one hairline under the jar.
    canvas.drawLine(
      Offset(w * 0.24, jar.bottom + 2),
      Offset(w * 0.76, jar.bottom + 2),
      Paint()
        ..color = ink.withValues(alpha: 0.20)
        ..strokeWidth = 1,
    );

    // 2. The glass: a rounded body with a slight shoulder, plus the lid.
    final RRect body = RRect.fromRectAndCorners(
      jar,
      topLeft: Radius.circular(jarW * 0.16),
      topRight: Radius.circular(jarW * 0.16),
      bottomLeft: Radius.circular(jarW * 0.22),
      bottomRight: Radius.circular(jarW * 0.22),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink.withValues(alpha: dark ? 0.40 : 0.26),
    );
    canvas.drawRRect(
      body,
      Paint()..color = ink.withValues(alpha: dark ? 0.06 : 0.03),
    );

    final double lidW = jarW * 0.52;
    final Rect lid = Rect.fromLTWH(
      jar.center.dx - lidW / 2,
      jarTop - jarH * 0.055,
      lidW,
      jarH * 0.055,
    );
    canvas.drawRect(lid, Paint()..color = ink.withValues(alpha: dark ? 0.45 : 0.20));
    canvas.drawRect(
      lid,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: dark ? 0.55 : 0.28),
    );

    // 3. One highlight down the left wall, so the glass reads as glass.
    canvas.drawLine(
      Offset(jar.left + jarW * 0.14, jar.top + jarH * 0.16),
      Offset(jar.left + jarW * 0.14, jar.bottom - jarH * 0.18),
      Paint()
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = ink.withValues(alpha: dark ? 0.16 : 0.08),
    );

    // 4. The fireflies.
    final int count = state.particleBudget >= 100 ? 12 : 7;
    final math.Random random = math.Random(state.seed ^ 0x11FE);
    // They are liveliest a third of the way in, and calm at both ends.
    final double energy = 0.35 + 0.65 * math.sin(math.pi * p);
    final double gather = p > 0.94 ? (p - 0.94) / 0.06 : 0.0;
    // Two paints reused by every fly: the swarm redraws each frame.
    final Paint halo = Paint();
    final Paint dot = Paint();

    for (int i = 0; i < count; i++) {
      final double bx = jar.left + jarW * (0.20 + 0.60 * random.nextDouble());
      final double by = jar.top + jarH * (0.16 + 0.68 * random.nextDouble());
      final double orbit = jarW * (0.05 + 0.09 * random.nextDouble());
      final double speed = 0.6 + random.nextDouble() * 0.9;
      final double blink = random.nextDouble() * math.pi * 2;

      double x = bx + math.cos(p * math.pi * 2 * speed * energy + blink) * orbit;
      double y = by +
          math.sin(p * math.pi * 2 * speed * energy + blink * 1.7) * orbit * 0.7;

      // At the end they drift toward the middle and hold there.
      x = x + (jar.center.dx - x) * gather * 0.7;
      y = y + (jar.center.dy - y) * gather * 0.7;

      final double pulse =
          0.45 + 0.55 * (0.5 + 0.5 * math.sin(p * math.pi * 14 * speed + blink));
      final double alpha = (state.isBreak ? 0.12 : 0.30 + 0.55 * pulse) * (1 - 0.35 * gather);
      final Color glow = state.isBreak
          ? accent.withValues(alpha: alpha * 0.5)
          : accent.withValues(alpha: alpha);

      // Halo, then body: two circles read as light without a shader.
      halo.color = glow.withValues(alpha: alpha * 0.18);
      dot.color = glow;
      canvas.drawCircle(Offset(x, y), jarW * 0.045, halo);
      canvas.drawCircle(Offset(x, y), jarW * 0.014, dot);
    }

    // 5. The finale: the brightest one holds at the centre.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.94) / 0.06).clamp(0.0, 1.0);
      canvas.drawCircle(
        jar.center,
        jarW * 0.02,
        Paint()..color = accent.withValues(alpha: 0.85 * burst),
      );
      canvas.drawCircle(
        jar.center,
        jarW * (0.03 + 0.16 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.35 * (1 - burst)),
      );
    }
  }
}
