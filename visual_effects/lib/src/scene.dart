import 'package:flutter/widgets.dart';
import 'package:qimmah_visual_effects/src/scene_labels.dart';
import 'package:qimmah_visual_effects/src/scene_phase.dart';
import 'package:qimmah_visual_effects/src/scene_quality.dart';
import 'package:qimmah_visual_effects/src/scene_tokens.dart';

/// Everything a scene is allowed to know about one frame.
///
/// A scene never reads a provider, a clock or the timer: it gets this snapshot
/// and paints. That keeps every scene a pure function of its inputs, which is
/// what makes them cheap to test and safe to run at 60fps.
@immutable
class SceneState {
  const SceneState({
    required this.progress,
    required this.phase,
    required this.running,
    required this.tokens,
    required this.quality,
    required this.reduceMotion,
    required this.seed,
  });

  /// 0 at the start of the phase, 1 at the end. Interpolated between the
  /// timer's one-second snapshots, so it moves smoothly.
  final double progress;

  final ScenePhase phase;
  final bool running;

  /// The live design tokens: palette, accent, radius. Scenes follow the skin.
  final SceneTokens tokens;

  final SceneQuality quality;
  final bool reduceMotion;

  /// Per-scene constant, so a layout that is random is random only once.
  final int seed;

  bool get isBreak => phase != ScenePhase.focus;

  /// The last moments of a phase: scenes may allow themselves a climax.
  bool get isFinale => progress > 0.92;

  /// A cheap value in 0..1 that follows the same progress but eases, for
  /// scenes that want a softer curve than the clock.
  double get eased => Curves.easeInOut.transform(progress.clamp(0.0, 1.0));

  /// How many particles this frame may draw.
  int get particleBudget => switch (quality) {
        SceneQuality.high => 150,
        SceneQuality.low => 48,
      };

  SceneState copyWith({double? progress, SceneQuality? quality}) {
    return SceneState(
      progress: progress ?? this.progress,
      phase: phase,
      running: running,
      tokens: tokens,
      quality: quality ?? this.quality,
      reduceMotion: reduceMotion,
      seed: seed,
    );
  }
}

/// A per-view scratch space for paths, paints and seeded layouts.
///
/// Rebuilding a [Path] or a gradient every frame is the usual way a scene drops
/// frames, so scenes are expected to build them once and keep them here. The
/// cache is cleared whenever the canvas changes size.
class SceneCache {
  final Map<Object, Object> _entries = <Object, Object>{};
  Size? _size;

  /// Called by the view before painting; drops everything if the size changed.
  void beginFrame(Size size) {
    if (_size == size) return;
    _size = size;
    _entries.clear();
  }

  /// Returns the cached value for [key], building and storing it on first use.
  T get<T>(Object key, T Function() build) {
    final Object? hit = _entries[key];
    if (hit is T) return hit;
    final T value = build();
    _entries[key] = value as Object;
    return value;
  }

  /// Drops one entry, e.g. when a value depends on progress.
  void evict(Object key) => _entries.remove(key);

  void clear() => _entries.clear();
}

/// One living background.
///
/// Implementations draw into the whole canvas with their own palette and are
/// expected to be deterministic for a given [SceneState]: same progress, same
/// picture. No widget building, no animation controllers, no side effects.
abstract class Scene {
  const Scene();

  /// Stable id, stored in settings. Never reuse or rename one.
  String get id;

  /// Localised name for the picker.
  String name(SceneLabels l10n);

  /// Progress used for the picker thumbnail, where a scene should look alive.
  double get thumbnailProgress => 0.62;

  /// Draws one frame. [size] is the whole background, not a box.
  ///
  /// [cache] survives between frames for this view; use it for anything that is
  /// not a function of [SceneState.progress].
  void paint(Canvas canvas, Size size, SceneState state, SceneCache cache);
}
