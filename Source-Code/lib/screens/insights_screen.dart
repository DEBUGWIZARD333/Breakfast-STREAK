import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/achievement.dart';
import '../models/breakfast_habit.dart';
import '../models/habit_summary.dart';
import '../models/insights_charts_data.dart';
import '../repositories/achievement_repository.dart';
import '../services/breakfast_habit_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/insights_charts.dart';
import '../widgets/metric_stat_card.dart';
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
  late Future<({BreakfastHabit habit, List<Achievement> achievements})>
  _data;
  SummaryPeriod _period = SummaryPeriod.weekly;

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
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<
      ({BreakfastHabit habit, List<Achievement> achievements})
    >(
      future: _data,
      builder: (context, snapshot) {
        final children = <Widget>[];
        if (snapshot.hasError) {
          children.add(
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Could not load your insights',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('${snapshot.error}', style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _data = _loadData();
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          final data = snapshot.data!;
          final summary = HabitSummary.calculate(
            habit: data.habit,
            period: _period,
            today: today,
          );
          final chartsData = InsightsChartsData.fromHabit(data.habit, today);

          children
            ..add(StreakSummaryCard(streak: summary.currentStreak))
            ..add(const SizedBox(height: AppSpacing.xl))
            ..add(
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Summary',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.deepGreen,
                          ),
                        ),
                        Text(
                          summary.periodLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SegmentedButton<SummaryPeriod>(
                    segments: const [
                      ButtonSegment(
                        value: SummaryPeriod.weekly,
                        label: Text('Weekly'),
                      ),
                      ButtonSegment(
                        value: SummaryPeriod.monthly,
                        label: Text('Monthly'),
                      ),
                    ],
                    selected: {_period},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _period = selection.first;
                      });
                    },
                  ),
                ],
              ),
            )
            ..add(const SizedBox(height: AppSpacing.md))
            ..add(_SummaryGrid(summary: summary))
            ..add(const SizedBox(height: AppSpacing.xl));

          if (!chartsData.hasAnyData) {
            children.add(
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No trend charts yet',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Log your first breakfast to see real completion trends, '
                      'weekly consistency, and monthly performance.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else {
            children
              ..add(
                CompletionTrendChartCard(data: chartsData.completionTrend),
              )
              ..add(const SizedBox(height: AppSpacing.lg))
              ..add(
                InsightsBarChartCard(
                  title: 'Weekly consistency',
                  subtitle: 'Completed breakfasts by day of week',
                  data: chartsData.weekdayConsistency,
                  minMaxY: 4,
                ),
              )
              ..add(const SizedBox(height: AppSpacing.lg))
              ..add(
                InsightsBarChartCard(
                  title: 'Monthly performance',
                  subtitle: 'Completed days over the last 4 months',
                  data: chartsData.monthlyPerformance,
                  minMaxY: 8,
                ),
              );
          }

          children
            ..add(const SizedBox(height: AppSpacing.xl))
            ..add(
              AppCard(
                child: Text(
                  '${data.habit.totalCompletedDays} breakfast check-ins '
                  'saved on this device.',
                  style: textTheme.bodyMedium,
                ),
              ),
            )
            ..add(const SizedBox(height: AppSpacing.xl))
            ..add(
              Text(
                'Achievements',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.deepGreen,
                ),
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
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.deepGreen,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                achievement.description,
                                style: textTheme.bodyMedium,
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

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final HabitSummary summary;

  @override
  Widget build(BuildContext context) {
    final completedCard = MetricStatCard(
      label: 'Completed',
      value: '${summary.completedDays}',
      icon: Icons.check_circle_outline_rounded,
      caption: summary.completedDays == 1 ? 'day' : 'days',
    );
    final missedCard = MetricStatCard(
      label: 'Missed',
      value: '${summary.missedDays}',
      icon: Icons.cancel_outlined,
      caption: '${summary.pendingDays} pending',
    );
    final completionCard = MetricStatCard(
      label: 'Completion',
      value: '${summary.completionPercentage}%',
      icon: Icons.pie_chart_outline_rounded,
      caption: 'Of elapsed days',
    );
    final streakCard = MetricStatCard(
      label: 'Period streak',
      value:
          '${summary.bestStreakInPeriod} '
          '${summary.bestStreakInPeriod == 1 ? 'day' : 'days'}',
      icon: Icons.local_fire_department_outlined,
      caption: '${summary.longestOverallStreak}d all-time best',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 300) {
          return Column(
            children: [
              completedCard,
              const SizedBox(height: AppSpacing.md),
              missedCard,
              const SizedBox(height: AppSpacing.md),
              completionCard,
              const SizedBox(height: AppSpacing.md),
              streakCard,
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: completedCard),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: missedCard),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: completionCard),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: streakCard),
              ],
            ),
          ],
        );
      },
    );
  }
}
