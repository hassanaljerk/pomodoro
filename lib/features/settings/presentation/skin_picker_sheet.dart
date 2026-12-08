// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50, the
// widgets are not. The picker needs `showModalBottomSheet`.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/controls.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// The localised name of a skin.
String skinLabel(AppSkin skin, AppLocalizations l10n) {
  return switch (skin) {
    AppSkin.industrial => l10n.skinIndustrial,
    AppSkin.paper => l10n.skinPaper,
    AppSkin.glass => l10n.skinGlass,
    AppSkin.neon => l10n.skinNeon,
    AppSkin.block => l10n.skinBlock,
  };
}

/// A sheet of the five skins, each drawn in its own tokens.
///
/// The preview is not a picture of the skin, it is built from the same
/// [AppTokens.base] the app uses, so a skin can never look different here than
/// it does on the timer.
Future<void> openSkinPicker(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext context) => const _SkinSheet(),
  );
}

class _SkinSheet extends ConsumerWidget {
  const _SkinSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;
    final AppSkin selected = ref.watch(
      settingsProvider.select((PomodoroSettings settings) => settings.skin),
    );
    final bool dark = t.isDark;

    return Container(
      decoration: BoxDecoration(
        color: t.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(t.radius * 2)),
        border: Border(top: BorderSide(color: t.hairline, width: t.borderWidth)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.s4,
                  AppSpacing.screen,
                  AppSpacing.s2,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(l10n.appStyle, style: type.title)),
                    SquareIconButton(
                      icon: AppIconType.close,
                      label: l10n.close,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screen,
                    AppSpacing.s2,
                    AppSpacing.screen,
                    AppSpacing.s6,
                  ),
                  children: <Widget>[
                    for (final AppSkin skin in AppSkin.values)
                      _SkinRow(
                        skin: skin,
                        dark: dark,
                        selected: skin == selected,
                        onTap: () {
                          unawaited(
                            ref.read(settingsProvider.notifier).setSkin(skin),
                          );
                          Navigator.of(context).maybePop();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkinRow extends StatelessWidget {
  const _SkinRow({
    required this.skin,
    required this.dark,
    required this.selected,
    required this.onTap,
  });

  final AppSkin skin;
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppTokens page = context.tokens;
    final AppLocalizations l10n = context.l10n;
    final AppTokens own = AppTokens.base(
      skin,
      dark ? Brightness.dark : Brightness.light,
    );
    final AppType ownType = AppType(own, arabic: context.isArabic);

    return Semantics(
      button: true,
      selected: selected,
      label: skinLabel(skin, l10n),
      child: Pressable(
        onTap: onTap,
        scale: 0.99,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.touch),
          margin: const EdgeInsets.only(bottom: AppSpacing.s2),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: selected ? page.accentSoft : own.background,
            borderRadius: BorderRadius.circular(page.radius),
            border: Border.all(
              color: selected ? page.accent : own.hairline,
              width: page.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              _SkinSwatch(tokens: own),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  skinLabel(skin, l10n),
                  style: ownType.subtitle.copyWith(color: own.ink),
                ),
              ),
              if (selected)
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: page.accent,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tiny live swatch: the skin's page, its hairline, its radius, its accent.
class _SkinSwatch extends StatelessWidget {
  const _SkinSwatch({required this.tokens});

  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius.clamp(2.0, 12.0).toDouble()),
        border: Border.all(
          color: tokens.hairline,
          width: tokens.borderWidth.clamp(1.0, 2.0).toDouble(),
        ),
        boxShadow: tokens.hasShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: tokens.ink.withValues(alpha: 0.30),
                  offset: tokens.shadowOffset,
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          'Aa',
          style: TextStyle(
            fontFamily: tokens.fontHeading,
            fontSize: 14,
            height: 1,
            fontWeight: FontWeight.w400,
            color: tokens.ink,
          ),
        ),
      ),
    );
  }
}
