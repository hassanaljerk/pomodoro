import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/core/widgets/app_button.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';

import '../../support/fake_repositories.dart';

const ValueKey<String> _reviewScreen = ValueKey<String>('review-screen');

/// A task completed three days ago is already overdue at its first review.
Future<(FakeTaskRepository, FakeReviewRepository)> seeded() async {
  final FakeTaskRepository tasks = FakeTaskRepository();
  final FakeReviewRepository reviews = FakeReviewRepository();
  final TaskItem task = await tasks.create('Read chapter 3');
  await tasks.update(task.copyWith(completed: true));
  await reviews.enroll(
    task.id!,
    DateTime.now().subtract(const Duration(days: 3)),
  );
  return (tasks, reviews);
}

Widget buildApp(
  FakeTaskRepository tasks,
  FakeReviewRepository reviews,
  FakeSessionRepository sessions, {
  PomodoroSettings? settings,
}) {
  return ProviderScope(
    overrides: <Override>[
      taskRepositoryProvider.overrideWithValue(tasks),
      sessionRepositoryProvider.overrideWithValue(sessions),
      reviewRepositoryProvider.overrideWithValue(reviews),
      notificationServiceProvider
          .overrideWithValue(RecordingNotificationService()),
      if (settings != null)
        initialSettingsProvider.overrideWithValue(settings),
    ],
    child: const PomodoroApp(),
  );
}

/// The other tabs stay in the [IndexedStack], so a title can appear twice in
/// the tree; assertions about this screen must be scoped to it.
Finder insideReview(Finder matching) =>
    find.descendant(of: find.byKey(_reviewScreen), matching: matching);

void main() {
  testWidgets('a due review is listed and starting it hands the timer the stage',
      (WidgetTester tester) async {
    final (FakeTaskRepository tasks, FakeReviewRepository reviews) =
        await seeded();
    final FakeSessionRepository sessions = FakeSessionRepository();

    await tester.pumpWidget(buildApp(tasks, reviews, sessions));
    await tester.tap(find.byKey(const ValueKey<String>('nav-review')));
    await tester.pumpAndSettle();

    expect(insideReview(find.text('Read chapter 3')), findsOneWidget);
    expect(insideReview(find.text('Start review')), findsOneWidget);
    expect(insideReview(find.textContaining('Review 1 of 5')), findsOneWidget);
    expect(insideReview(find.text('Review timeline')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(insideReview(find.text('Start review')));
    await tester.pumpAndSettle();

    // The sheet proposes 30% of the study time; its button starts the phase.
    expect(find.text('Review length'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Start review'));

    // The running phase owns a ticker, so the tree never settles again: pump
    // the pop, the frame that hands the phase over, and the dial repaint.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack)).index,
      0,
    );
    expect(find.textContaining('Review mode'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Stop the ticker so the test does not end with a pending timer.
    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the review tab survives 1.3 text at 360x640 in Arabic',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final (FakeTaskRepository tasks, FakeReviewRepository reviews) =
        await seeded();

    await tester.pumpWidget(
      buildApp(
        tasks,
        reviews,
        FakeSessionRepository(),
        settings: PomodoroSettings.defaults
            .copyWith(language: AppLanguage.arabic),
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-review')));
    await tester.pumpAndSettle();

    expect(insideReview(find.text('المراجعة')), findsOneWidget);
    expect(insideReview(find.text('Read chapter 3')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The timeline sits below the fold at this size, so it is not built until
    // the list scrolls; scrolling lays out the rows the fix ellipsises.
    await tester.drag(find.byKey(_reviewScreen), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(insideReview(find.text('مسار المراجعة')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
