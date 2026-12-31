import '../utils/date_utils.dart';

class BreakfastHabit {
  BreakfastHabit(Iterable<String> completedDates)
    : completedDates = Set.unmodifiable(completedDates);

  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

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
}
