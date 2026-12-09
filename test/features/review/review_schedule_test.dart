import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro/features/review/domain/review_item.dart';
import 'package:pomodoro/features/review/domain/review_schedule.dart';

void main() {
  group('ReviewSchedule', () {
    test('the five intervals are 1, 3, 7, 14 and 30 days', () {
      expect(ReviewSchedule.intervalDays, <int>[1, 3, 7, 14, 30]);
      expect(ReviewSchedule.daysForStage(1), 1);
      expect(ReviewSchedule.daysForStage(2), 3);
      expect(ReviewSchedule.daysForStage(3), 7);
      expect(ReviewSchedule.daysForStage(4), 14);
      expect(ReviewSchedule.daysForStage(5), 30);
    });

    test('nextDue follows the stage and stops at mastery', () {
      final DateTime completed = DateTime(2026, 12, 1, 18);

      expect(
        ReviewSchedule.nextDue(completed, 0),
        completed.add(const Duration(days: 1)),
      );
      expect(
        ReviewSchedule.nextDue(completed, 1),
        completed.add(const Duration(days: 3)),
      );
      expect(
        ReviewSchedule.nextDue(completed, 4),
        completed.add(const Duration(days: 30)),
      );
      expect(ReviewSchedule.nextDue(completed, 5), isNull);
    });

    test('the smart timer takes 30% and matches the brief examples', () {
      expect(ReviewSchedule.reviewMinutes(25), 7);
      expect(ReviewSchedule.reviewMinutes(50), 15);
      expect(ReviewSchedule.reviewMinutes(100), 30);
    });

    test('the smart timer never goes below five minutes', () {
      expect(ReviewSchedule.reviewMinutes(1), 5);
      expect(ReviewSchedule.reviewMinutes(10), 5);
      expect(ReviewSchedule.reviewMinutes(15), 5);
    });

    test('a missing study time falls back to five minutes', () {
      expect(ReviewSchedule.reviewMinutes(null), 5);
      expect(ReviewSchedule.reviewMinutes(0), 5);
      expect(ReviewSchedule.reviewMinutes(-20), 5);
    });
  });

  group('ReviewItem', () {
    ReviewItem item({
      int completedCount = 0,
      DateTime? nextDueAt,
      bool mastered = false,
    }) {
      return ReviewItem(
        taskId: 1,
        completedCount: completedCount,
        nextDueAt: nextDueAt,
        mastered: mastered,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
    }

    test('the stage is one-based and capped at five', () {
      expect(item().stage, 1);
      expect(item(completedCount: 2).stage, 3);
      expect(item(completedCount: 5, mastered: true).stage, 5);
    });

    test('due is today or earlier, overdue only from an earlier day', () {
      final DateTime now = DateTime(2026, 12, 5, 14);
      final DateTime endOfToday = DateTime(2026, 12, 6);

      // Due earlier today: due, but the day has not been missed.
      final ReviewItem due = item(nextDueAt: DateTime(2026, 12, 5, 9));
      expect(due.isDueBy(endOfToday), isTrue);
      expect(due.isOverdueAt(now), isFalse);

      // A whole day has passed: the review is late.
      final ReviewItem yesterday = item(nextDueAt: DateTime(2026, 12, 4, 23));
      expect(yesterday.isDueBy(endOfToday), isTrue);
      expect(yesterday.isOverdueAt(now), isTrue);

      final ReviewItem laterToday = item(nextDueAt: DateTime(2026, 12, 5, 23));
      expect(laterToday.isDueBy(endOfToday), isTrue);
      expect(laterToday.isOverdueAt(now), isFalse);

      final ReviewItem future = item(nextDueAt: DateTime(2026, 12, 9));
      expect(future.isDueBy(endOfToday), isFalse);
      expect(future.isOverdueAt(now), isFalse);
    });

    test('a mastered task is never due', () {
      final ReviewItem mastered = item(
        completedCount: 5,
        mastered: true,
        nextDueAt: DateTime(2026, 1, 1),
      );
      expect(mastered.isDueBy(DateTime(2027, 1, 1)), isFalse);
      expect(mastered.isOverdueAt(DateTime(2027, 1, 1)), isFalse);
    });

    test('a row round trips through its SQLite representation', () {
      final ReviewItem original = item(
        completedCount: 2,
        nextDueAt: DateTime(2026, 12, 9),
      );
      final ReviewItem copy = ReviewItem.fromRow(<String, Object?>{
        'id': 4,
        ...original.toRow(),
      });

      expect(copy.id, 4);
      expect(copy.taskId, 1);
      expect(copy.completedCount, 2);
      expect(copy.nextDueAt, DateTime(2026, 12, 9));
    });
  });
}
