import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/focusflow.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// A 1px separator. Used instead of cards almost everywhere.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0, this.color});

  final double indent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.hairline,
      margin: EdgeInsetsDirectional.only(start: indent),
      color: color ?? context.tokens.hairline,
    );
  }
}

/// A pale track with one accent pill: FocusFlow's segmented control.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.badges = const <String?>[],
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  /// A count shown on the top corner of a segment, aligned with [values].
  final List<String?> badges;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.isDark ? t.surfaceRaised : t.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < values.length; i++)
            Expanded(
              child: _Segment(
                label: labels[i],
                badge: i < badges.length ? badges[i] : null,
                selected: values[i] == selected,
                onTap: () => onChanged(values[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.ease,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected ? t.accent : const Color(0x00000000),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: t.fontBody,
                  fontSize: 14,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? t.onAccent : t.ink,
                ),
              ),
              if (badge != null)
                Positioned(
                  right: 0,
                  top: -14,
                  child: FfBadge(count: badge!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A switch built from a hairline track and a travelling dot. Not Material's
/// `Switch`.
class ToggleSwitch extends StatelessWidget {
  const ToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final bool enabled = onChanged != null;

    return Semantics(
      toggled: value,
      label: label,
      button: true,
      child: Pressable(
        onTap: enabled ? () => onChanged!(!value) : null,
        scale: 0.94,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.ease,
          width: 46,
          height: 26,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? t.accent : const Color(0x00000000),
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(
              color: value ? t.accent : t.hairline,
              width: t.borderWidth,
            ),
          ),
          child: AnimatedAlign(
            duration: AppMotion.base,
            curve: AppMotion.spring,
            alignment:
                value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: value ? t.onAccent : t.muted,
                borderRadius: BorderRadius.circular(t.radius / 2),
              ),
            ),
          ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A square hairline button. 48dp is the minimum touch target.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 48,
    this.iconSize = 18,
    this.color,
    this.filled = false,
  });

  final AppIconType icon;
  final VoidCallback? onTap;
  final String? label;
  final double size;
  final double iconSize;
  final Color? color;
  final bool filled;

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
            color: filled ? t.accent : const Color(0x00000000),
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(
              color: filled ? t.accent : t.hairline,
              width: t.borderWidth,
            ),
          ),
          child: Center(
            child: AppIcon(
              icon,
              size: iconSize,
              color: color ?? (filled ? t.onAccent : t.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// `− 25 min +` with a hairline frame. Long-press repeats.
class StepperControl extends StatefulWidget {
  const StepperControl({
    super.key,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
    this.step = 1,
    this.suffix = '',
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final int step;
  final String suffix;

  @override
  State<StepperControl> createState() => _StepperControlState();
}

class _StepperControlState extends State<StepperControl> {
  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final bool enabled = widget.onChanged != null;

    void step(int direction) {
      final ValueChanged<int>? onChanged = widget.onChanged;
      if (onChanged == null) return;
      final int next = (widget.value + direction * widget.step)
          .clamp(widget.min, widget.max)
          .toInt();
      if (next != widget.value) onChanged(next);
    }

    return Container(
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.hairline, width: t.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: AppIconType.minus,
            onTap: enabled && widget.value > widget.min ? () => step(-1) : null,
            label: '−',
          ),
          SizedBox(
            width: 92,
            child: Text(
              widget.suffix.isEmpty
                  ? '${widget.value}'
                  : '${widget.value} ${widget.suffix}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.label.copyWith(
                color: enabled ? t.ink : t.muted,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          _StepButton(
            icon: AppIconType.plus,
            onTap: enabled && widget.value < widget.max ? () => step(1) : null,
            label: '+',
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    required this.label,
  });

  final AppIconType icon;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AppIcon(
              icon,
              size: 15,
              color: onTap == null ? context.tokens.tickOff : context.tokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}
