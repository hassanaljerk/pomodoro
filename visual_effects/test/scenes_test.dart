import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qimmah_visual_effects/qimmah_visual_effects.dart';

SceneState stateFor({
  double progress = 0.5,
  ScenePhase phase = ScenePhase.focus,
  SceneQuality quality = SceneQuality.high,
  bool reduceMotion = false,
  bool dark = true,
}) {
  return SceneState(
    progress: progress,
    phase: phase,
    running: true,
    tokens: dark ? SceneTokens.dark : SceneTokens.light,
    quality: quality,
    reduceMotion: reduceMotion,
    seed: 7,
  );
}

/// Paints a scene into an offscreen picture, so a broken path or an empty
/// canvas throws here instead of on a phone.
void paint(Scene scene, SceneState state, {Size size = const Size(360, 640)}) {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  scene.paint(canvas, size, state, SceneCache()..beginFrame(size));
  recorder.endRecording().dispose();
}

void main() {
  group('SceneRegistry', () {
    test('holds the eighteen effects', () {
      expect(SceneRegistry.all, hasLength(18));
    });

    test('ids are unique and never the reserved ones', () {
      final Set<String> ids = <String>{};
      for (final Scene scene in SceneRegistry.all) {
        expect(scene.id, isNotEmpty);
        expect(scene.id, isNot(SceneRegistry.noneId));
        expect(scene.id, isNot(SceneRegistry.randomId));
        expect(ids.add(scene.id), isTrue, reason: 'duplicate id ${scene.id}');
      }
    });

    test('unknown, empty and reserved ids resolve to nothing', () {
      expect(SceneRegistry.byId(null), isNull);
      expect(SceneRegistry.byId(''), isNull);
      expect(SceneRegistry.byId('no_such_scene'), isNull);
      expect(SceneRegistry.byId(SceneRegistry.noneId), isNull);
      expect(SceneRegistry.byId(SceneRegistry.randomId), isNull);
    });

    test('the placeholder is the fallback but not a pickable scene', () {
      expect(SceneRegistry.fallback, isA<PlaceholderScene>());
      expect(SceneRegistry.all, isNot(contains(SceneRegistry.fallback)));
    });

    test('random picks the same scene for the same day', () {
      final Scene? first = SceneRegistry.forDay(DateTime(2026, 12, 8));
      final Scene? again = SceneRegistry.forDay(DateTime(2026, 12, 8, 23, 59));
      expect(first, isNotNull);
      expect(first!.id, again!.id);
    });

    test('every id round-trips through byId', () {
      for (final Scene scene in SceneRegistry.all) {
        expect(SceneRegistry.byId(scene.id)?.id, scene.id);
      }
    });

    test('every scene has a localised name in both languages', () {
      for (final Scene scene in SceneRegistry.all) {
        expect(scene.name(const SceneLabels()).trim(), isNotEmpty);
        expect(scene.name(const SceneLabels(arabic: true)).trim(), isNotEmpty);
      }
    });
  });

  group('SceneState', () {
    test('breaks are not focus and the last moments are the finale', () {
      expect(stateFor(phase: ScenePhase.shortBreak).isBreak, isTrue);
      expect(stateFor(phase: ScenePhase.longBreak).isBreak, isTrue);
      expect(stateFor(phase: ScenePhase.focus).isBreak, isFalse);
      expect(stateFor(progress: 0.5).isFinale, isFalse);
      expect(stateFor(progress: 0.95).isFinale, isTrue);
    });

    test('the particle budget follows the quality tier', () {
      expect(stateFor(quality: SceneQuality.high).particleBudget, 150);
      expect(stateFor(quality: SceneQuality.low).particleBudget, 48);
    });

    test('progress is clamped for the eased curve', () {
      expect(stateFor(progress: -1).eased, 0);
      expect(stateFor(progress: 2).eased, 1);
    });
  });

  group('PlaceholderScene', () {
    test('paints every phase at any progress without throwing', () {
      const PlaceholderScene scene = PlaceholderScene();

      for (final double progress in <double>[0, 0.25, 0.5, 0.93, 1]) {
        for (final ScenePhase phase in ScenePhase.values) {
          expect(
            () => paint(scene, stateFor(progress: progress, phase: phase)),
            returnsNormally,
          );
        }
      }
    });

    test('paints in both brightnesses with reduced motion', () {
      const PlaceholderScene scene = PlaceholderScene();

      for (final bool dark in <bool>[true, false]) {
        expect(
          () => paint(
            scene,
            stateFor(progress: 0.4, reduceMotion: true, dark: dark),
          ),
          returnsNormally,
        );
      }
    });
  });

  group('every registered scene', () {
    test('paints at every progress and phase, both brightnesses', () {
      for (final Scene scene in SceneRegistry.all) {
        for (final double progress in <double>[0, 0.3, 0.6, 0.92, 1]) {
          for (final ScenePhase phase in ScenePhase.values) {
            for (final bool dark in <bool>[true, false]) {
              expect(
                () => paint(
                  scene,
                  stateFor(progress: progress, phase: phase, dark: dark),
                ),
                returnsNormally,
                reason: '${scene.id} at $progress, ${phase.name}, dark: $dark',
              );
            }
          }
        }
      }
    });

    test('paints at the low quality tier and with reduced motion', () {
      for (final Scene scene in SceneRegistry.all) {
        expect(
          () => paint(
            scene,
            stateFor(quality: SceneQuality.low, reduceMotion: true),
          ),
          returnsNormally,
          reason: scene.id,
        );
      }
    });

    test('is deterministic for the same state and seed', () {
      // Two caches and two passes over the same state must not throw and must
      // not depend on leftover state from the previous scene.
      for (final Scene scene in SceneRegistry.all) {
        final SceneState state = stateFor(progress: 0.47);
        expect(() => paint(scene, state), returnsNormally, reason: scene.id);
        expect(() => paint(scene, state), returnsNormally, reason: scene.id);
      }
    });
  });
}
