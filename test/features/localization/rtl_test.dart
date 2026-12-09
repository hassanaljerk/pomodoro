import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/core/notifications/notification_providers.dart';
import 'package:pomodoro/features/settings/application/settings_providers.dart';
import 'package:pomodoro/features/settings/domain/app_preferences.dart';
import 'package:pomodoro/features/settings/domain/pomodoro_settings.dart';

import '../../support/fake_repositories.dart';

Widget buildArabicApp() {
  return ProviderScope(
    overrides: <Override>[
      taskRepositoryProvider.overrideWithValue(FakeTaskRepository()),
      sessionRepositoryProvider.overrideWithValue(FakeSessionRepository()),
      reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
      notificationServiceProvider
          .overrideWithValue(RecordingNotificationService()),
      initialSettingsProvider.overrideWithValue(
        const PomodoroSettings(language: AppLanguage.arabic),
      ),
    ],
    child: const PomodoroApp(),
  );
}

void main() {
  testWidgets('Arabic is RTL, translated, and keeps Latin timer digits',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildArabicApp());
    await tester.pump();

    expect(find.text('لا توجد مهمة محددة'), findsOneWidget);
    // Latin digits, split around the colon, still read left to right.
    expect(find.text('25'), findsOneWidget);
    expect(find.text('00'), findsOneWidget);

    final BuildContext context =
        tester.element(find.byKey(const ValueKey<String>('timer-screen')));
    expect(Directionality.of(context), TextDirection.rtl);

    // The nav mirrors: Home sits on the right of History.
    final Rect home = tester.getRect(
      find.byKey(const ValueKey<String>('nav-home')),
    );
    final Rect history = tester.getRect(
      find.byKey(const ValueKey<String>('nav-history')),
    );
    expect(home.left, greaterThan(history.left));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Tasks and Activity are fully Arabic', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildArabicApp());
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.text('أضف مهمة'), findsOneWidget);
    expect(find.text('لا مهام بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey<String>('nav-history')));
    await tester.pumpAndSettle();
    expect(find.text('لا جلسات اليوم بعد'), findsOneWidget);
    expect(find.text('لا شيء مسجّل بعد'), findsOneWidget);
    expect(find.text('أفضل يوم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings opens in Arabic', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildArabicApp());
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('open-settings')));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العربية'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
