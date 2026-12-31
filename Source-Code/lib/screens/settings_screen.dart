import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../models/user_preferences.dart';
import '../navigation/app_route_names.dart';
import '../repositories/notification_history_repository.dart';
import '../repositories/preferences_repository.dart';
import '../services/breakfast_habit_service.dart';
import '../services/reminder_notification_service.dart';
import '../utils/date_utils.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_text_field.dart';
import '../widgets/metric_stat_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    this.habitService,
    this.notificationHistoryRepository,
    this.onThemeModeChanged,
  });

  final PreferencesRepository repository;
  final BreakfastHabitService? habitService;
  final NotificationHistoryRepository? notificationHistoryRepository;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<({UserPreferences preferences, BreakfastHabit habit})> _data;

  static const _shortDayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<({UserPreferences preferences, BreakfastHabit habit})>
  _loadData() async {
    var preferences = await widget.repository.load();
    if (preferences.joinedAt == null) {
      preferences = preferences.copyWith(joinedAt: DateTime.now());
      await widget.repository.save(preferences);
    }
    final habit = await widget.habitService?.load() ?? BreakfastHabit(const []);
    return (preferences: preferences, habit: habit);
  }

  Future<void> _savePreferences(
    UserPreferences updated,
    BreakfastHabit habit,
  ) async {
    try {
      await widget.repository.save(updated);
      await ReminderNotificationService.instance.syncWithPreferences(
        updated,
        history: widget.notificationHistoryRepository,
      );
      if (!mounted) return;
      setState(() {
        _data = Future.value((preferences: updated, habit: habit));
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save this preference: $error')),
      );
    }
  }

  Future<void> _toggleReminder(
    UserPreferences preferences,
    BreakfastHabit habit,
    bool enabled,
  ) async {
    if (enabled) {
      final proceed = await _explainNotificationPermission();
      if (!proceed || !mounted) return;
      final granted = await ReminderNotificationService.instance
          .requestPermissions();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notification permission was not granted. Enable it in device '
              'settings to receive morning reminders.',
            ),
          ),
        );
        return;
      }
    }
    await _savePreferences(
      preferences.copyWith(breakfastReminderEnabled: enabled),
      habit,
    );
  }

  Future<bool> _explainNotificationPermission() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Morning reminder notifications'),
        content: const Text(
          'To deliver breakfast reminders at your chosen time and days, '
          'your device requires notification permission. Your reminder '
          'schedule is stored locally and can be changed or turned off anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Enable reminder'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _editDisplayName(
    UserPreferences preferences,
    BreakfastHabit habit,
  ) async {
    final controller = TextEditingController(
      text: preferences.displayName ?? '',
    );
    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Display name'),
        content: AppTextField(
          controller: controller,
          hint: 'e.g. Alex',
          textInputAction: TextInputAction.done,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(''),
            child: const Text('Clear'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;

    final updated = result.isEmpty
        ? preferences.copyWith(clearDisplayName: true)
        : preferences.copyWith(displayName: result);
    await _savePreferences(updated, habit);
  }

  Future<void> _pickReminderTime(
    UserPreferences preferences,
    BreakfastHabit habit,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: preferences.reminderHour,
        minute: preferences.reminderMinute,
      ),
    );
    if (picked == null || !mounted) return;
    await _savePreferences(
      preferences.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
      habit,
    );
  }

  Future<void> _toggleReminderDay(
    UserPreferences preferences,
    BreakfastHabit habit,
    int weekday,
  ) async {
    final updatedDays = List<int>.of(preferences.reminderDays);
    if (updatedDays.contains(weekday)) {
      updatedDays.remove(weekday);
    } else {
      updatedDays.add(weekday);
    }
    updatedDays.sort();
    await _savePreferences(
      preferences.copyWith(reminderDays: updatedDays),
      habit,
    );
  }

  Future<void> _setThemeMode(
    UserPreferences preferences,
    BreakfastHabit habit,
    String mode,
  ) async {
    widget.onThemeModeChanged?.call(switch (mode) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    });
    await _savePreferences(preferences.copyWith(themeMode: mode), habit);
  }

  String _formatReminderDays(List<int> days) {
    if (days.isEmpty) return 'No days selected';
    if (days.length == 7) return 'Every day';
    return days.map((d) => _dayNames[d - 1]).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.now();

    return FutureBuilder<({UserPreferences preferences, BreakfastHabit habit})>(
      future: _data,
      builder: (context, snapshot) {
        final children = <Widget>[];
        if (snapshot.hasError) {
          children.add(Text('Could not load your settings: ${snapshot.error}'));
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          final preferences = snapshot.data!.preferences;
          final habit = snapshot.data!.habit;
          final reminderTime = TimeOfDay(
            hour: preferences.reminderHour,
            minute: preferences.reminderMinute,
          );
          final formattedTime = MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(reminderTime);
          final displayName = preferences.displayName;
          final joinedLabel = preferences.joinedAt == null
              ? dateKey(today)
              : dateKey(preferences.joinedAt!);
          final currentStreak = habit.currentStreak(today);
          final longestStreak = habit.longestStreak();
          final totalCompleted = habit.totalCompletedDays;

          children.addAll([
            AppCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.large),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.green,
                      ),
                      title: const Text('Display name'),
                      subtitle: Text(
                        displayName == null || displayName.isEmpty
                            ? 'Not set'
                            : displayName,
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editDisplayName(preferences, habit),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.event_available_rounded,
                        color: AppColors.green,
                      ),
                      title: const Text('Joined on'),
                      subtitle: Text(joinedLabel),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: MetricStatCard(
                    label: 'Current streak',
                    value: '$currentStreak',
                    icon: Icons.wb_sunny_outlined,
                    caption: currentStreak == 1 ? 'day' : 'days',
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: MetricStatCard(
                    label: 'Longest streak',
                    value: '$longestStreak',
                    icon: Icons.emoji_events_outlined,
                    caption: longestStreak == 1 ? 'day' : 'days',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            MetricStatCard(
              label: 'Total completed breakfasts',
              value: '$totalCompleted',
              icon: Icons.check_circle_outline_rounded,
              caption: 'Saved locally on this device',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Choose your preferred theme.',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'light', label: Text('Light')),
                      ButtonSegment(value: 'dark', label: Text('Dark')),
                      ButtonSegment(value: 'system', label: Text('System')),
                    ],
                    selected: {preferences.themeMode},
                    onSelectionChanged: (selection) =>
                        _setThemeMode(preferences, habit, selection.first),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.large),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      value: preferences.breakfastReminderEnabled,
                      onChanged: (enabled) =>
                          _toggleReminder(preferences, habit, enabled),
                      title: const Text('Breakfast reminder'),
                      subtitle: Text(
                        preferences.breakfastReminderEnabled
                            ? '$formattedTime • ${_formatReminderDays(preferences.reminderDays)}'
                            : 'Off • Tap to enable morning reminders',
                      ),
                      secondary: const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.green,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.access_time_rounded,
                        color: AppColors.green,
                      ),
                      title: const Text('Preferred reminder time'),
                      subtitle: Text(formattedTime),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickReminderTime(preferences, habit),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preferred days',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.deepGreen,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _formatReminderDays(preferences.reminderDays),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (var day = 1; day <= 7; day++)
                                FilterChip(
                                  label: Text(_shortDayLabels[day - 1]),
                                  selected: preferences.reminderDays.contains(
                                    day,
                                  ),
                                  onSelected: (_) => _toggleReminderDay(
                                    preferences,
                                    habit,
                                    day,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: preferences.motivationalRemindersEnabled,
                      onChanged: (enabled) => _savePreferences(
                        preferences.copyWith(
                          motivationalRemindersEnabled: enabled,
                        ),
                        habit,
                      ),
                      title: const Text('Motivational milestone reminders'),
                      subtitle: const Text(
                        'Celebrate streak milestones without duplicate alerts.',
                      ),
                      secondary: const Icon(
                        Icons.auto_awesome_outlined,
                        color: AppColors.green,
                      ),
                    ),
                    if (widget.notificationHistoryRepository != null) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.history_rounded,
                          color: AppColors.green,
                        ),
                        title: const Text('Notification history'),
                        subtitle: const Text('View or clear logged reminders'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.pushNamed(
                          AppRouteNames.notificationHistory,
                        ),
                      ),
                    ],
                    if (preferences.breakfastReminderEnabled) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: AppIconSizes.medium,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Notification permission may be requested by '
                                'your device OS to show reminders at your '
                                'saved time.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly breakfast goal',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    preferences.weeklyBreakfastGoal == null
                        ? 'Not set — tap a number to set a weekly target.'
                        : '${preferences.weeklyBreakfastGoal} '
                              '${preferences.weeklyBreakfastGoal == 1 ? 'day' : 'days'} per week',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var days = 1; days <= 7; days++)
                        ChoiceChip(
                          label: Text('$days'),
                          selected: preferences.weeklyBreakfastGoal == days,
                          onSelected: (selected) {
                            _savePreferences(
                              selected
                                  ? preferences.copyWith(
                                      weeklyBreakfastGoal: days,
                                    )
                                  : preferences.copyWith(
                                      clearWeeklyBreakfastGoal: true,
                                    ),
                              habit,
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Help & app info',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '• Streaks count consecutive local calendar days with a '
                    'completed breakfast. Today stays pending until the day ends.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '• All check-ins, journal notes, photos, and preferences '
                    'stay on this device with no account or sign-in required.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Breakfast Habit Streak • Version 1.0.0',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ]);
        }

        return AppPage(
          title: 'Profile & Settings',
          subtitle: 'Your local profile, preferences, and habit stats.',
          children: children,
        );
      },
    );
  }
}
