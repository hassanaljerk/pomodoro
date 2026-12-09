import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';

/// The page background, per skin.
///
/// Flat surfaces are the rule; Glass is the one skin allowed a gradient, and
/// Neon gets a single soft glow. Everything is painted with gradients rather
/// than blur filters, so it stays cheap.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    Widget background = ColoredBox(color: t.background);

    if (t.skin == AppSkin.industrial) {
      // The QIMMAH page: the FocusFlow violet-to-navy wash. It is a gradient
      // rather than a flat fill, so the rounded surfaces sit on something with
      // depth without adding a single shadow.
      background = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: t.isDark
                ? const <Color>[
                    Color(0xFF1B1050),
                    Color(0xFF0A0920),
                    Color(0xFF090818),
                  ]
                : const <Color>[
                    Color(0xFFE6DEFF),
                    Color(0xFFF3F0FF),
                    Color(0xFFF8F6FF),
                  ],
          ),
        ),
      );
    } else if (t.skin.isGlass) {
      background = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color.lerp(t.background, t.accent, t.isDark ? 0.10 : 0.07)!,
              t.background,
              Color.lerp(t.background, const Color(0xFF7DD3C7), 0.06)!,
            ],
          ),
        ),
      );
    } else if (t.skin.isNeon) {
      background = DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.1),
            radius: 1.1,
            colors: <Color>[t.accent.withValues(alpha: 0.12), t.background],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        background,
        if (t.skin.isGlass) const _GlassBlobs(),
        if (child != null) child!,
      ],
    );
  }
}

/// Two soft colour fields for the Glass skin. Drawn as radial gradients, not
/// blurred circles: a blur of this size costs a `saveLayer` every frame.
class _GlassBlobs extends StatelessWidget {
  const _GlassBlobs();

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            left: -80,
            width: 320,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFFE8437D).withValues(alpha: 0.20),
                    const Color(0x00E8437D),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            right: -100,
            width: 360,
            height: 360,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    (t.isDark ? const Color(0xFF5B5BF0) : const Color(0xFF7DD3C7))
                        .withValues(alpha: 0.22),
                    const Color(0x00000000),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
