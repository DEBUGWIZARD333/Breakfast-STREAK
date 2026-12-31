import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/user_preferences.dart';
import '../repositories/preferences_repository.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_text_field.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.repository});

  final PreferencesRepository repository;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<UserPreferences> _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = widget.repository.load();
  }

  Future<void> _savePreferences(UserPreferences updated) async {
    try {
      await widget.repository.save(updated);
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
                  children: [
                    SwitchListTile(
                      value: preferences.breakfastReminderEnabled,
                      onChanged: (enabled) => _savePreferences(
                        preferences.copyWith(breakfastReminderEnabled: enabled),
                      ),
                      title: const Text('Breakfast reminder'),
                      subtitle: const Text(
                        'Your preference is saved on this device. '
                        'Notifications are not scheduled yet.',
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
