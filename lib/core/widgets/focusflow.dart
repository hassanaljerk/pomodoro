import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/design/focusflow.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The FocusFlow visual vocabulary: a lifted card, a gradient button, a pale
/// segmented track, a floating nav, the 250dp ring and the small parts they are
/// made of. Screens compose these instead of drawing boxes by hand.

/// A lifted surface: white (or the skin's surface), 22dp corners and a soft
/// violet shadow. The one container the design uses for everything.
class FfCard extends StatelessWidget {
  const FfCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.radius = 22,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? t.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? t.ffShadow : null,
        // A violet shadow is invisible on a dark page, so the dark theme draws
        // the edge instead.
        border: t.isDark
            ? Border.all(color: t.hairline, width: t.borderWidth)
            : null,
      ),
      child: child,
    );
  }
}

/// The page title: 28, w800, with trailing actions. One per screen.
class FfHeader extends StatelessWidget {
  const FfHeader({
    super.key,
    required this.title,
    this.actions = const <Widget>[],
  });

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: t.fontHeading,
                fontSize: 28,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: t.ink,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A 42dp round icon action. Filled uses the accent, quiet uses the pale
/// lavender well.
class FfCircleIcon extends StatelessWidget {
  const FfCircleIcon({
    super.key,
    required this.icon,
    this.onTap,
    this.filled = false,
    this.label,
    this.margin = const EdgeInsetsDirectional.only(start: 8),
  });

  final AppIconType icon;
  final VoidCallback? onTap;
  final bool filled;
  final String? label;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final Widget body = Container(
      width: 42,
      height: 42,
      margin: margin,
      decoration: BoxDecoration(
        color: filled ? t.accent : t.softFill,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: AppIcon(
          icon,
          size: 20,
          color: filled ? t.onAccent : t.accent,
        ),
      ),
    );

    if (onTap == null) return body;
    return Semantics(
      button: true,
      label: label,
      child: Pressable(onTap: onTap, scale: 0.9, child: body),
    );
  }
}

/// The small red count badge, sat on the corner of an icon.
class FfBadge extends StatelessWidget {
  const FfBadge({super.key, required this.count});

  final String count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Ff.red,
        shape: BoxShape.circle,
      ),
      child: Text(
        count,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 10,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The 28dp completion circle: outlined when open, filled with a tick when on.
class FfCheckDot extends StatelessWidget {
  const FfCheckDot({super.key, required this.on, this.size = 28});

  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? t.accent : const Color(0x00000000),
        border: Border.all(
          color: on ? t.accent : t.accentAlt.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: on
          ? Center(
              child: AppIcon(
                AppIconType.check,
                size: size * 0.6,
                color: t.onAccent,
                strokeWidth: 2,
              ),
            )
          : null,
    );
  }
}

/// A small tinted tag, e.g. "Due today" on a review card.
class FfPill extends StatelessWidget {
  const FfPill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The FocusFlow ring: a white well, a pale track and a violet arc that runs
/// clockwise from the top. Sits at 250dp on the timer.
class FfRing extends StatelessWidget {
  const FfRing({
    super.key,
    required this.progress,
    required this.child,
    this.size = 250,
    this.stroke = 12,
  });

  final double progress;
  final Widget child;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FfRingPainter(
          progress: progress,
          stroke: stroke,
          surface: t.surface,
          track: t.accentAlt.withValues(alpha: 0.18),
          start: t.accentAlt,
          end: t.accent,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _FfRingPainter extends CustomPainter {
  const _FfRingPainter({
    required this.progress,
    required this.stroke,
    required this.surface,
    required this.track,
    required this.start,
    required this.end,
  });

  final double progress;
  final double stroke;
  final Color surface;
  final Color track;
  final Color start;
  final Color end;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - stroke) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(center, radius - stroke, Paint()..color = surface);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    final double value = progress.clamp(0.0, 1.0);
    if (value <= 0) return;

    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: <Color>[start, end],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, arc);
  }

