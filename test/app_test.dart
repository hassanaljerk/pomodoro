import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/app.dart';
import 'package:pomodoro/core/constants/app_constants.dart';

void main() {
  testWidgets('app boots and shows the timer screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PomodoroApp()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
  });

  testWidgets('theme follows the platform brightness', (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const ProviderScope(child: PomodoroApp()));
    await tester.pumpAndSettle();

    final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
    expect(app.darkTheme?.colorScheme.brightness, Brightness.dark);
    expect(app.theme?.colorScheme.brightness, Brightness.light);
  });
}
