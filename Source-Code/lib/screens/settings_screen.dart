import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/user_preferences.dart';
import '../repositories/preferences_repository.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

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

  Future<void> _setBreakfastReminder(
    UserPreferences preferences,
    bool enabled,
  ) async {
    final updated = preferences.copyWith(breakfastReminderEnabled: enabled);
    try {
      await widget.repository.save(updated);
      if (!mounted) return;
      setState(() => _preferences = Future.value(updated));
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save this preference: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          children.add(
            AppCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.large),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  value: preferences.breakfastReminderEnabled,
                  onChanged: (enabled) =>
                      _setBreakfastReminder(preferences, enabled),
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
              ),
            ),
          );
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
