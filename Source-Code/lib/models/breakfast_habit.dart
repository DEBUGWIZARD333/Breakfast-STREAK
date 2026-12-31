import '../utils/date_utils.dart';
import 'daily_breakfast_record.dart';

enum BreakfastDayStatus { completed, missed, pending }

class BreakfastHabit {
  BreakfastHabit(
    Iterable<String> completedDates, {
    Map<String, DateTime> completedAtByDate = const {},
  }) : completedDates = Set.unmodifiable(completedDates),
       completedAtByDate = Map.unmodifiable(completedAtByDate);

  factory BreakfastHabit.fromRecords(Iterable<DailyBreakfastRecord> records) {
    final latestByDate = <String, DailyBreakfastRecord>{};
    for (final record in records) {
      final existing = latestByDate[record.dateKey];
      if (existing == null || !record.updatedAt.isBefore(existing.updatedAt)) {
        latestByDate[record.dateKey] = record;
      }
    }

    final completedDates = <String>{};
    final completedAtByDate = <String, DateTime>{};
    for (final entry in latestByDate.entries) {
      if (entry.value.completed) {
        completedDates.add(entry.key);
        completedAtByDate[entry.key] = entry.value.updatedAt;
      }
    }

    return BreakfastHabit(completedDates, completedAtByDate: completedAtByDate);
  }

  final Set<String> completedDates;
  final Map<String, DateTime> completedAtByDate;

  int get totalCompletedDays => completedDates.length;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  DateTime? completedAtOn(DateTime date) => completedAtByDate[dateKey(date)];

  BreakfastDayStatus statusOn(DateTime date, DateTime today) {
    if (isCompletedOn(date)) {
      return BreakfastDayStatus.completed;
    }
    if (_calendarDate(date).isBefore(_calendarDate(today))) {
      return BreakfastDayStatus.missed;
    }
    return BreakfastDayStatus.pending;
  }

  BreakfastHabit toggle(DateTime date) {
    final updatedDates = Set<String>.of(completedDates);
    final key = dateKey(date);
    if (!updatedDates.add(key)) {
      updatedDates.remove(key);
    }
    return BreakfastHabit(updatedDates);
  }

  int currentStreak(DateTime today) {
    var cursor = _calendarDate(today);
    if (!completedDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (completedDates.contains(dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestStreak() {
    if (completedDates.isEmpty) return 0;

    final sortedDates = _sortedCalendarDates();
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
    final currentDay = _calendarDate(today);
    final weekStart = currentDay.subtract(
      Duration(days: currentDay.weekday - DateTime.monday),
    );
    var count = 0;
    for (var i = 0; i < 7; i++) {
      final key = dateKey(weekStart.add(Duration(days: i)));
      if (completedDates.contains(key)) {
        count++;
      }
    }
    return count;
  }

  int completionPercentage(DateTime today) {
    if (completedDates.isEmpty) return 0;

    final currentDay = _calendarDate(today);
    final sortedDates = _sortedCalendarDates();
    final firstDay = sortedDates.first;
    final totalDays = currentDay.difference(firstDay).inDays + 1;
    if (totalDays <= 0) return 100;

    final completedInWindow = sortedDates
        .where((date) => !date.isAfter(currentDay))
        .length;
    return ((completedInWindow / totalDays) * 100).round().clamp(0, 100);
  }

  List<DateTime> _sortedCalendarDates() {
    final dates = completedDates.map(_parseCalendarDate).toList()..sort();
    return dates;
  }

  static DateTime _calendarDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  static DateTime _parseCalendarDate(String key) {
    final parsed = DateTime.parse(key);
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }
}
