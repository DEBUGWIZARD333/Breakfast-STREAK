import '../utils/date_utils.dart';

class BreakfastHabit {
  BreakfastHabit(
    Iterable<String> completedDates, {
    Map<String, DateTime> completedAtByDate = const {},
  }) : completedDates = Set.unmodifiable(completedDates),
       completedAtByDate = Map.unmodifiable(completedAtByDate);

  final Set<String> completedDates;
  final Map<String, DateTime> completedAtByDate;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  DateTime? completedAtOn(DateTime date) => completedAtByDate[dateKey(date)];

  BreakfastHabit toggle(DateTime date) {
    final updatedDates = Set<String>.of(completedDates);
    final key = dateKey(date);
    if (!updatedDates.add(key)) {
      updatedDates.remove(key);
    }
    return BreakfastHabit(updatedDates);
  }

  int currentStreak(DateTime today) {
    var date = dateOnly(today);
    if (!isCompletedOn(date)) {
      date = date.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (isCompletedOn(date)) {
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestStreak() {
    if (completedDates.isEmpty) return 0;

    final sortedDates =
        completedDates.map((key) => dateOnly(DateTime.parse(key))).toList()
          ..sort();

    var best = 1;
    var current = 1;
    for (var i = 1; i < sortedDates.length; i++) {
      final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }

  int weeklyCompletedCount(DateTime today) {
    final currentDay = dateOnly(today);
    final weekStart = currentDay.subtract(
      Duration(days: currentDay.weekday - 1),
    );
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isCompletedOn(weekStart.add(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  int completionPercentage(DateTime today) {
    if (completedDates.isEmpty) return 0;

    final currentDay = dateOnly(today);
    final sortedDates =
        completedDates.map((key) => dateOnly(DateTime.parse(key))).toList()
          ..sort();
    final firstDay = sortedDates.first;
    final totalDays = currentDay.difference(firstDay).inDays + 1;
    if (totalDays <= 0) return 100;

    final completedInWindow = sortedDates
        .where((date) => !date.isAfter(currentDay))
        .length;
    return ((completedInWindow / totalDays) * 100).round().clamp(0, 100);
  }
}
