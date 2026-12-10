import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';

import 'support/fake_repositories.dart';

Widget buildApp({
  FakeTaskRepository? tasks,
  FakeSessionRepository? sessions,
}) {
  return ProviderScope(
    overrides: <Override>[
      taskRepositoryProvider.overrideWithValue(tasks ?? FakeTaskRepository()),
      sessionRepositoryProvider
          .overrideWithValue(sessions ?? FakeSessionRepository()),
      reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
      notificationServiceProvider
          .overrideWithValue(RecordingNotificationService()),
    ],
    child: const PomodoroApp(),
  );
}

int _tabIndex(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack)).index ?? 0;

void main() {
  testWidgets('boots into the timer tab', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());

    expect(find.byKey(const ValueKey<String>('timer-screen')), findsOneWidget);
    // The dial splits the clock around the colon so the colon can breathe.
    expect(find.text('25'), findsOneWidget);
    expect(find.text('00'), findsOneWidget);
    expect(find.text('Focus'), findsWidgets);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('No task selected'), findsOneWidget);
  });

  testWidgets('the bottom bar switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    expect(_tabIndex(tester), 0);

    await tester.tap(find.byKey(const ValueKey<String>('nav-tasks')));
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 1);

    await tester.tap(find.byKey(const ValueKey<String>('nav-review')));
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 2);

    await tester.tap(find.byKey(const ValueKey<String>('nav-history')));
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 3);

    await tester.tap(find.byKey(const ValueKey<String>('nav-home')));
    await tester.pumpAndSettle();
    expect(_tabIndex(tester), 0);
  });

  testWidgets('adding a task puts it in the list', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey<String>('nav-tasks')));
    await tester.pumpAndSettle();

    expect(find.text('No tasks yet'), findsOneWidget);

    // The add bar is one line until it is tapped.
    await tester.tap(find.text('Add a task'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'Write the report');
    await tester.pumpAndSettle();

    // The leading glyph is the submit affordance.
    await tester.tap(find.byKey(const ValueKey<String>('add-task-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Write the report'), findsOneWidget);
    expect(find.text('No tasks yet'), findsNothing);
  });

  testWidgets('start runs the countdown and pause resumes it',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);

    // Dispose the ticker so no timer outlives the test.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('skip moves to the break phase', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());

    // The home page scrolls like FocusFlow's; the skip control sits below the
    // fold on the 800x600 test surface.
    await tester.drag(
      find.byKey(const ValueKey<String>('timer-screen')),
      const Offset(0, -260),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('timer-skip')));
    await tester.pump();

    expect(find.text('Short break'), findsWidgets);
    expect(find.text('05'), findsOneWidget);
    expect(find.text('00'), findsOneWidget);
  });

  testWidgets('the About block carries the official brand mark',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey<String>('open-settings')));
    await tester.pumpAndSettle();

    // The About block is the last one; the settings list scrolls to it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1600));
    await tester.pumpAndSettle();

    final Finder mark = find.byKey(const ValueKey<String>('about-logo'));
    expect(mark, findsOneWidget);
    expect(
      (tester.widget<Image>(mark).image as AssetImage).assetName,
      'branding/generated/splash/qimmah_splash.png',
    );
    expect(tester.takeException(), isNull);
  });
}
