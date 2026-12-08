import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/design/app_motion.dart';
import 'package:pomodoro/core/design/app_theme.dart';
import 'package:pomodoro/features/scenes/application/scene_providers.dart';
import 'package:pomodoro/features/scenes/domain/scene.dart';
import 'package:pomodoro/features/scenes/domain/scene_registry.dart';
import 'package:pomodoro/features/scenes/presentation/scene_view.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/application/timer_state.dart';

/// The living background behind the app.
///
/// Sits under everything and never takes a tap. Only the timer tab shows it:
/// the lists and settings get the quiet skin background, so the scene stays a
/// reward for focusing rather than wallpaper.
class SceneLayer extends ConsumerWidget {
  const SceneLayer({super.key, required this.visible, this.scrim = 0.34});

  final bool visible;
  final double scrim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PomodoroSettings settings = ref.watch(settingsProvider);

    final Scene? scene = switch (settings.sceneId) {
      SceneRegistry.noneId => null,
      SceneRegistry.randomId =>
        SceneRegistry.forDay(DateTime.now()) ?? SceneRegistry.fallback,
      final String id => SceneRegistry.byId(id) ?? SceneRegistry.fallback,
    };

    if (scene == null) return const SizedBox.shrink();

    // Watching the whole snapshot is deliberate: the layer is two widgets deep
    // and it needs the progress every second to interpolate between snapshots.
    final TimerState timer = ref.watch(timerProvider);
    final double? scrub = ref.watch(debugSceneProgressProvider);

    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: context.motion(AppMotion.crossFade),
        curve: AppMotion.ease,
        child: SceneView(
          scene: scene,
          progress: scrub ?? timer.progress,
          phase: timer.phase,
          running: timer.isRunning && scrub == null && visible,
          quality: ref.watch(sceneQualityProvider),
          reduceMotion: context.reduceMotion,
          seed: scene.id.hashCode,
          scrim: scrim,
          onFrame: (Duration delta) =>
              ref.read(sceneQualityProvider.notifier).reportFrame(delta),
        ),
      ),
    );
  }
}
