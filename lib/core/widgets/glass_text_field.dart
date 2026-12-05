import 'package:flutter/widgets.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// A text input built on [EditableText] — no Material [TextField], no
/// InputDecoration, no underline.
///
/// The focus state is a border colour + glow transition, which is the only
/// affordance the field needs.
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    super.key,
    required this.controller,
    this.hintText = '',
    this.onSubmitted,
    this.focusNode,
    this.leadingIcon = AppIconType.plus,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final AppIconType leadingIcon;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  late final FocusNode _focusNode;
  FocusNode? _ownedFocusNode;

  @override
  void initState() {
    super.initState();
    _ownedFocusNode = widget.focusNode == null ? FocusNode() : null;
    _focusNode = widget.focusNode ?? _ownedFocusNode!;
    _focusNode.addListener(_handleFocusChange);
    widget.controller.addListener(_handleTextChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChange);
    _focusNode.removeListener(_handleFocusChange);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChange() => setState(() {});

  void _handleTextChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bool focused = _focusNode.hasFocus;
    final bool empty = widget.controller.text.isEmpty;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focusNode.requestFocus,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x2,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: focused ? AppColors.accent : AppColors.border,
            width: AppSpacing.hairline,
          ),
          boxShadow: focused
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x336366F1),
                    blurRadius: 22,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            Pressable(
              onTap: () => widget.onSubmitted?.call(widget.controller.text),
              scale: 0.85,
              child: AppIcon(
                widget.leadingIcon,
                size: 18,
                color: focused ? AppColors.accent : AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: AppSpacing.x1),
            Expanded(
              child: Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  if (empty)
                    Text(
                      widget.hintText,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textDisabled,
                      ),
                    ),
                  EditableText(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    cursorColor: AppColors.accent,
                    backgroundCursorColor: AppColors.accent,
                    cursorWidth: 1.6,
                    maxLines: 1,
                    selectionColor: AppColors.accentMuted,
                    onSubmitted: widget.onSubmitted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
