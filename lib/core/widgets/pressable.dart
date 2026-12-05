import 'package:flutter/widgets.dart';

/// A tappable surface with press feedback and no ink ripple.
///
/// Scale + opacity are animated instead of a Material ripple, so the gesture
/// reads as physical without importing any Material behaviour.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.pressedOpacity = 0.82,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// How far the surface shrinks while held.
  final double scale;

  /// Opacity while held.
  final double pressedOpacity;

  final HitTestBehavior behavior;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static const Duration _duration = Duration(milliseconds: 120);

  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: _duration,
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _pressed ? widget.pressedOpacity : (_enabled ? 1 : 0.4),
          duration: _duration,
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
