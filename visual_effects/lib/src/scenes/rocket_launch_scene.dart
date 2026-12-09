import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';

/// A rocket on a pad that climbs the screen as the phase runs.
///
/// The tower stays put, so the height reads as progress; the plume is a
/// two-layer flame with a flicker that never repeats because it is driven by
/// the clock. Altitude ticks run up the trailing edge, and the last ones light
/// as the rocket passes them. On a break the rocket sits on the pad, cold.
class RocketLaunchScene extends Scene {
  const RocketLaunchScene();

  @override
  String get id => 'rocket_launch';

  @override
  String name(SceneLabels l10n) => l10n.sceneRocketLaunch;

  @override
  double get thumbnailProgress => 0.45;

  @override
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache) {
    final double w = size.width;
    final double h = size.height;
    final double p = state.isBreak ? 0 : state.progress.clamp(0.0, 1.0);
    final bool dark = state.tokens.background.computeLuminance() < 0.5;
    final Color accent = state.tokens.accent;
    final Color ink = state.tokens.ink;

    final double padY = h * 0.80;
    final double cx = w * 0.42;
    final double bodyW = math.min(w * 0.055, h * 0.030);
    final double bodyH = bodyW * 2.5;

    // The rocket rises on an eased curve so the first seconds feel heavy.
    final double lift = p * p * 0.65 + p * 0.35;
    final double baseY = padY - lift * (padY - h * 0.24);

    // 1. Altitude ticks up the trailing edge.
    final Paint tick = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square;
    for (int i = 0; i <= 8; i++) {
      final double y = h * 0.24 + (padY - h * 0.24) * i / 8;
      final bool passed = y >= baseY;
      final bool current = !passed && y - 8 < baseY;
      tick.color = passed
          ? accent.withValues(alpha: current ? 0.65 : 0.28)
          : ink.withValues(alpha: dark ? 0.16 : 0.10);
      final double len = i.isEven ? 10.0 : 6.0;
      canvas.drawLine(
        Offset(w - 20, y),
        Offset(w - 20 - len, y),
        tick,
      );
    }

    // 2. The pad: one hairline and two short legs.
    final Paint pad = Paint()
      ..color = ink.withValues(alpha: 0.30)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(w * 0.20, padY), Offset(w * 0.70, padY), pad);
    canvas.drawLine(
      Offset(w * 0.26, padY),
      Offset(w * 0.26, padY + h * 0.03),
      pad,
    );
    canvas.drawLine(
      Offset(w * 0.64, padY),
      Offset(w * 0.64, padY + h * 0.03),
      pad,
    );

    // 3. The tower: vertical mast with rungs, never moves.
    final Paint mast = Paint()
      ..color = ink.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    final double mastX = cx - bodyW * 2.4;
    canvas.drawLine(
      Offset(mastX, padY),
      Offset(mastX, padY - h * 0.30),
      mast,
    );
    for (int i = 0; i < 6; i++) {
      final double y = padY - h * 0.05 - i * h * 0.05;
      canvas.drawLine(Offset(mastX, y), Offset(mastX + bodyW * 1.2, y), mast);
    }

    // 4. The plume: a wide soft cone plus a hot core, flickering.
    if (!state.isBreak && p > 0.005) {
      final double thrust = math.min(1.0, 0.35 + p * 2.6);
      final double flicker =
          1 + 0.10 * math.sin(p * math.pi * 26) + 0.05 * math.sin(p * math.pi * 61);
      final double plumeH = h * 0.16 * thrust * flicker;

      final Path plume = Path()
        ..moveTo(cx - bodyW * 0.55, baseY + bodyH * 0.5)
        ..quadraticBezierTo(
          cx - bodyW * 0.30,
          baseY + bodyH * 0.5 + plumeH * 0.55,
          cx,
          baseY + bodyH * 0.5 + plumeH,
        )
        ..quadraticBezierTo(
          cx + bodyW * 0.30,
          baseY + bodyH * 0.5 + plumeH * 0.55,
          cx + bodyW * 0.55,
          baseY + bodyH * 0.5,
        )
        ..close();
      canvas.drawPath(
        plume,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              accent.withValues(alpha: 0.55),
              accent.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromLTRB(
              cx - bodyW,
              baseY + bodyH * 0.5,
              cx + bodyW,
              baseY + bodyH * 0.5 + plumeH,
            ),
          ),
      );

      canvas.drawPath(
        Path()
          ..moveTo(cx - bodyW * 0.22, baseY + bodyH * 0.5)
          ..quadraticBezierTo(
            cx,
            baseY + bodyH * 0.5 + plumeH * 0.45,
            cx + bodyW * 0.22,
            baseY + bodyH * 0.5,
          )
          ..close(),
        Paint()..color = const Color(0xFFFFE0A8).withValues(alpha: 0.75),
      );
    }

    // 5. The trail: a thin streak back down to the pad once airborne.
    if (!state.isBreak && lift > 0.02) {
      final double topY = baseY + bodyH * 0.5 + h * 0.16;
      canvas.drawRect(
        Rect.fromLTRB(cx - 1, topY, cx + 1, padY),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              ink.withValues(alpha: 0),
              ink.withValues(alpha: dark ? 0.10 : 0.06),
            ],
          ).createShader(Rect.fromLTRB(cx - 1, topY, cx + 1, padY)),
      );
    }

    // 6. The rocket: fins, body, nose cone, window.
    final double bodyTop = baseY - bodyH * 0.5;
    final double noseH = bodyH * 0.55;

    final Paint fin = Paint()..color = accent.withValues(alpha: 0.75);
    canvas.drawPath(
      Path()
        ..moveTo(cx - bodyW * 0.5, baseY + bodyH * 0.18)
        ..lineTo(cx - bodyW * 1.25, baseY + bodyH * 0.55)
        ..lineTo(cx - bodyW * 0.5, baseY + bodyH * 0.55)
        ..close(),
      fin,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cx + bodyW * 0.5, baseY + bodyH * 0.18)
        ..lineTo(cx + bodyW * 1.25, baseY + bodyH * 0.55)
        ..lineTo(cx + bodyW * 0.5, baseY + bodyH * 0.55)
        ..close(),
      fin,
    );

    final Path body = Path()
      ..moveTo(cx - bodyW * 0.5, baseY + bodyH * 0.5)
      ..lineTo(cx - bodyW * 0.5, bodyTop)
      ..quadraticBezierTo(cx, bodyTop - noseH, cx + bodyW * 0.5, bodyTop)
      ..lineTo(cx + bodyW * 0.5, baseY + bodyH * 0.5)
      ..close();
    canvas.drawPath(body, Paint()..color = ink.withValues(alpha: dark ? 0.55 : 0.14));
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ink.withValues(alpha: dark ? 0.75 : 0.30),
    );
    canvas.drawCircle(
      Offset(cx, bodyTop + bodyH * 0.30),
      bodyW * 0.22,
      Paint()..color = accent.withValues(alpha: 0.85),
    );

    // 7. The finale: a shock ring where the rocket crossed the last tick.
    if (state.isFinale && !state.isBreak) {
      final double burst = ((p - 0.90) / 0.10).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(cx, baseY + bodyH * 0.1),
        bodyW * (0.6 + 3.4 * burst),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: 0.45 * (1 - burst)),
      );
    }
  }
}
