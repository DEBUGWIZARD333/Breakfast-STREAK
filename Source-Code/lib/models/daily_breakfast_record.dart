class DailyBreakfastRecord {
  const DailyBreakfastRecord({
    required this.dateKey,
    required this.completed,
    required this.updatedAt,
  });

  final String dateKey;
  final bool completed;
  final DateTime updatedAt;
}
