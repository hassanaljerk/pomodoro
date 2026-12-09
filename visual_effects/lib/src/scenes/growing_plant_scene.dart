import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A seedling that grows a stem, two leaves and, at the very end, a flower.
///
/// Growth is eased, so the plant shoots up early and slows as it matures. The
/// stem sways a little while the phase runs and holds still on a break, when
/// the plant is already full-grown.
class GrowingPlantScene extends Scene {
  const GrowingPlantScene();

  @override
  String get id => 'growing_plant';

  @override
  String name(SceneLabels l10n) => l10n.sceneGrowingPlant;

  @override
  double get thumbnailProgress => 0.66;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color ink = state.tokens.ink;
    final Color accent = state.tokens.accent;

    final Color stem = dark ? const Color(0xFF7FC79B) : const Color(0xFF3F8A63);
    final double soilY = h * 0.80;
    final double maxHeight = h * 0.34;

    final double growth = state.isBreak ? 1 : Curves.easeOutCubic.transform(p);
    final double sway = state.running && !state.isBreak
        ? math.sin(p * math.pi * 6) * w * 0.012 * growth
        : 0;

    // 1. Soil: a band and a hairline, the only ground in the picture.
    canvas.drawRect(
      Rect.fromLTRB(0, soilY, w, h),
      Paint()..color = ink.withValues(alpha: 0.06),
    );
    canvas.drawLine(
      Offset(0, soilY),
      Offset(w, soilY),
      cache.get<Paint>(
        'soil',
        () => Paint()
          ..color = ink.withValues(alpha: 0.22)
          ..strokeWidth = 1,
      ),
    );

    // 2. The mound the seed sits in.
    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - w * 0.10, soilY)
        ..quadraticBezierTo(w / 2, soilY - h * 0.020, w / 2 + w * 0.10, soilY)
        ..close(),
      Paint()..color = ink.withValues(alpha: 0.10),
    );

    final double topY = soilY - maxHeight * growth;
    final Offset tip = Offset(w / 2 + sway, topY);

    // 3. The stem: one curve, stroked, no fill.
    canvas.drawPath(
      Path()
        ..moveTo(w / 2, soilY)
        ..quadraticBezierTo(
          w / 2 - sway * 0.6,
          (soilY + topY) / 2,
          tip.dx,
          tip.dy,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = stem,
    );

    // 4. Two leaves, each unfolding once the stem has passed it.
    void leaf(double at, double angle, double length, double width) {
      final double local = ((growth - at) / 0.18).clamp(0.0, 1.0);
      if (local <= 0) return;

      final Offset base = Offset(
        w / 2 + sway * at * 0.5,
        soilY - maxHeight * growth * at,
      );
      final Offset end = base + Offset(math.cos(angle), math.sin(angle)) * length * local;
      final Offset normal =
          Offset(-math.sin(angle), math.cos(angle)) * width * local;
      final Offset mid = Offset.lerp(base, end, 0.5)!;

      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(
            mid.dx + normal.dx,
            mid.dy + normal.dy,
            end.dx,
            end.dy,
          )
          ..quadraticBezierTo(
            mid.dx - normal.dx,
            mid.dy - normal.dy,
            base.dx,
            base.dy,
          )
          ..close(),
        Paint()..color = stem.withValues(alpha: 0.75),
      );
    }

    leaf(0.42, -math.pi * 0.82, w * 0.13, w * 0.035);
    leaf(0.62, -math.pi * 0.18, w * 0.11, w * 0.030);

    // 5. The flower: five petals that open over the last fifth.
    final double bloom =
        state.isBreak ? 1 : ((p - 0.80) / 0.20).clamp(0.0, 1.0);
    if (bloom > 0) {
      final double petal = w * 0.030 * Curves.easeOutBack.transform(bloom);
      for (int i = 0; i < 5; i++) {
        final double angle = -math.pi / 2 + i * math.pi * 2 / 5;
        canvas.drawOval(
          Rect.fromCenter(
            center: tip + Offset(math.cos(angle), math.sin(angle)) * petal * 0.9,
            width: petal * 1.5,
            height: petal * 1.5,
          ),
          Paint()..color = accent.withValues(alpha: 0.75),
        );
      }
      canvas.drawCircle(
        tip,
        petal * 0.55,
        Paint()..color = dark ? const Color(0xFFFFE9B0) : const Color(0xFFB07A2A),
      );
    } else if (growth > 0.1) {
      // A closed bud before the flower opens.
      canvas.drawOval(
        Rect.fromCenter(
          center: tip,
          width: w * 0.020,
          height: h * 0.016,
        ),
        Paint()..color = stem.withValues(alpha: 0.9),
      );
    }

    // 6. The finale: a ring of pollen motes leaving the flower.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.92) / 0.08).clamp(0.0, 1.0);
      for (int i = 0; i < 6; i++) {
        final double angle = i * math.pi / 3;
        final Offset mote = tip +
            Offset(math.cos(angle), math.sin(angle)) * w * 0.06 * burst;
        canvas.drawCircle(
          mote,
          1.5,
          Paint()..color = accent.withValues(alpha: 0.6 * (1 - burst)),
        );
      }
    }
  }
}
