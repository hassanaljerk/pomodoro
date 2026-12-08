import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';

final NotifierProvider<SceneQualityController, SceneQuality>
    sceneQualityProvider =
    NotifierProvider<SceneQualityController, SceneQuality>(
  SceneQualityController.new,
);

/// Picks the tier a scene draws at.
///
/// `auto` starts high and steps down once the frames it is given are
/// consistently over budget — measured from the scene's own ticker, so it
/// reflects what this device can actually do with this scene.
class SceneQualityController extends Notifier<SceneQuality> {
  int _slowFrames = 0;

  static const int _budgetMicros = 22000;
  static const int _patience = 90;

  @override
  SceneQuality build() {
    _slowFrames = 0;
    return switch (ref.watch(settingsProvider).sceneQuality) {
      SceneQualityPreference.high => SceneQuality.high,
      SceneQualityPreference.low => SceneQuality.low,
      SceneQualityPreference.auto => SceneQuality.high,
    };
  }

  /// Called once per rendered frame with the time since the previous one.
  void reportFrame(Duration delta) {
    if (ref.read(settingsProvider).sceneQuality !=
        SceneQualityPreference.auto) {
      return;
    }
    if (state != SceneQuality.high) return;

    if (delta.inMicroseconds > _budgetMicros) {
      _slowFrames += 1;
    } else if (_slowFrames > 0) {
      _slowFrames -= 1;
    }

    if (_slowFrames >= _patience) {
      _slowFrames = 0;
      state = SceneQuality.low;
    }
  }
}

/// Debug-only: pins the scene to one progress value so a scene can be examined
/// at any point of its run. Null means "follow the timer".
final NotifierProvider<DebugSceneProgress, double?> debugSceneProgressProvider =
    NotifierProvider<DebugSceneProgress, double?>(DebugSceneProgress.new);

class DebugSceneProgress extends Notifier<double?> {
  @override
  double? build() => null;

  void update(double? value) => state = value;
}
