class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.unlockedAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime unlockedAt;
}
