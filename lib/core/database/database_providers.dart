import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/database/app_database.dart';
import 'package:pomodoro/features/activity_log/data/sqflite_session_repository.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
import 'package:pomodoro/features/review/data/sqflite_review_repository.dart';
import 'package:pomodoro/features/review/domain/review_repository.dart';
import 'package:pomodoro/features/tasks/data/sqflite_task_repository.dart';
import 'package:pomodoro/features/tasks/domain/task_repository.dart';

/// The single database handle for the app. Closing it is tied to the provider
/// lifetime so tests can dispose a container without leaking a file handle.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final Provider<TaskRepository> taskRepositoryProvider =
    Provider<TaskRepository>((ref) {
  return SqfliteTaskRepository(ref.watch(appDatabaseProvider));
});

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>((ref) {
  return SqfliteSessionRepository(ref.watch(appDatabaseProvider));
});

final Provider<ReviewRepository> reviewRepositoryProvider =
    Provider<ReviewRepository>((ref) {
  return SqfliteReviewRepository(ref.watch(appDatabaseProvider));
});
