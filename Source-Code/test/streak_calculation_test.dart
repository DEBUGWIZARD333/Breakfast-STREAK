import 'package:flutter_test/flutter_test.dart';

import 'package:breakfast_habit_streak/models/breakfast_habit.dart';
import 'package:breakfast_habit_streak/models/daily_breakfast_record.dart';

void main() {
  group('BreakfastHabit streak & completion calculations', () {
    test('returns zeros when there are no completed records', () {
      final habit = BreakfastHabit.fromRecords(const []);
      final today = DateTime(2026, 12, 31, 9, 30);

      expect(habit.currentStreak(today), 0);
      expect(habit.longestStreak(), 0);
      expect(habit.totalCompletedDays, 0);
      expect(habit.completionPercentage(today), 0);
    });

    test('counts consecutive days including today', () {
      final habit = BreakfastHabit([
        '2026-12-29',
        '2026-12-30',
        '2026-12-31',
      ]);
      final today = DateTime(2026, 12, 31, 8, 15);

      expect(habit.currentStreak(today), 3);
      expect(habit.longestStreak(), 3);
      expect(habit.totalCompletedDays, 3);
    });

    test('keeps current streak alive when today is still pending', () {
      final habit = BreakfastHabit([
        '2026-12-28',
        '2026-12-29',
        '2026-12-30',
      ]);
      final today = DateTime(2026, 12, 31, 7, 0);

      expect(habit.currentStreak(today), 3);
      expect(habit.longestStreak(), 3);
      expect(habit.totalCompletedDays, 3);
      expect(habit.statusOn(today, today), BreakfastDayStatus.pending);
    });

    test('resets current streak after missed day while preserving longest', () {
      final habit = BreakfastHabit([
        '2026-12-20',
        '2026-12-21',
        '2026-12-22',
        '2026-12-23',
        // Missed 2026-12-24
        '2026-12-25',
        '2026-12-26',
        // Missed 2026-12-27 and 2026-12-28
      ]);
      final today = DateTime(2026, 12, 28, 10, 0);

      expect(habit.currentStreak(today), 0);
      expect(habit.longestStreak(), 4);
      expect(habit.totalCompletedDays, 6);
    });

    test('deduplicates duplicate and conflicting records by dateKey', () {
      final habit = BreakfastHabit.fromRecords([
        DailyBreakfastRecord(
          dateKey: '2026-12-30',
          completed: true,
          updatedAt: DateTime(2026, 12, 30, 8, 0),
        ),
        DailyBreakfastRecord(
          dateKey: '2026-12-30',
          completed: true,
          updatedAt: DateTime(2026, 12, 30, 8, 30),
        ),
        DailyBreakfastRecord(
          dateKey: '2026-12-31',
          completed: true,
          updatedAt: DateTime(2026, 12, 31, 7, 45),
        ),
        DailyBreakfastRecord(
          dateKey: '2026-12-31',
          completed: false,
          updatedAt: DateTime(2026, 12, 31, 8, 0),
        ),
      ]);
      final today = DateTime(2026, 12, 31, 9, 0);

      expect(habit.totalCompletedDays, 1);
      expect(habit.currentStreak(today), 1);
      expect(habit.longestStreak(), 1);
      expect(
        habit.completedAtOn(DateTime(2026, 12, 30)),
        DateTime(2026, 12, 30, 8, 30),
      );
      expect(habit.isCompletedOn(today), isFalse);
    });

    test('handles month, year, and leap-year boundaries', () {
      final leapHabit = BreakfastHabit([
        '2024-02-28',
        '2024-02-29',
        '2024-03-01',
      ]);
      expect(leapHabit.currentStreak(DateTime(2024, 3, 1)), 3);
      expect(leapHabit.longestStreak(), 3);

      final yearBoundaryHabit = BreakfastHabit([
        '2026-12-30',
        '2026-12-31',
        '2027-01-01',
      ]);
      expect(yearBoundaryHabit.currentStreak(DateTime(2027, 1, 1)), 3);
      expect(yearBoundaryHabit.longestStreak(), 3);
    });

    test('handles late-night date boundaries and DST/timezone transitions', () {
      final dstSpringHabit = BreakfastHabit([
        '2026-03-07',
        '2026-03-08',
        '2026-03-09',
      ]);
      expect(dstSpringHabit.currentStreak(DateTime(2026, 3, 9, 23, 59)), 3);
      expect(dstSpringHabit.longestStreak(), 3);

      final dstFallHabit = BreakfastHabit([
        '2026-11-01',
        '2026-11-02',
      ]);
      expect(dstFallHabit.currentStreak(DateTime(2026, 11, 2, 0, 5)), 2);
      expect(dstFallHabit.longestStreak(), 2);

      // Uses the calendar date of the provided DateTime regardless of UTC vs local.
      final utcLateNight = DateTime.utc(2026, 12, 31, 23, 55);
      final habit = BreakfastHabit(['2026-12-30', '2026-12-31']);
      expect(habit.currentStreak(utcLateNight), 2);
    });
  });
}
