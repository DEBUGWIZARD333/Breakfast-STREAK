import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/achievement.dart';
import '../models/breakfast_habit.dart';
import '../repositories/achievement_repository.dart';
import '../services/breakfast_habit_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/streak_summary_card.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({
    super.key,
    required this.service,
    required this.achievements,
  });

  final BreakfastHabitService service;
  final AchievementRepository achievements;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late final Future<({BreakfastHabit habit, List<Achievement> achievements})>
  _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<({BreakfastHabit habit, List<Achievement> achievements})>
  _loadData() async {
    final habit = await widget.service.load();
    final achievements = await widget.achievements.getAll();
    return (habit: habit, achievements: achievements);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return FutureBuilder<
      ({BreakfastHabit habit, List<Achievement> achievements})
    >(
      future: _data,
      builder: (context, snapshot) {
        final children = <Widget>[];
        if (snapshot.hasError) {
          children.add(Text('Could not load your insights: ${snapshot.error}'));
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          final data = snapshot.data!;
          children
            ..add(StreakSummaryCard(streak: data.habit.currentStreak(today)))
            ..add(const SizedBox(height: AppSpacing.xl))
            ..add(
              AppCard(
                child: Text(
                  '${data.habit.completedDates.length} breakfast check-ins '
                  'saved on this device.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
            ..add(const SizedBox(height: AppSpacing.xl))
            ..add(
              Text(
                'Achievements',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.deepGreen),
              ),
            )
            ..add(const SizedBox(height: AppSpacing.md));

          if (data.achievements.isEmpty) {
            children.add(
              const AppCard(
                child: Text(
                  'Your first achievement will appear after a breakfast check-in.',
                ),
              ),
            );
          } else {
            for (final achievement in data.achievements) {
              children
                ..add(
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          color: AppColors.green,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                achievement.title,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(color: AppColors.deepGreen),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                achievement.description,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                ..add(const SizedBox(height: AppSpacing.md));
            }
          }
        }

        return AppPage(
          title: 'Insights',
          subtitle:
              'Notice the progress you are building, one breakfast at a time.',
          children: children,
        );
      },
    );
  }
}
