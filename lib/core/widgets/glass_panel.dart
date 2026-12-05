import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';

/// A translucent panel with a 1px hairline and a soft top-to-bottom sheen.
///
/// This is the app's only "surface": no elevation, no shadow, no Material card.
/// Glassmorphism here is achieved with layered translucency rather than a
/// backdrop blur, which keeps the widget tree cheap and testable.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x2),
    this.radius = AppSpacing.radiusMd,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border, width: AppSpacing.hairline),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xE61B1F27), Color(0xB314171D)],
        ),
      ),
      child: child,
    );
  }
}
