import '../utils/date_utils.dart';
import 'breakfast_habit.dart';
import 'daily_breakfast_record.dart';
import 'journal_entry.dart';

class ActivityHistoryItem {
  const ActivityHistoryItem({
    required this.dateKey,
    required this.date,
    required this.status,
    this.completedAt,
    this.journalEntries = const [],
  });

  final String dateKey;
  final DateTime date;
  final BreakfastDayStatus status;
  final DateTime? completedAt;
  final List<JournalEntry> journalEntries;

  static List<ActivityHistoryItem> buildFromStorage({
    required Iterable<DailyBreakfastRecord> records,
    required Iterable<JournalEntry> journalEntries,
    required DateTime today,
  }) {
    final habit = BreakfastHabit.fromRecords(records);
    final entriesByDate = <String, List<JournalEntry>>{};
    for (final entry in journalEntries) {
      entriesByDate.putIfAbsent(entry.dateKey, () => []).add(entry);
    }
    for (final list in entriesByDate.values) {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final allDateKeys = <String>{
      for (final record in records) record.dateKey,
      ...entriesByDate.keys,
    }.toList()..sort((a, b) => b.compareTo(a));

    return [
      for (final key in allDateKeys)
        () {
          final parsed = dateOnly(DateTime.parse(key));
          return ActivityHistoryItem(
            dateKey: key,
            date: parsed,
            status: habit.statusOn(parsed, today),
            completedAt: habit.completedAtOn(parsed),
            journalEntries: List.unmodifiable(entriesByDate[key] ?? const []),
          );
        }(),
    ];
  }
}
