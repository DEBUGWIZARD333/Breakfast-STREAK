import 'package:material_ui/material_ui.dart';

import '../models/breakfast_habit.dart';
import '../services/breakfast_habit_service.dart';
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
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 32),
              children: [
                Text(
                  'Breakfast\nHabit Streak',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF244C3D),
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _dateLabel(now),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                StreakSummaryCard(streak: habit.currentStreak(now)),
                const SizedBox(height: 28),
                Text(
                  'This week',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                WeekProgressRow(habit: habit, today: now),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          completedToday
                              ? 'Breakfast checked off!'
                              : 'Make a little time for you',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          completedToday
                              ? 'You showed up for yourself this morning.'
                              : 'A nourishing breakfast is a lovely way to begin.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 18),
                        BreakfastCheckInButton(
                          isCompleted: completedToday,
                          isSaving: _isSaving,
                          onPressed: _toggleToday,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
