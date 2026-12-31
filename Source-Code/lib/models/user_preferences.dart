class UserPreferences {
  const UserPreferences({
    this.breakfastReminderEnabled = false,
    this.motivationalRemindersEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
    this.reminderDays = allWeekdays,
    this.displayName,
    this.weeklyBreakfastGoal,
    this.hasCompletedSetup = false,
    this.joinedAt,
    this.themeMode = 'light',
  });

  static const List<int> allWeekdays = [1, 2, 3, 4, 5, 6, 7];

  final bool breakfastReminderEnabled;
  final bool motivationalRemindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final List<int> reminderDays;
  final String? displayName;
  final int? weeklyBreakfastGoal;
  final bool hasCompletedSetup;
  final DateTime? joinedAt;
  final String themeMode;

  UserPreferences copyWith({
    bool? breakfastReminderEnabled,
    bool? motivationalRemindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    List<int>? reminderDays,
    String? displayName,
    bool clearDisplayName = false,
    int? weeklyBreakfastGoal,
    bool clearWeeklyBreakfastGoal = false,
    bool? hasCompletedSetup,
    DateTime? joinedAt,
    String? themeMode,
  }) {
    return UserPreferences(
      breakfastReminderEnabled:
          breakfastReminderEnabled ?? this.breakfastReminderEnabled,
      motivationalRemindersEnabled:
          motivationalRemindersEnabled ?? this.motivationalRemindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderDays: reminderDays ?? this.reminderDays,
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      weeklyBreakfastGoal: clearWeeklyBreakfastGoal
          ? null
          : (weeklyBreakfastGoal ?? this.weeklyBreakfastGoal),
      hasCompletedSetup: hasCompletedSetup ?? this.hasCompletedSetup,
      joinedAt: joinedAt ?? this.joinedAt,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
