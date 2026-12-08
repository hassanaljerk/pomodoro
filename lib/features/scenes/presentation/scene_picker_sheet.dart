import 'dart:async';

// ignore_for_file: deprecated_member_use
// See `app.dart`: the Material import path is deprecated in Flutter 3.50.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_spacing.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/core/widgets/app_icon.dart';
import 'package:pomodoro/core/widgets/pressable.dart';
import 'package:pomodoro/features/scenes/domain/scene.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/scenes/domain/scene_registry.dart';
import 'package:pomodoro/features/scenes/presentation/scene_view.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/l10n/l10n.dart';

/// Opens the scene picker and stores the choice.
Future<void> openScenePicker(BuildContext context, WidgetRef ref) async {
  final String? id = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0x00000000),
    barrierColor: const Color(0xCC000000),
    elevation: 0,
    enableDrag: false,
    builder: (BuildContext context) => _ScenePickerSheet(
      selected: ref.read(settingsProvider).sceneId,
    ),
  );

  if (id == null) return;
  unawaited(ref.read(settingsProvider.notifier).setSceneId(id));
}

class _ScenePickerSheet extends StatelessWidget {
  const _ScenePickerSheet({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final AppLocalizations l10n = context.l10n;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s2,
        end: AppSpacing.s2,
        top: AppSpacing.s2,
        bottom: AppSpacing.s2 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.hairline, width: t.borderWidth),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s5,
          AppSpacing.s4,
          AppSpacing.s5,
          AppSpacing.s3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.chooseScene, style: type.overline),
            const SizedBox(height: AppSpacing.s3),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 380),
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  _SceneRow(
                    label: l10n.noScene,
                    selected: selected == SceneRegistry.noneId,
                    onTap: () =>
                        Navigator.of(context).pop(SceneRegistry.noneId),
                  ),
                  _SceneRow(
                    label: l10n.randomScene,
                    selected: selected == SceneRegistry.randomId,
                    onTap: () =>
                        Navigator.of(context).pop(SceneRegistry.randomId),
                  ),
                  for (final Scene scene in SceneRegistry.all)
                    _SceneRow(
                      label: scene.name(l10n),
                      selected: selected == scene.id,
                      thumbnail: scene,
                      onTap: () => Navigator.of(context).pop(scene.id),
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

class _SceneRow extends StatelessWidget {
  const _SceneRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.thumbnail,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Scene? thumbnail;

  @override
  Widget build(BuildContext context) {
    final AppTokens t = context.tokens;
    final AppType type = context.type;
    final Scene? scene = thumbnail;

    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.hairline, width: t.borderWidth),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: Row(
          children: <Widget>[
            if (scene != null) ...<Widget>[
              // A live thumbnail: the real scene, painted small and still.
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  width: 76,
                  height: 44,
                  child: SceneView(
                    scene: scene,
                    progress: scene.thumbnailProgress,
                    phase: SessionType.focus,
                    running: false,
                    quality: SceneQuality.low,
                    reduceMotion: true,
                    scrim: 0,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.body.copyWith(color: selected ? t.ink : t.muted),
              ),
            ),
            if (selected)
              AppIcon(AppIconType.check, size: 16, color: t.accent),
          ],
        ),
      ),
    );
  }
}
