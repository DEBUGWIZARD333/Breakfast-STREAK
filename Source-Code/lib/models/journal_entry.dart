class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.dateKey,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.breakfastName = '',
    this.photoPath,
    this.dailyRecordDateKey,
  });

  final String id;
  final String dateKey;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String breakfastName;
  final String? photoPath;
  final String? dailyRecordDateKey;
}