  @override
  bool shouldRepaint(_FfRingPainter old) {
    return old.progress != progress ||
        old.stroke != stroke ||
        old.surface != surface ||
        old.track != track ||
        old.start != start ||
        old.end != end;
  }
}

/// A labelled secondary action: the pale pill under the filled button.
class FfGhostButton extends StatelessWidget {
  const FfGhostButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.height = 50,
  });

  final AppIconType icon;
  final String label;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.96,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(26),
            boxShadow: t.ffShadowSoft,
            border: t.isDark
                ? Border.all(color: t.hairline, width: t.borderWidth)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AppIcon(icon, size: 18, color: t.ink),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: t.fontBody,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A scoreboard cell: glyph, value, label — the three across the top of
/// History.
class FfStat extends StatelessWidget {
  const FfStat({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final AppIconType icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return FfCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(icon, size: 26, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: t.fontHeading,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: t.ink,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// The drawn "review" illustration: a calendar with two ticked days and a clock
/// in front of it. Scenes are code, and so is this.
class CalendarClockPainter extends CustomPainter {
  const CalendarClockPainter({
    required this.accent,
    required this.accentAlt,
    required this.soft,
    required this.surface,
    required this.ink,
  });

  final Color accent;
  final Color accentAlt;
  final Color soft;
  final Color surface;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint cloud = Paint()..color = accentAlt.withValues(alpha: 0.18);
    canvas.drawCircle(Offset(w * .35, h * .45), w * .30, cloud);
    canvas.drawCircle(Offset(w * .62, h * .38), w * .26, cloud);
    canvas.drawCircle(Offset(w * .55, h * .65), w * .30, cloud);

    final RRect cal = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * .10, h * .14, w * .66, h * .66),
      Radius.circular(w * .09),
    );
    canvas.drawRRect(cal, Paint()..color = surface);

    final RRect head = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * .10, h * .14, w * .66, h * .17),
      topLeft: Radius.circular(w * .09),
      topRight: Radius.circular(w * .09),
    );
    canvas.drawRRect(
      head,
      Paint()
        ..shader =
            LinearGradient(colors: <Color>[accentAlt, accent])
                .createShader(head.outerRect),
    );

    final Paint leg = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .035
      ..strokeCap = StrokeCap.round;
    for (final double x in <double>[.28, .58]) {
      canvas.drawLine(Offset(w * x, h * .07), Offset(w * x, h * .20), leg);
    }

    final Paint cell = Paint()..color = soft;
    final Paint tick = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .03
      ..strokeCap = StrokeCap.round;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final RRect box = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            w * (.16 + c * .20),
            h * (.37 + r * .14),
            w * .15,
            h * .10,
          ),
          Radius.circular(w * .03),
        );
        canvas.drawRRect(box, cell);
        if ((r == 0 && c == 1) || (r == 1 && c == 0)) {
          final Offset o = box.outerRect.center;
          canvas.drawPath(
            Path()
              ..moveTo(o.dx - w * .035, o.dy)
              ..lineTo(o.dx - w * .005, o.dy + h * .03)
              ..lineTo(o.dx + w * .045, o.dy - h * .03),
            tick,
          );
        }
      }
    }

    final Offset clock = Offset(w * .72, h * .70);
    final double cr = w * .24;
    canvas.drawCircle(clock, cr, Paint()..color = surface);
    canvas.drawCircle(
      clock,
      cr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .045
        ..shader = LinearGradient(colors: <Color>[accentAlt, accent])
            .createShader(Rect.fromCircle(center: clock, radius: cr)),
    );
    final Paint hand = Paint()
      ..color = ink
      ..strokeWidth = w * .028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(clock, clock + Offset(0, -cr * .55), hand);
    canvas.drawLine(clock, clock + Offset(cr * .38, cr * .1), hand);
    canvas.drawCircle(clock, w * .02, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(CalendarClockPainter old) {
    return old.accent != accent ||
        old.accentAlt != accentAlt ||
        old.soft != soft ||
        old.surface != surface ||
        old.ink != ink;
  }
}
