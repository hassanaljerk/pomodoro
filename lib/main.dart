import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/app.dart';

void main() {
  runApp(const ProviderScope(child: PomodoroApp()));
}
