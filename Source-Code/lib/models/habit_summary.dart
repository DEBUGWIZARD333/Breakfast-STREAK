import 'breakfast_habit.dart';

enum SummaryPeriod { weekly, monthly }

class HabitSummary {
  const HabitSummary({
    required this.period,
    required this.periodLabel,
    required this.completedDays,
    required this.missedDays,
    required this.pendingDays,
    required this.completionPercentage,
    required this.currentStreak,
    required this.bestStreakInPeriod,
    required this.longestOverallStreak,
  });

  final SummaryPeriod period;
  final String periodLabel;
  final int completedDays;
  final int missedDays;
  final int pendingDays;
  final int completionPercentage;
  final int currentStreak;
  final int bestStreakInPeriod;
  final int longestOverallStreak;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  factory HabitSummary.calculate({
    required BreakfastHabit habit,
    required SummaryPeriod period,
    required DateTime today,
  }) {
    final currentDay = DateTime.utc(today.year, today.month, today.day);
    final DateTime start;
    final int dayCount;
    final String label;

    switch (period) {
      case SummaryPeriod.weekly:
        start = currentDay.subtract(
          Duration(days: currentDay.weekday - DateTime.monday),
        );
        dayCount = 7;
        final end = start.add(const Duration(days: 6));
        label =
            '${_shortMonths[start.month - 1]} ${start.day} – '
            '${_shortMonths[end.month - 1]} ${end.day}';
      case SummaryPeriod.monthly:
        start = DateTime.utc(currentDay.year, currentDay.month, 1);
        dayCount = DateTime.utc(currentDay.year, currentDay.month + 1, 0).day;
        label = '${_months[currentDay.month - 1]} ${currentDay.year}';
    }

    var completed = 0;
    var missed = 0;
    var pending = 0;
    var runningStreak = 0;
    var bestInPeriod = 0;

    for (var i = 0; i < dayCount; i++) {
      final day = start.add(Duration(days: i));
      final status = habit.statusOn(
        DateTime(day.year, day.month, day.day),
        DateTime(currentDay.year, currentDay.month, currentDay.day),
      );
      switch (status) {
        case BreakfastDayStatus.completed:
          completed++;
          runningStreak++;
          if (runningStreak > bestInPeriod) {
            bestInPeriod = runningStreak;
          }
        case BreakfastDayStatus.missed:
          missed++;
          runningStreak = 0;
        case BreakfastDayStatus.pending:
          pending++;
          runningStreak = 0;
      }
    }

    final elapsedDays = completed + missed;
    final percentage = elapsedDays == 0
        ? 0
        : ((completed / elapsedDays) * 100).round().clamp(0, 100);

    return HabitSummary(
      period: period,
      periodLabel: label,
      completedDays: completed,
      missedDays: missed,
      pendingDays: pending,
      completionPercentage: percentage,
      currentStreak: habit.currentStreak(
        DateTime(currentDay.year, currentDay.month, currentDay.day),
      ),
      bestStreakInPeriod: bestInPeriod,
      longestOverallStreak: habit.longestStreak(),
    );
  }
}
