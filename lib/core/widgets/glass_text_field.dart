// ignore_for_file: deprecated_member_use
// See the note in `app.dart` — the Material import path is deprecated in
// Flutter 3.50, the widgets are not.
import 'package:flutter/material.dart';
import 'package:pomodoro/core/design/app_colors.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_text_styles.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';

/// The decoration every input in the app uses.
///
/// Material's [InputDecoration] does the measuring and the hint placement;
/// the fill, the hairline and the accent focus border come from the tokens, so
/// the field still reads as part of the instrument rather than as a Material
/// form control.
InputDecoration glassInputDecoration({
  String hintText = '',
  Widget? prefixIcon,
}) {
  return InputDecoration(
    hintText: hintText.isEmpty ? null : hintText,
    hintStyle: AppTextStyles.body.copyWith(color: AppColors.textDisabled),
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    prefixIcon: prefixIcon,
    prefixIconConstraints: const BoxConstraints(
      minWidth: AppSpacing.x5,
      minHeight: AppSpacing.x5,
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.x2,
      vertical: 15,
    ),
    border: _hairline(AppColors.border),
    enabledBorder: _hairline(AppColors.border),
    focusedBorder: _hairline(AppColors.accent),
    disabledBorder: _hairline(AppColors.border),
  );
}

OutlineInputBorder _hairline(Color color) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: BorderSide(color: color, width: AppSpacing.hairline),
  );
}

/// A single-line input in the app's own skin.
///
/// A real [TextField] — so the IME, selection handles and autofill behave the
/// way Android users expect — with the leading glyph doubling as the submit
/// affordance.
class GlassTextField extends StatelessWidget {
  const GlassTextField({
    super.key,
    required this.controller,
    this.hintText = '',
    this.onSubmitted,
    this.focusNode,
    this.leadingIcon = AppIconType.plus,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final AppIconType leadingIcon;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
      cursorColor: AppColors.accent,
      cursorWidth: 1.6,
      maxLines: 1,
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: glassInputDecoration(
        hintText: hintText,
        prefixIcon: Pressable(
          onTap: () => onSubmitted?.call(controller.text),
          scale: 0.85,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x1),
            child: AppIcon(
              leadingIcon,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}
