import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoro/core/clock.dart';
import 'package:pomodoro/core/database/database_providers.dart';
import 'package:pomodoro/features/activity_log/domain/session_repository.dart';
import 'package:pomodoro/features/review/domain/review_item.dart';
import 'package:pomodoro/features/review/domain/review_repository.dart';
import 'package:pomodoro/features/review/domain/review_schedule.dart';
import 'package:pomodoro/features/tasks/domain/task_item.dart';
import 'package:pomodoro/features/tasks/domain/task_repository.dart';

/// A review row joined with its task and the duration the smart timer suggests.
class ReviewEntry {
  const ReviewEntry({
    required this.review,
    required this.task,
    required this.suggestedMinutes,
    required this.originalMinutes,
    required this.estimated,
    required this.dueToday,
    required this.overdue,
  });

  final ReviewItem review;
  final TaskItem task;
  final int suggestedMinutes;

  /// The study length the suggestion was derived from, or null when the task
  /// has no logged time and no planned length either.
  final int? originalMinutes;

  /// True when there is no logged study time, so the suggestion is based on
  /// the task's planned duration (or the five-minute floor) instead.
  final bool estimated;

  /// Snapshot of the due state at the moment the list was built.
  final bool dueToday;
  final bool overdue;

  int get stage => review.stage;
  DateTime? get dueAt => review.nextDueAt;
  bool get mastered => review.mastered;

  bool isDueBy(DateTime day) => review.isDueBy(day);
  bool isOverdueAt(DateTime now) => review.isOverdueAt(now);
}

final AsyncNotifierProvider<ReviewsController, List<ReviewEntry>>
    reviewsProvider =
    AsyncNotifierProvider<ReviewsController, List<ReviewEntry>>(
  ReviewsController.new,
);

/// Owns the review schedule view: due, upcoming and mastered, always linked to
/// the original task. It never creates a second task.
class ReviewsController extends AsyncNotifier<List<ReviewEntry>> {
  @override
  Future<List<ReviewEntry>> build() async {
    final ReviewRepository reviews = ref.watch(reviewRepositoryProvider);
    final TaskRepository tasks = ref.watch(taskRepositoryProvider);
    final SessionRepository sessions = ref.watch(sessionRepositoryProvider);
    final DateTime now = ref.watch(clockProvider)();

    final List<ReviewItem> rows = await reviews.all();
    final List<TaskItem> taskRows = await tasks.all();
    final Map<int, int> seconds = await sessions.focusSecondsByTask();

    final Map<int, TaskItem> byId = <int, TaskItem>{
      for (final TaskItem task in taskRows)
        if (task.id != null) task.id!: task,
    };

    final List<ReviewEntry> entries = <ReviewEntry>[];
    final DateTime endOfToday =
        DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    for (final ReviewItem review in rows) {
      final TaskItem? task = byId[review.taskId];
      if (task == null) continue;

      final int studied = seconds[review.taskId] ?? 0;
      final bool estimated = studied <= 0;
      final int? originalMinutes = estimated
          ? (task.durationMinutes > 0 ? task.durationMinutes : null)
          : (studied / 60).ceil();

      entries.add(
        ReviewEntry(
          review: review,
          task: task,
          suggestedMinutes: ReviewSchedule.reviewMinutes(originalMinutes),
          originalMinutes: originalMinutes,
          estimated: estimated,
          dueToday: review.isDueBy(endOfToday),
          overdue: review.isOverdueAt(now),
        ),
      );
    }

    // Due first (oldest due first), then upcoming, then mastered.
    entries.sort((ReviewEntry a, ReviewEntry b) {
      if (a.mastered != b.mastered) return a.mastered ? 1 : -1;
      final DateTime? da = a.dueAt;
      final DateTime? db = b.dueAt;
      if (da == null && db == null) return a.task.title.compareTo(b.task.title);
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });

    // The clock is watched for the day boundary: the due flags above are a
    // snapshot, so a midnight rollover rebuilds the list.
    return entries;
  }

  ReviewEntry? entryFor(int taskId) {
    for (final ReviewEntry entry in state.value ?? const <ReviewEntry>[]) {
      if (entry.review.taskId == taskId) return entry;
    }
    return null;
  }

  /// Records a successful review and reschedules. Called by the timer only when
  /// the review phase reached zero.
  Future<void> complete(int taskId, DateTime reviewedAt) async {
    await ref.read(reviewRepositoryProvider).complete(taskId, reviewedAt);
    ref.invalidateSelf();
  }

  void refresh() => ref.invalidateSelf();
}
