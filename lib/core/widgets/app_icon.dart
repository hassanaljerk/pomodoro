import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// The icon set, drawn from paths instead of the Material icon font.
enum AppIconType {
  play,
  pause,
  reset,
  skip,
  timer,
  tasks,
  activity,
  review,
  history,
  plus,
  minus,
  check,
  close,
  sliders,
  chevronLeft,
  chevronRight,
  chevronDown,
  arrowRight,
  menu,
  search,
  send,
  calendar,
  info,
  bolt,
  clock,
  trophy,
  home,
  drag,
}

/// A stroked glyph painted in a 24×24 design space.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.type, {
    super.key,
    this.size = 20,
    required this.color,
    this.strokeWidth = 1.5,
    this.directional = false,
  });

  final AppIconType type;
  final double size;
  final Color color;
  final double strokeWidth;

  /// Mirrors the glyph in RTL: back arrows and skip arrows point the way the
  /// text runs.
  final bool directional;

  @override
  Widget build(BuildContext context) {
    final Widget glyph = CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(type: type, color: color, strokeWidth: strokeWidth),
    );
    if (directional && Directionality.of(context) == TextDirection.rtl) {
      return Transform.scale(scaleX: -1, child: glyph);
    }
    return glyph;
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  final AppIconType type;
  final Color color;
  final double strokeWidth;

  @override
  void paint(ui.Canvas canvas, Size size) {
    final ui.Paint stroke = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = ui.StrokeCap.square
      ..strokeJoin = ui.StrokeJoin.round;

    final ui.Paint fill = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.fill;

    // save/restore must be balanced: every branch below returns, so the drawing
    // itself happens in _drawGlyph and the canvas is restored exactly once here.
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    _drawGlyph(canvas, stroke, fill);
    canvas.restore();
  }

  void _drawGlyph(ui.Canvas canvas, ui.Paint stroke, ui.Paint fill) {
    switch (type) {
      case AppIconType.play:
        canvas.drawPath(
          ui.Path()
            ..moveTo(8, 5.5)
            ..lineTo(18.5, 12)
            ..lineTo(8, 18.5)
            ..close(),
          fill,
        );
        return;

      case AppIconType.pause:
        canvas.drawRRect(
          ui.RRect.fromLTRBR(7.5, 5.5, 10.5, 18.5, const ui.Radius.circular(1.4)),
          fill,
        );
        canvas.drawRRect(
          ui.RRect.fromLTRBR(13.5, 5.5, 16.5, 18.5, const ui.Radius.circular(1.4)),
          fill,
        );
        return;

      case AppIconType.reset:
        canvas.drawArc(
          const ui.Rect.fromLTWH(5.5, 6, 13, 13),
          -math.pi * 0.35,
          math.pi * 1.6,
          false,
          stroke,
        );
        canvas.drawPath(
          ui.Path()
            ..moveTo(16.2, 3.6)
            ..lineTo(19.2, 7.4)
            ..lineTo(14.9, 8.2),
          stroke,
        );
        return;

      case AppIconType.skip:
        canvas.drawPath(
          ui.Path()
            ..moveTo(7, 6)
            ..lineTo(15.2, 12)
            ..lineTo(7, 18)
            ..close(),
          fill,
        );
        canvas.drawLine(const ui.Offset(17.6, 5.8), const ui.Offset(17.6, 18.2), stroke);
        return;

      case AppIconType.timer:
        canvas.drawCircle(const ui.Offset(12, 13.2), 7.1, stroke);
        canvas.drawLine(const ui.Offset(12, 9.4), const ui.Offset(12, 13.2), stroke);
        canvas.drawLine(const ui.Offset(12, 13.2), const ui.Offset(14.9, 14.8), stroke);
        canvas.drawLine(const ui.Offset(9.6, 3.6), const ui.Offset(14.4, 3.6), stroke);
        return;

      case AppIconType.tasks:
        for (final double y in <double>[7.5, 12, 16.5]) {
          canvas.drawCircle(ui.Offset(6, y), 1.3, stroke);
          canvas.drawLine(ui.Offset(10, y), ui.Offset(19, y), stroke);
        }
        return;

      case AppIconType.activity:
        canvas.drawLine(const ui.Offset(7, 18.5), const ui.Offset(7, 12.5), stroke);
        canvas.drawLine(const ui.Offset(12, 18.5), const ui.Offset(12, 6), stroke);
        canvas.drawLine(const ui.Offset(17, 18.5), const ui.Offset(17, 10), stroke);
        return;

      case AppIconType.review:
        canvas.drawArc(
          const ui.Rect.fromLTWH(5, 5, 14, 14),
          -math.pi * 0.15,
          math.pi * 1.55,
          false,
          stroke,
        );
        canvas.drawPath(
          ui.Path()
            ..moveTo(17.5, 4.5)
            ..lineTo(18.5, 9)
            ..lineTo(14, 8.5),
          stroke,
        );
        return;

      case AppIconType.history:
        canvas.drawCircle(const ui.Offset(12, 12), 7, stroke);
        canvas.drawLine(const ui.Offset(12, 7.5), const ui.Offset(12, 12), stroke);
        canvas.drawLine(const ui.Offset(12, 12), const ui.Offset(15.5, 13.5), stroke);
        return;

      case AppIconType.plus:
        canvas.drawLine(const ui.Offset(12, 6), const ui.Offset(12, 18), stroke);
        canvas.drawLine(const ui.Offset(6, 12), const ui.Offset(18, 12), stroke);
        return;

      case AppIconType.minus:
        canvas.drawLine(const ui.Offset(6, 12), const ui.Offset(18, 12), stroke);
        return;

      case AppIconType.sliders:
        canvas.drawLine(const ui.Offset(4.5, 8.5), const ui.Offset(19.5, 8.5), stroke);
        canvas.drawLine(const ui.Offset(4.5, 15.5), const ui.Offset(19.5, 15.5), stroke);
        canvas.drawCircle(const ui.Offset(9, 8.5), 2.2, fill);
        canvas.drawCircle(const ui.Offset(15, 15.5), 2.2, fill);
        return;

      case AppIconType.check:
        canvas.drawPath(
          ui.Path()
            ..moveTo(6.5, 12.5)
            ..lineTo(10.6, 16.4)
            ..lineTo(17.5, 7.8),
          stroke,
        );
        return;

      case AppIconType.close:
        canvas.drawLine(const ui.Offset(7.2, 7.2), const ui.Offset(16.8, 16.8), stroke);
        canvas.drawLine(const ui.Offset(16.8, 7.2), const ui.Offset(7.2, 16.8), stroke);
        return;

      case AppIconType.chevronLeft:
        canvas.drawPath(
          ui.Path()
            ..moveTo(14.5, 5.5)
            ..lineTo(8, 12)
            ..lineTo(14.5, 18.5),
          stroke,
        );
        return;

      case AppIconType.chevronRight:
        canvas.drawPath(
          ui.Path()
            ..moveTo(9.5, 5.5)
            ..lineTo(16, 12)
            ..lineTo(9.5, 18.5),
          stroke,
        );
        return;

      case AppIconType.chevronDown:
        canvas.drawPath(
          ui.Path()
            ..moveTo(6, 9.5)
            ..lineTo(12, 15.5)
            ..lineTo(18, 9.5),
          stroke,
        );
        return;

      case AppIconType.arrowRight:
        canvas.drawLine(const ui.Offset(4.5, 12), const ui.Offset(19, 12), stroke);
        canvas.drawPath(
          ui.Path()
            ..moveTo(13.5, 6.5)
            ..lineTo(19, 12)
            ..lineTo(13.5, 17.5),
          stroke,
        );
        return;

      case AppIconType.menu:
        for (final double y in <double>[7, 12, 17]) {
          canvas.drawLine(ui.Offset(4.5, y), ui.Offset(19.5, y), stroke);
        }
        return;

      case AppIconType.search:
        canvas.drawCircle(const ui.Offset(10.5, 10.5), 5.6, stroke);
        canvas.drawLine(const ui.Offset(14.7, 14.7), const ui.Offset(19.2, 19.2), stroke);
        return;

      case AppIconType.send:
        canvas.drawPath(
          ui.Path()
            ..moveTo(4.5, 12)
            ..lineTo(19.5, 5)
            ..lineTo(15, 19.5)
            ..lineTo(12, 13.5)
            ..close(),
          stroke,
        );
        canvas.drawLine(const ui.Offset(12, 13.5), const ui.Offset(19.5, 5), stroke);
        return;

      case AppIconType.calendar:
        canvas.drawRRect(
          ui.RRect.fromLTRBR(4.5, 6, 19.5, 19.5, const ui.Radius.circular(2.5)),
          stroke,
        );
        canvas.drawLine(const ui.Offset(8.5, 3.5), const ui.Offset(8.5, 7.5), stroke);
        canvas.drawLine(const ui.Offset(15.5, 3.5), const ui.Offset(15.5, 7.5), stroke);
        canvas.drawLine(const ui.Offset(4.5, 10.5), const ui.Offset(19.5, 10.5), stroke);
        for (final double x in <double>[8.5, 12, 15.5]) {
          canvas.drawCircle(ui.Offset(x, 14.2), 0.9, fill);
        }
        return;

      case AppIconType.info:
        canvas.drawCircle(const ui.Offset(12, 12), 8, stroke);
        canvas.drawLine(const ui.Offset(12, 11), const ui.Offset(12, 16.5), stroke);
        canvas.drawCircle(const ui.Offset(12, 7.8), 1, fill);
        return;

      case AppIconType.bolt:
        canvas.drawPath(
          ui.Path()
            ..moveTo(13, 3)
            ..lineTo(6, 13.5)
            ..lineTo(11.5, 13.5)
            ..lineTo(10.5, 21)
            ..lineTo(18, 10.5)
            ..lineTo(12.5, 10.5)
            ..close(),
          fill,
        );
        return;

      case AppIconType.clock:
        canvas.drawCircle(const ui.Offset(12, 12), 8, stroke);
        canvas.drawLine(const ui.Offset(12, 7.5), const ui.Offset(12, 12), stroke);
        canvas.drawLine(const ui.Offset(12, 12), const ui.Offset(15.2, 13.6), stroke);
        return;

      case AppIconType.trophy:
        canvas.drawPath(
          ui.Path()
            ..moveTo(7.5, 4.5)
            ..lineTo(7.5, 9.5)
            ..quadraticBezierTo(7.5, 14, 12, 14)
            ..quadraticBezierTo(16.5, 14, 16.5, 9.5)
            ..lineTo(16.5, 4.5)
            ..close(),
          stroke,
        );
        canvas.drawLine(const ui.Offset(12, 14), const ui.Offset(12, 18), stroke);
        canvas.drawLine(const ui.Offset(8.5, 20), const ui.Offset(15.5, 20), stroke);
        canvas.drawLine(const ui.Offset(7.5, 6), const ui.Offset(4.8, 6), stroke);
        canvas.drawLine(const ui.Offset(16.5, 6), const ui.Offset(19.2, 6), stroke);
        return;

      case AppIconType.home:
        canvas.drawPath(
          ui.Path()
            ..moveTo(4, 11)
            ..lineTo(12, 4.5)
            ..lineTo(20, 11),
          stroke,
        );
        canvas.drawPath(
          ui.Path()
            ..moveTo(6.5, 9.6)
            ..lineTo(6.5, 19.5)
            ..lineTo(17.5, 19.5)
            ..lineTo(17.5, 9.6),
          stroke,
        );
        canvas.drawPath(
          ui.Path()
            ..moveTo(10.5, 19.5)
            ..lineTo(10.5, 14.5)
            ..lineTo(13.5, 14.5)
            ..lineTo(13.5, 19.5),
          stroke,
        );
        return;

      case AppIconType.drag:
        for (final double y in <double>[8, 16]) {
          for (final double x in <double>[9, 12, 15]) {
            canvas.drawCircle(ui.Offset(x, y), 1.1, fill);
          }
        }
        return;
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
