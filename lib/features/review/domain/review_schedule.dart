/// The spaced-repetition schedule: five reviews, then mastery.
///
/// Kept pure and free of Flutter so the arithmetic is unit-tested without a
/// database or a widget tree.
abstract final class ReviewSchedule {
  /// Days until each review, in order. Index 0 is the first review after the
  /// task is completed, index 4 is the fifth and final review.
  static const List<int> intervalDays = <int>[1, 3, 7, 14, 30];

  /// How many successful reviews a task needs before it is mastered.
  static const int stageCount = 5;

  /// Days until the review at [stage] (1–5).
  static int daysForStage(int stage) {
    final int index = (stage - 1).clamp(0, stageCount - 1);
    return intervalDays[index];
  }

  /// The due instant after [completedCount] successful reviews.
  ///
  /// `completedCount == 0` schedules the first review one day after the task
  /// was completed; `completedCount == 5` means mastered, so there is no due
  /// date.
  static DateTime? nextDue(DateTime from, int completedCount) {
    if (completedCount >= stageCount) return null;
    final int index = completedCount.clamp(0, stageCount - 1);
    return from.add(Duration(days: intervalDays[index]));
  }

  /// The smart review length: 30% of the original study time, floored to a
  /// whole minute and never under five.
  ///
  /// `25 → 7`, `50 → 15`, `100 → 30`, matching the product brief.
  static int reviewMinutes(int? originalStudyMinutes) {
    if (originalStudyMinutes == null || originalStudyMinutes <= 0) return 5;
    final int suggested = (originalStudyMinutes * 0.30).floor();
    return suggested < 5 ? 5 : suggested;
  }
}
