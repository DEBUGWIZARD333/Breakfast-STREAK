import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/user_preferences.dart';
import '../navigation/app_route_names.dart';
import '../repositories/notification_history_repository.dart';
import '../repositories/preferences_repository.dart';
import '../services/reminder_notification_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_text_field.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    this.notificationHistoryRepository,
  });

  final PreferencesRepository repository;
  final NotificationHistoryRepository? notificationHistoryRepository;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<UserPreferences> _preferences;

  static const _shortDayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _preferences = widget.repository.load();
  }

  Future<void> _savePreferences(UserPreferences updated) async {
    try {
      await widget.repository.save(updated);
      await ReminderNotificationService.instance.syncWithPreferences(
        updated,
        history: widget.notificationHistoryRepository,
      );
      if (!mounted) return;
      setState(() {
        _preferences = Future.value(updated);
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

  Future<void> _editDisplayName(UserPreferences preferences) async {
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
    await _savePreferences(updated);
  }

  Future<void> _pickReminderTime(UserPreferences preferences) async {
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
    );
  }

  Future<void> _toggleReminderDay(
    UserPreferences preferences,
    int weekday,
  ) async {
    final updatedDays = List<int>.of(preferences.reminderDays);
    if (updatedDays.contains(weekday)) {
      updatedDays.remove(weekday);
    } else {
      updatedDays.add(weekday);
    }
    updatedDays.sort();
    await _savePreferences(preferences.copyWith(reminderDays: updatedDays));
  }

  String _formatReminderDays(List<int> days) {
    if (days.isEmpty) return 'No days selected';
    if (days.length == 7) return 'Every day';
    return days.map((d) => _dayNames[d - 1]).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<UserPreferences>(
      future: _preferences,
      builder: (context, snapshot) {
        final children = <Widget>[];
        if (snapshot.hasError) {
          children.add(Text('Could not load your settings: ${snapshot.error}'));
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          final preferences = snapshot.data!;
          final reminderTime = TimeOfDay(
            hour: preferences.reminderHour,
            minute: preferences.reminderMinute,
          );
          final formattedTime = MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(reminderTime);
          final displayName = preferences.displayName;

          children.addAll([
            AppCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.large),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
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
                  onTap: () => _editDisplayName(preferences),
                ),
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
                          _toggleReminder(preferences, enabled),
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
                      onTap: () => _pickReminderTime(preferences),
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
                                  onSelected: (_) =>
                                      _toggleReminderDay(preferences, day),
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
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ]);
        }

        return AppPage(
          title: 'Settings',
          subtitle: 'Your habit tracker, just the way you like it.',
          children: [
            ...children,
            const SizedBox(height: AppSpacing.lg),
            const AppCard(
              child: Text(
                'Your breakfast check-ins, journal entries, preferences, and '
                'achievements are stored locally. No account or internet '
                'connection is required.',
              ),
            ),
          ],
        );
      },
    );
  }
}
