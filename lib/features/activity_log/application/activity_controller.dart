import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/features/activity_log/domain/activity_stats.dart';
import 'package:pomodoro/features/activity_log/domain/pomodoro_session.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';

final AsyncNotifierProvider<ActivityController, ActivityStats> activityProvider =
    AsyncNotifierProvider<ActivityController, ActivityStats>(
  ActivityController.new,
);

class ActivityController extends AsyncNotifier<ActivityStats> {
  @override
  Future<ActivityStats> build() async {
    final SessionRepository repository = ref.watch(sessionRepositoryProvider);
    final DateTime now = ref.watch(clockProvider)();

    final List<PomodoroSession> sessions = await repository.recent();
    return ActivityStats.fromSessions(sessions, now: now);
  }

  void refresh() => ref.invalidateSelf();
}
