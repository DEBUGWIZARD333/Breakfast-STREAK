class UserPreferences {
  const UserPreferences({
    this.breakfastReminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
    this.displayName,
    this.weeklyBreakfastGoal,
    this.hasCompletedSetup = false,
  });

  final bool breakfastReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String? displayName;
  final int? weeklyBreakfastGoal;
  final bool hasCompletedSetup;

  UserPreferences copyWith({
    bool? breakfastReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? displayName,
    bool clearDisplayName = false,
    int? weeklyBreakfastGoal,
    bool clearWeeklyBreakfastGoal = false,
    bool? hasCompletedSetup,
  }) {
    return UserPreferences(
      breakfastReminderEnabled:
          breakfastReminderEnabled ?? this.breakfastReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      weeklyBreakfastGoal: clearWeeklyBreakfastGoal
          ? null
          : (weeklyBreakfastGoal ?? this.weeklyBreakfastGoal),
      hasCompletedSetup: hasCompletedSetup ?? this.hasCompletedSetup,
    );
  }
}
