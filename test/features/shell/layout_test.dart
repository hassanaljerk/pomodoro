import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/timer/application/timer_controller.dart';
import 'package:pomodoro/features/timer/data/timer_snapshot_store.dart';
import 'package:pomodoro/features/timer/domain/session_type.dart';
import 'package:pomodoro/features/timer/domain/timer_engine.dart';
import 'package:pomodoro/features/timer/domain/timer_snapshot.dart';

import '../../support/fake_repositories.dart';

/// Pumps the whole app at a given logical size, text scale, language and
/// appearance, then visits every screen and fails on any layout exception.
///
/// This is the cheap stand-in for a device matrix: 360x640 is the smallest phone
/// the app targets, 430x932 a large one, and 1.3 is the largest text scale the
/// brief allows before layouts may clip.
Future<void> pumpApp(
  WidgetTester tester, {
  required Size size,
  required double textScale,
  required AppLanguage language,
  required AppAppearance appearance,
  MemoryTimerSnapshotStore? snapshots,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        taskRepositoryProvider.overrideWithValue(FakeTaskRepository()),
        sessionRepositoryProvider.overrideWithValue(FakeSessionRepository()),
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        notificationServiceProvider
            .overrideWithValue(RecordingNotificationService()),
        timerSnapshotStoreProvider
            .overrideWithValue(snapshots ?? MemoryTimerSnapshotStore()),
        initialSettingsProvider.overrideWithValue(
          PomodoroSettings.defaults.copyWith(
            language: language,
            appearance: appearance,
          ),
        ),
      ],
      child: const PomodoroApp(),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // A running timer owns a ticker, so the tree never settles.
    await tester.pump();
  }
}

/// Runs [body] while collecting layout errors, then fails with the full
/// diagnostic — including the widget and line that overflowed — instead of a
/// bare "A RenderFlex overflowed".
Future<void> step(
  WidgetTester tester,
  String where,
  Future<void> Function() body,
) async {
  final void Function(FlutterErrorDetails)? previous = FlutterError.onError;
  final List<FlutterErrorDetails> caught = <FlutterErrorDetails>[];
  FlutterError.onError = (FlutterErrorDetails details) {
    caught.add(details);
    FlutterError.dumpErrorToConsole(details, forceReport: true);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  expect(caught, isEmpty, reason: where);
}

void main() {
  const List<Size> sizes = <Size>[Size(360, 640), Size(430, 932)];
  const List<double> scales = <double>[1, 1.3];
  const List<AppLanguage> languages = <AppLanguage>[
    AppLanguage.english,
    AppLanguage.arabic,
  ];
  const List<AppAppearance> appearances = <AppAppearance>[
    AppAppearance.dark,
    AppAppearance.light,
  ];

  for (final Size size in sizes) {
    for (final double scale in scales) {
      for (final AppLanguage language in languages) {
        for (final AppAppearance appearance in appearances) {
          final String name = '${size.width.toInt()}x${size.height.toInt()}, '
              'text x$scale, ${language.name}, ${appearance.name}';

          testWidgets('every screen lays out at $name',
              (WidgetTester tester) async {
            await step(tester, 'timer: $name', () async {
              await pumpApp(
                tester,
                size: size,
                textScale: scale,
                language: language,
                appearance: appearance,
              );
            });

            await step(tester, 'tasks: $name', () async {
              await tester.tap(find.byKey(const ValueKey<String>('nav-tasks')));
              await tester.pumpAndSettle();
            });

            await step(tester, 'review: $name', () async {
              await tester.tap(find.byKey(const ValueKey<String>('nav-review')));
              await tester.pumpAndSettle();
            });

            await step(tester, 'history: $name', () async {
              await tester
                  .tap(find.byKey(const ValueKey<String>('nav-history')));
              await tester.pumpAndSettle();
            });

            await step(tester, 'settings: $name', () async {
              await tester.tap(find.byKey(const ValueKey<String>('nav-home')));
              await tester.pumpAndSettle();
              await tester
                  .tap(find.byKey(const ValueKey<String>('open-settings')));
              await tester.pumpAndSettle();
            });

            await step(tester, 'settings end: $name', () async {
              // Scroll the whole settings list: the bottom rows are the ones
              // that overflow first when the text is large.
              await tester.drag(
                find.byType(Scrollable).first,
                const Offset(0, -1200),
              );
              await tester.pumpAndSettle();
            });
          });
        }
      }
    }
  }

  testWidgets('a restored phase shows on the dial after a cold start',
      (WidgetTester tester) async {
    final DateTime now = DateTime.now();
    final MemoryTimerSnapshotStore snapshots = MemoryTimerSnapshotStore()
      ..snapshot = TimerSnapshot(
        phase: SessionType.focus,
        status: TimerStatus.running,
        phaseLength: const Duration(minutes: 25),
        accumulated: Duration.zero,
        phaseStartedAt: now.subtract(const Duration(minutes: 15)),
        runStartedAt: now.subtract(const Duration(minutes: 15)),
        focusCompleted: 1,
      );

    await pumpApp(
      tester,
      size: const Size(360, 640),
      textScale: 1,
      language: AppLanguage.english,
      appearance: AppAppearance.dark,
      snapshots: snapshots,
      settle: false,
    );
    // The restore lands a frame after the first build.
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Pause'), findsOneWidget);
    // A restored phase is no longer at the full 25:00 the app boots with.
    expect(find.text('25'), findsNothing);

    // Stop the ticker before the test ends.
    await tester.pumpWidget(const SizedBox());
  });
}
