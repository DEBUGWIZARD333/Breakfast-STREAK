import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../services/breakfast_habit_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/breakfast_status_badge.dart';
import '../widgets/week_progress_row.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.service});

  final BreakfastHabitService service;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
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
        return AppPage(
          title: 'Calendar',
          subtitle: 'See the small wins that make a morning routine.',
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This week',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: AppColors.deepGreen),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (snapshot.hasError)
                    Text('Could not load your calendar: ${snapshot.error}')
                  else if (!snapshot.hasData)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    WeekProgressRow(habit: snapshot.data!, today: today),
                    const SizedBox(height: AppSpacing.lg),
                    const BreakfastStatusLegend(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Text(
                'A checked day means you logged breakfast. Keep going at your own pace.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        );
      },
    );
  }
}
