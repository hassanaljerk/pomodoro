import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/core/design/app_tokens.dart';
import 'package:pomodoro/features/scenes/domain/scene.dart';
import 'package:pomodoro/features/scenes/domain/scene_quality.dart';
import 'package:pomodoro/features/scenes/domain/scene_registry.dart';
import 'package:pomodoro/features/scenes/scenes/placeholder_scene.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';

SceneState stateFor({
  double progress = 0.5,
  SessionType phase = SessionType.focus,
  SceneQuality quality = SceneQuality.high,
}) {
  return SceneState(
    progress: progress,
    phase: phase,
    running: true,
    tokens: AppTokens.base(AppSkin.industrial, Brightness.dark),
    quality: quality,
    reduceMotion: false,
    seed: 7,
  );
}

/// Paints a scene into an offscreen picture and returns its size.
Size paint(Scene scene, SceneState state, {Size size = const Size(360, 640)}) {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  scene.paint(canvas, size, state, SceneCache()..beginFrame(size));
  recorder.endRecording().dispose();
  return size;
}

void main() {
  group('SceneRegistry', () {
    test('unknown, empty and null ids resolve to nothing', () {
      expect(SceneRegistry.byId(null), isNull);
      expect(SceneRegistry.byId(''), isNull);
      expect(SceneRegistry.byId('no_such_scene'), isNull);
    });

    test('the placeholder is the fallback but not a pickable scene', () {
      expect(SceneRegistry.fallback, isA<PlaceholderScene>());
      expect(SceneRegistry.all, isNot(contains(SceneRegistry.fallback)));
    });

    test('the two special ids are not treated as scenes', () {
      expect(SceneRegistry.byId(SceneRegistry.noneId), isNull);
      expect(SceneRegistry.byId(SceneRegistry.randomId), isNull);
    });

    test('random picks the same scene for the same day', () {
      final Scene? first = SceneRegistry.forDay(DateTime(2026, 12, 8));
      final Scene? again = SceneRegistry.forDay(DateTime(2026, 12, 8, 23, 59));
      expect(first?.id, again?.id);
    });
  });

  group('SceneState', () {
    test('breaks are not focus and the last moments are the finale', () {
      expect(stateFor(phase: SessionType.shortBreak).isBreak, isTrue);
      expect(stateFor(phase: SessionType.focus).isBreak, isFalse);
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
        for (final SessionType phase in SessionType.values) {
          expect(
            () => paint(scene, stateFor(progress: progress, phase: phase)),
            returnsNormally,
          );
        }
      }
    });

    test('paints in every skin and brightness', () {
      const PlaceholderScene scene = PlaceholderScene();

      for (final AppSkin skin in AppSkin.values) {
        for (final Brightness brightness in Brightness.values) {
          final SceneState state = SceneState(
            progress: 0.4,
            phase: SessionType.focus,
            running: false,
            tokens: AppTokens.base(skin, brightness),
            quality: SceneQuality.low,
            reduceMotion: true,
            seed: 1,
          );
          expect(() => paint(scene, state), returnsNormally);
        }
      }
    });
  });

  group('every registered scene', () {
    test('has a unique, non-reserved id', () {
      final Set<String> ids = <String>{};
      for (final Scene scene in SceneRegistry.all) {
        expect(scene.id, isNotEmpty);
        expect(scene.id, isNot(SceneRegistry.noneId));
        expect(scene.id, isNot(SceneRegistry.randomId));
        expect(ids.add(scene.id), isTrue, reason: 'duplicate id ${scene.id}');
      }
    });

    test('paints at every progress, phase and skin', () {
      for (final Scene scene in SceneRegistry.all) {
        for (final double progress in <double>[0, 0.3, 0.6, 0.92, 1]) {
          for (final SessionType phase in SessionType.values) {
            for (final AppSkin skin in AppSkin.values) {
              for (final Brightness brightness in Brightness.values) {
                final SceneState state = SceneState(
                  progress: progress,
                  phase: phase,
                  running: true,
                  tokens: AppTokens.base(skin, brightness),
                  quality: SceneQuality.high,
                  reduceMotion: false,
                  seed: 3,
                );
                expect(
                  () => paint(scene, state),
                  returnsNormally,
                  reason: '${scene.id} at $progress (${phase.name})',
                );
              }
            }
          }
        }
      }
    });
  });

  test('SceneQualityPreference survives a round trip through storage', () {
    for (final SceneQualityPreference preference
        in SceneQualityPreference.values) {
      expect(
        SceneQualityPreference.fromStorage(preference.name),
        preference,
      );
    }
    expect(SceneQualityPreference.fromStorage('nonsense'),
        SceneQualityPreference.auto);
    expect(SceneQualityPreference.fromStorage(null),
        SceneQualityPreference.auto);
  });
}
