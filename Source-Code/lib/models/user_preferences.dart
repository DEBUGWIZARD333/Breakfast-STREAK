class UserPreferences {
  const UserPreferences({
    this.breakfastReminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
  });

  final bool breakfastReminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  UserPreferences copyWith({
    bool? breakfastReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return UserPreferences(
      breakfastReminderEnabled:
          breakfastReminderEnabled ?? this.breakfastReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}
