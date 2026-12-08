import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The primary action: a filled rectangle in the mode colour.
///
/// Deliberately the only filled control on the timer — if two things look this
/// loud, one of them is wrong.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.breathing = false,
  });

  final String label;
  final VoidCallback? onTap;
  final AppIconType? icon;

  /// A slow breath while the timer is idle, so the one filled control invites
  /// a tap without a shadow or a glow.
  final bool breathing;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;

    final Widget button = Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.96,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54, minWidth: 132),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          decoration: BoxDecoration(
            color: t.accent,
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(color: t.accent, width: t.borderWidth),
            boxShadow: t.hasShadow
                ? <BoxShadow>[
                    BoxShadow(
                      color: t.ink,
                      offset: t.shadowOffset,
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                AppIcon(icon!, size: 16, color: t.onAccent),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.button.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!breathing || context.reduceMotion) return button;
    return _Breathing(child: button);
  }
}

/// Scales its child between 1 and 1.015 on a 2.6s cycle.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.child});

  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  // Three breaths, then still. An endless animation would keep the whole app
  // from ever going quiet (and would never settle in a widget test).
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  )..forward();

  late final Animation<double> _scale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      for (int i = 0; i < 3; i++) ...<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1, end: 1.015)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.015, end: 1)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
      ],
    ],
  ).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// A square hairline button for secondary actions.
class GhostIconButton extends StatelessWidget {
  const GhostIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 54,
    this.iconSize = 20,
    this.directional = false,
  });

  final AppIconType icon;
  final VoidCallback? onTap;

  /// Screen-reader label; the icon carries no text.
  final String? label;

  final double size;
  final double iconSize;
  final bool directional;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(color: t.hairline, width: t.borderWidth),
          ),
          child: Center(
            child: AppIcon(
              icon,
              size: iconSize,
              color: t.ink,
              directional: directional,
            ),
          ),
        ),
      ),
    );
  }
}
