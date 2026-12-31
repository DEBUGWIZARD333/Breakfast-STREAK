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
import '../widgets/app_card.dart';
import '../widgets/breakfast_check_in_button.dart';
import '../widgets/breakfast_status_badge.dart';
import '../widgets/metric_stat_card.dart';
import '../widgets/streak_summary_card.dart';
import '../widgets/week_progress_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.service,
    this.preferencesRepository,
    this.notificationHistoryRepository,
  });

  final BreakfastHabitService service;
  final PreferencesRepository? preferencesRepository;
  final NotificationHistoryRepository? notificationHistoryRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<({BreakfastHabit habit, UserPreferences preferences})> _dashboard;
  bool _isSaving = false;
  bool _showSuccessFeedback = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _dashboard = _loadDashboard();
  }

  Future<({BreakfastHabit habit, UserPreferences preferences})>
  _loadDashboard() async {
    final habit = await widget.service.load();
    final preferences =
        await widget.preferencesRepository?.load() ?? const UserPreferences();
    return (habit: habit, preferences: preferences);
  }

  void _reload() {
    setState(() {
      _dashboard = _loadDashboard();
    });
  }

  Future<void> _toggleToday(UserPreferences preferences) async {
    setState(() {
      _isSaving = true;
      _saveError = null;
      _showSuccessFeedback = false;
    });
    try {
      final updatedHabit = await widget.service.toggleToday();
      if (!mounted) return;
      final now = DateTime.now();
      final isNowCompleted = updatedHabit.isCompletedOn(now);
      final completedAt = updatedHabit.completedAtOn(now);
      setState(() {
        _dashboard = Future.value((
          habit: updatedHabit,
          preferences: preferences,
        ));
        _isSaving = false;
        _showSuccessFeedback = isNowCompleted;
      });
      if (isNowCompleted) {
        if (widget.notificationHistoryRepository != null) {
          await ReminderNotificationService.instance
              .notifyMilestoneIfEligible(
                streak: updatedHabit.currentStreak(now),
                preferences: preferences,
                history: widget.notificationHistoryRepository!,
              );
        }
        if (!mounted) return;
        final timeLabel = completedAt == null
            ? null
            : MaterialLocalizations.of(
                context,
              ).formatTimeOfDay(TimeOfDay.fromDateTime(completedAt));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                timeLabel == null
                    ? 'Breakfast marked as completed!'
                    : 'Breakfast marked as completed at $timeLabel.',
              ),
            ),
          );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _showSuccessFeedback = false;
        _saveError = 'Could not save your check-in: $error';
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not save your check-in: $error'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _toggleToday(preferences),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<({BreakfastHabit habit, UserPreferences preferences})>(
          future: _dashboard,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _LoadError(
                message: snapshot.error.toString(),
                onRetry: _reload,
              );
            }
            if (!snapshot.hasData) {
              return const _LoadingState();
            }

            final habit = snapshot.data!.habit;
            final preferences = snapshot.data!.preferences;
            final completedToday = habit.isCompletedOn(now);
            final completedAtToday = habit.completedAtOn(now);
            final completedTimeLabel = completedAtToday == null
                ? null
                : MaterialLocalizations.of(
                    context,
                  ).formatTimeOfDay(TimeOfDay.fromDateTime(completedAtToday));
            final currentStreak = habit.currentStreak(now);
            final longestStreak = habit.longestStreak();
            final completionPct = habit.completionPercentage(now);
            final weeklyCount = habit.weeklyCompletedCount(now);
            final weeklyTarget = preferences.weeklyBreakfastGoal ?? 7;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    AppSpacing.pageTop,
                    AppSpacing.pageHorizontal,
                    AppSpacing.pageBottom,
                  ),
                  children: [
                    Text(
                      _greeting(now, preferences.displayName),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Breakfast\nHabit Streak',
                      style: textTheme.headlineMedium?.copyWith(
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _dateLabel(now),
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    StreakSummaryCard(streak: currentStreak),
                    const SizedBox(height: AppSpacing.lg),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final longestCard = MetricStatCard(
                          label: 'Longest streak',
                          value:
                              '$longestStreak ${longestStreak == 1 ? 'day' : 'days'}',
                          icon: Icons.emoji_events_outlined,
                          caption: 'Personal best',
                        );
                        final completionCard = MetricStatCard(
                          label: 'Completion',
                          value: '$completionPct%',
                          icon: Icons.pie_chart_outline_rounded,
                          caption: '${habit.completedDates.length} logged',
                        );

                        if (constraints.maxWidth < 300) {
                          return Column(
                            children: [
                              longestCard,
                              const SizedBox(height: AppSpacing.md),
                              completionCard,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: longestCard),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: completionCard),
                          ],
                        );
                      },
                    ),
                    if (habit.completedDates.isEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        color: AppColors.paleGreen,
                        showShadow: false,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.wb_twilight_rounded,
                              color: AppColors.green,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                'No breakfasts logged yet. Check in below to '
                                'begin your first streak.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'This week',
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.deepGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '$weeklyCount of $weeklyTarget days',
                          style: textTheme.labelLarge?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    WeekProgressRow(habit: habit, today: now),
                    const SizedBox(height: AppSpacing.xxl),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  completedToday
                                      ? 'Breakfast checked off!'
                                      : 'Make a little time for you',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.deepGreen,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              BreakfastStatusBadge(
                                status: habit.statusOn(now, now),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            completedToday
                                ? (completedTimeLabel == null
                                      ? 'You showed up for yourself this morning.'
                                      : 'Checked off at $completedTimeLabel.')
                                : 'A nourishing breakfast is a lovely way to begin.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.92,
                                      end: 1.0,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: _showSuccessFeedback && completedToday
                                ? Padding(
                                    key: const ValueKey('success-banner'),
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.softGreen,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.small,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.green,
                                            size: AppIconSizes.medium,
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Text(
                                              completedTimeLabel == null
                                                  ? 'Saved! Great start to your morning.'
                                                  : 'Saved at $completedTimeLabel! Great start.',
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                    color: AppColors.deepGreen,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          if (_saveError != null) ...[
                            Container(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.small,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.error,
                                    size: AppIconSizes.medium,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      _saveError!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isSaving
                                        ? null
                                        : () => _toggleToday(preferences),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          BreakfastCheckInButton(
                            isCompleted: completedToday,
                            isSaving: _isSaving,
                            onPressed: () => _toggleToday(preferences),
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
                              onTap: () =>
                                  context.pushNamed(AppRouteNames.journal),
                            ),
                            const Divider(height: 1, indent: 56),
                            ListTile(
                              leading: const Icon(Icons.history_rounded),
                              title: const Text('Activity history'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () =>
                                  context.pushNamed(AppRouteNames.history),
                            ),
                            const Divider(height: 1, indent: 56),
                            ListTile(
                              leading: const Icon(
                                Icons.lightbulb_outline_rounded,
                              ),
                              title: const Text('Breakfast tips'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () =>
                                  context.pushNamed(AppRouteNames.tips),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: Text(
                        'Your streak stays on this device.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _greeting(DateTime now, String? displayName) {
    final prefix = switch (now.hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };
    final trimmed = displayName?.trim() ?? '';
    return trimmed.isEmpty ? '$prefix!' : '$prefix, $trimmed!';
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

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Loading your morning habits...',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: AppIconSizes.extraLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Could not load your breakfast streak',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppColors.deepGreen),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}
