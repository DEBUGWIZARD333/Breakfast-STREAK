import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../services/breakfast_habit_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/streak_summary_card.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.service});

  final BreakfastHabitService service;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late final Future<BreakfastHabit> _habit;

  @override
  void initState() {
    super.initState();
    _habit = widget.service.load();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return FutureBuilder<BreakfastHabit>(
      future: _habit,
      builder: (context, snapshot) {
        final children = <Widget>[];
        if (snapshot.hasError) {
          children.add(Text('Could not load your insights: ${snapshot.error}'));
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          children
            ..add(
              StreakSummaryCard(streak: snapshot.data!.currentStreak(today)),
            )
            ..add(const SizedBox(height: AppSpacing.lg))
            ..add(
              AppCard(
                child: Text(
                  '${snapshot.data!.completedDates.length} breakfast check-ins '
                  'saved on this device.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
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
