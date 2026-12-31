import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../navigation/app_route_names.dart';
import '../services/breakfast_habit_service.dart';
import '../widgets/app_card.dart';
import '../widgets/breakfast_check_in_button.dart';
import '../widgets/streak_summary_card.dart';
import '../widgets/week_progress_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.service});

  final BreakfastHabitService service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<BreakfastHabit> _habit;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _habit = widget.service.load();
  }

  Future<void> _toggleToday() async {
    setState(() => _isSaving = true);
    try {
      final updatedHabit = await widget.service.toggleToday();
      if (!mounted) return;
      setState(() {
        _habit = Future.value(updatedHabit);
        _isSaving = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your check-in: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<BreakfastHabit>(
          future: _habit,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _LoadError(message: snapshot.error.toString());
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final habit = snapshot.data!;
            final completedToday = habit.isCompletedOn(now);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.pageTop,
                AppSpacing.pageHorizontal,
                AppSpacing.pageBottom,
              ),
              children: [
                Text(
                  'Breakfast\nHabit Streak',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: AppColors.deepGreen),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _dateLabel(now),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),
                StreakSummaryCard(streak: habit.currentStreak(now)),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'This week',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: AppColors.deepGreen),
                ),
                const SizedBox(height: AppSpacing.lg),
                WeekProgressRow(habit: habit, today: now),
                const SizedBox(height: AppSpacing.xxl),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        completedToday
                            ? 'Breakfast checked off!'
                            : 'Make a little time for you',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: AppColors.deepGreen),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        completedToday
                            ? 'You showed up for yourself this morning.'
                            : 'A nourishing breakfast is a lovely way to begin.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      BreakfastCheckInButton(
                        isCompleted: completedToday,
                        isSaving: _isSaving,
                        onPressed: _toggleToday,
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
                      children: [
                        ListTile(
                          leading: const Icon(Icons.edit_note_rounded),
                          title: const Text('Breakfast journal'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.pushNamed(AppRouteNames.journal),
                        ),
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: const Icon(Icons.lightbulb_outline_rounded),
                          title: const Text('Breakfast tips'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.pushNamed(AppRouteNames.tips),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: Text(
                    'Your streak stays on this device.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Could not load your breakfast streak: $message'),
      ),
    );
  }
}
