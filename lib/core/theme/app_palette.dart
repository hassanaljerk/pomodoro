import 'package:flutter/material.dart';

/// Raw colour tokens, taken straight from `docs/design.md`.
///
/// Only `core/theme` should reference these: widgets read colours from
/// `Theme.of(context).colorScheme` so the palette stays swappable.
abstract final class AppPalette {
  // The field is the full-bleed surface behind the timer. It carries the phase,
  // so the state is readable peripherally without reading a label.
  static const Color focusFieldLight = Color(0xFFE7ECE7);
  static const Color focusFieldDark = Color(0xFF16241F);
  static const Color shortBreakFieldLight = Color(0xFFE7EBF1);
  static const Color shortBreakFieldDark = Color(0xFF1B2230);
  static const Color longBreakFieldLight = Color(0xFFECE7EF);
  static const Color longBreakFieldDark = Color(0xFF241E2A);

  // Ink.
  static const Color inkLight = Color(0xFF191C1A);
  static const Color inkDark = Color(0xFFF2F4F2);
  static const Color inkMutedLight = Color(0xFF5C6560);
  static const Color inkMutedDark = Color(0xFFA8B2AC);

  /// The only saturated colour in the app: running state and the active tick.
  static const Color signal = Color(0xFFE9B949);
  static const Color signalInk = Color(0xFF1A1508);

  // Hairline structures: inactive ticks, dividers.
  static const Color outlineLight = Color(0xFFB9C2BC);
  static const Color outlineDark = Color(0xFF3A4642);
}
