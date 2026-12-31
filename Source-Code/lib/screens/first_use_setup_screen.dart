import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/user_preferences.dart';
import '../navigation/app_route_names.dart';
import '../repositories/preferences_repository.dart';
import '../services/reminder_notification_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class FirstUseSetupScreen extends StatefulWidget {
  const FirstUseSetupScreen({super.key, required this.repository});

  final PreferencesRepository repository;

  @override
  State<FirstUseSetupScreen> createState() => _FirstUseSetupScreenState();
}

class _FirstUseSetupScreenState extends State<FirstUseSetupScreen> {
  final _nameController = TextEditingController();
  TimeOfDay? _reminderTime;
  int? _weeklyGoal;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderTime = picked);
  }

  Future<void> _saveAndContinue({required bool skipped}) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final existing = await widget.repository.load();
      final trimmedName = _nameController.text.trim();
      final joinedAt = existing.joinedAt ?? DateTime.now();
      final updated = skipped
          ? existing.copyWith(hasCompletedSetup: true, joinedAt: joinedAt)
          : UserPreferences(
              displayName: trimmedName.isEmpty ? null : trimmedName,
              breakfastReminderEnabled: _reminderTime != null,
              reminderHour: _reminderTime?.hour ?? existing.reminderHour,
              reminderMinute: _reminderTime?.minute ?? existing.reminderMinute,
              weeklyBreakfastGoal: _weeklyGoal,
              hasCompletedSetup: true,
              joinedAt: joinedAt,
              themeMode: existing.themeMode,
            );
      await widget.repository.save(updated);
      if (updated.breakfastReminderEnabled) {
        await ReminderNotificationService.instance.requestPermissions();
      }
      await ReminderNotificationService.instance.syncWithPreferences(updated);
      if (!mounted) return;
      context.goNamed(AppRouteNames.home);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save preferences: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reminderLabel = _reminderTime == null
        ? 'Not set'
        : MaterialLocalizations.of(context).formatTimeOfDay(_reminderTime!);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.pageTop,
            AppSpacing.pageHorizontal,
            AppSpacing.pageBottom,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Quick setup',
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => _saveAndContinue(skipped: true),
                  child: const Text('Skip'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Optionally personalize your routine. Everything stays on this '
              'device and can be edited later in Settings.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Display name (optional)',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _nameController,
                    hint: 'e.g. Alex',
                    textInputAction: TextInputAction.done,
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
                child: ListTile(
                  leading: const Icon(
                    Icons.access_time_rounded,
                    color: AppColors.green,
                  ),
                  title: const Text('Preferred breakfast reminder time'),
                  subtitle: Text('Optional • $reminderLabel'),
                  trailing: _reminderTime == null
                      ? const Icon(Icons.chevron_right_rounded)
                      : IconButton(
                          tooltip: 'Clear reminder time',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _reminderTime = null),
                        ),
                  onTap: _pickReminderTime,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly breakfast goal (optional)',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _weeklyGoal == null
                        ? 'Choose how many days per week you aim for.'
                        : '$_weeklyGoal ${_weeklyGoal == 1 ? 'day' : 'days'} per week',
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
                          selected: _weeklyGoal == days,
                          onSelected: (selected) {
                            setState(() {
                              _weeklyGoal = selected ? days : null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              isLoading: _isSaving,
              label: 'Save & continue',
              onPressed: () => _saveAndContinue(skipped: false),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: _isSaving
                  ? null
                  : () => _saveAndContinue(skipped: true),
              child: const Text('Skip all for now'),
            ),
          ],
        ),
      ),
    );
  }
}
