class UserPreferences {
  const UserPreferences({
    this.breakfastReminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
    this.reminderDays = allWeekdays,
    this.displayName,
    this.weeklyBreakfastGoal,
    this.hasCompletedSetup = false,
  });

  static const List<int> allWeekdays = [1, 2, 3, 4, 5, 6, 7];

  final bool breakfastReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final List<int> reminderDays;
  final String? displayName;
  final int? weeklyBreakfastGoal;
  final bool hasCompletedSetup;

  UserPreferences copyWith({
    bool? breakfastReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    List<int>? reminderDays,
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
      reminderDays: reminderDays ?? this.reminderDays,
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      weeklyBreakfastGoal: clearWeeklyBreakfastGoal
          ? null
          : (weeklyBreakfastGoal ?? this.weeklyBreakfastGoal),
      hasCompletedSetup: hasCompletedSetup ?? this.hasCompletedSetup,
    );
  }
}
