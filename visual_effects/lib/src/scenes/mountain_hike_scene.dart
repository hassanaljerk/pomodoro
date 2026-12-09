import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A ridge line and a switchback trail with one walker on it.
///
/// The trail is a polyline, so the walker moves at a constant pace in real
/// distance rather than in screen space. Everything behind the walker is drawn
/// in the mode colour; ahead of it is a hairline. A flag waits at the summit
/// and is planted when the phase ends. On a break the walker rests at the top.
class MountainHikeScene extends Scene {
  const MountainHikeScene();

  @override
  String get id => 'mountain_hike';

  @override
  String name(SceneLabels l10n) => l10n.sceneMountainHike;

  @override
  double get thumbnailProgress => 0.55;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 1 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double ridgeY = h * 0.72;

    // 1. A far ridge, drawn first and quieter than the near one.
    final Path far = Path()..moveTo(0, ridgeY);
    for (double x = 0; x <= w; x += 12) {
      final double t = x / w;
      far.lineTo(
        x,
        ridgeY -
            h * (0.10 + 0.06 * math.sin(t * math.pi * 1.6 + 1.2)) -
            h * 0.05 * math.sin(t * math.pi * 4.1),
      );
    }
    far
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = ink.withValues(alpha: dark ? 0.10 : 0.05));

    // 2. The near mountain: one summit, straight flanks.
    final Offset summit = Offset(w * 0.60, h * 0.30);
    final Path near = Path()
      ..moveTo(-w * 0.05, h)
      ..lineTo(w * 0.02, h * 0.80)
      ..lineTo(summit.dx, summit.dy)
      ..lineTo(w * 0.86, h * 0.74)
      ..lineTo(w * 1.05, h)
      ..close();
    canvas.drawPath(near, Paint()..color = ink.withValues(alpha: dark ? 0.26 : 0.09));
    canvas.drawPath(
      near,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: dark ? 0.30 : 0.14),
    );

    // 3. The trail: a switchback polyline from the left foot to the summit.
    final List<Offset> trail = <Offset>[
      Offset(w * 0.10, h * 0.86),
      Offset(w * 0.34, h * 0.78),
      Offset(w * 0.18, h * 0.70),
      Offset(w * 0.44, h * 0.61),
      Offset(w * 0.30, h * 0.52),
      Offset(w * 0.52, h * 0.43),
      Offset(w * 0.44, h * 0.36),
      summit,
    ];

    final List<double> lengths = <double>[0];
    for (int i = 1; i < trail.length; i++) {
      lengths.add(lengths[i - 1] + (trail[i] - trail[i - 1]).distance);
    }
    final double total = lengths.last;
    final double walked = total * p;

    // 4. Walked part in the accent, ahead of it a hairline.
    final Path ahead = Path()..moveTo(trail.first.dx, trail.first.dy);
    for (int i = 1; i < trail.length; i++) {
      ahead.lineTo(trail[i].dx, trail[i].dy);
    }
    canvas.drawPath(
      ahead,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: dark ? 0.20 : 0.14),
    );

    final Path behind = Path()..moveTo(trail.first.dx, trail.first.dy);
    Offset walker = trail.first;
    for (int i = 1; i < trail.length; i++) {
      if (lengths[i] <= walked) {
        behind.lineTo(trail[i].dx, trail[i].dy);
        walker = trail[i];
        continue;
      }
      final double span = lengths[i] - lengths[i - 1];
      final double t = span == 0 ? 0 : (walked - lengths[i - 1]) / span;
      walker = Offset.lerp(trail[i - 1], trail[i], t.clamp(0.0, 1.0))!;
      behind.lineTo(walker.dx, walker.dy);
      break;
    }
    canvas.drawPath(
      behind,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = accent.withValues(alpha: 0.85),
    );

    // 5. The flag at the summit, planted as the phase ends.
    final double flag = ((p - 0.94) / 0.06).clamp(0.0, 1.0);
    final double poleH = h * 0.055 * (0.4 + 0.6 * math.min(1.0, p * 1.6));
    canvas.drawLine(
      summit,
      Offset(summit.dx, summit.dy - poleH),
      Paint()
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: 0.45),
    );
    if (flag > 0) {
      final Path pennant = Path()
        ..moveTo(summit.dx, summit.dy - poleH)
        ..lineTo(summit.dx + w * 0.045 * flag, summit.dy - poleH + h * 0.012)
        ..lineTo(summit.dx, summit.dy - poleH + h * 0.024)
        ..close();
      canvas.drawPath(pennant, Paint()..color = accent.withValues(alpha: 0.85));
    }

    // 6. The walker: a dot with a soft halo, so it reads at thumbnail size.
    canvas.drawCircle(
      walker,
      5,
      Paint()..color = accent.withValues(alpha: 0.16),
    );
    canvas.drawCircle(walker, 2.2, Paint()..color = accent);

    // 7. Two low clouds that drift with the clock.
    final Paint cloud = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ink.withValues(alpha: dark ? 0.16 : 0.10);
    for (int i = 0; i < 2; i++) {
      final double baseY = h * (0.14 + 0.08 * i);
      final double drift = ((p * 0.4 + i * 0.5) % 1) * w * 1.2 - w * 0.1;
      final double len = w * (0.16 + 0.05 * i);
      canvas.drawLine(Offset(drift, baseY), Offset(drift + len, baseY), cloud);
      canvas.drawLine(
        Offset(drift + len * 0.2, baseY - 3),
        Offset(drift + len * 0.7, baseY - 3),
        cloud,
      );
    }

    // 8. The finale: a ring at the summit, once the flag is up.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.94) / 0.06).clamp(0.0, 1.0);
      canvas.drawCircle(
        summit,
        h * 0.02 + h * 0.05 * burst,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.45 * (1 - burst)),
      );
    }
  }
}
