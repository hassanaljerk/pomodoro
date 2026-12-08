import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/l10n/generated/app_localizations.dart';

export 'package:pomodoro/l10n/generated/app_localizations.dart';

/// Resolves the language setting against the device locale.
///
/// Only English and Arabic are supported; anything else falls back to English
/// rather than showing a half-translated UI.
Locale resolveLocale(AppLanguage language) {
  switch (language) {
    case AppLanguage.english:
      return const Locale('en');
    case AppLanguage.arabic:
      return const Locale('ar');
    case AppLanguage.system:
      final Locale platform = PlatformDispatcher.instance.locale;
      return platform.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
  }
}

/// The strings for a language, usable outside a widget (notifications).
AppLocalizations localizationsFor(AppLanguage language) =>
    AppLocalizations.forLocale(resolveLocale(language));

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String sessionLabel(AppLocalizations l10n, SessionType type) {
  return switch (type) {
    SessionType.focus => l10n.focus,
    SessionType.shortBreak => l10n.shortBreak,
    SessionType.longBreak => l10n.longBreak,
  };
}

/// `45 min`, `1h 05min` — the unit strings come from the ARB so Arabic reads
/// `45 دقيقة` instead of `45m`.
String formatDurationShort(AppLocalizations l10n, Duration duration) {
  final int minutes = duration.inMinutes;
  if (minutes < 60) return '$minutes ${l10n.minutesShort}';

  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  if (rest == 0) return '$hours${l10n.hoursShort}';
  return '$hours${l10n.hoursShort} ${rest.toString().padLeft(2, '0')} '
      '${l10n.minutesShort}';
}
