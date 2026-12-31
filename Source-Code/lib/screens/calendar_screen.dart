import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../services/breakfast_habit_service.dart';
import '../utils/date_utils.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/breakfast_status_badge.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.service});

  final BreakfastHabitService service;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late Future<BreakfastHabit> _habit;
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  static const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _monthNames = [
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
  static const _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDate = now;
    _habit = widget.service.load();
  }

  void _changeMonth(int delta) {
    final today = dateOnly(DateTime.now());
    final nextMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + delta,
    );
    final isCurrentMonth =
        nextMonth.year == today.year && nextMonth.month == today.month;

    setState(() {
      _displayedMonth = nextMonth;
      _selectedDate = isCurrentMonth ? today : nextMonth;
    });
  }

  bool _hasCompletedEntriesInMonth(BreakfastHabit habit, DateTime month) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    for (var day = 1; day <= daysInMonth; day++) {
      if (habit.isCompletedOn(DateTime(month.year, month.month, day))) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<BreakfastHabit>(
      future: _habit,
      builder: (context, snapshot) {
        final children = <Widget>[];

        if (snapshot.hasError) {
          children.add(
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Could not load your calendar',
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
                        _habit = widget.service.load();
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          children.add(
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        } else {
          final habit = snapshot.data!;
          final hasMonthEntries = _hasCompletedEntriesInMonth(
            habit,
            _displayedMonth,
          );
          final selectedStatus = habit.statusOn(_selectedDate, today);
          final selectedCompletedAt = habit.completedAtOn(_selectedDate);

          children.addAll([
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Text(
                          '${_monthNames[_displayedMonth.month - 1]} '
                          '${_displayedMonth.year}',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.deepGreen,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (final label in _weekdayLabels)
                        Expanded(
                          child: Center(
                            child: Text(
                              label,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _MonthlyGrid(
                    month: _displayedMonth,
                    today: today,
                    selectedDate: _selectedDate,
                    habit: habit,
                    onSelectDate: (date) {
                      setState(() {
                        _selectedDate = date;
                      });
                    },
                  ),
                  if (!hasMonthEntries) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'No breakfast records for this month yet.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const BreakfastStatusLegend(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SelectedDayCard(
              date: _selectedDate,
              today: today,
              status: selectedStatus,
              completedAt: selectedCompletedAt,
              weekdayNames: _weekdayNames,
              monthNames: _monthNames,
            ),
          ]);
        }

        return AppPage(
          title: 'Calendar',
          subtitle: 'See the small wins that make a morning routine.',
          children: children,
        );
      },
    );
  }
}

class _MonthlyGrid extends StatelessWidget {
  const _MonthlyGrid({
    required this.month,
    required this.today,
    required this.selectedDate,
    required this.habit,
    required this.onSelectDate,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selectedDate;
  final BreakfastHabit habit;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmptyCells = firstOfMonth.weekday - DateTime.monday;
    final totalCells = leadingEmptyCells + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rowCount, (row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: List.generate(7, (col) {
              final cellIndex = row * 7 + col;
              final dayNumber = cellIndex - leadingEmptyCells + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const Expanded(child: SizedBox(height: 40));
              }

              final date = DateTime(month.year, month.month, dayNumber);
              final status = habit.statusOn(date, today);
              final isSelected = date == selectedDate;
              final isToday = date == today;

              final fillColor = switch (status) {
                BreakfastDayStatus.completed => AppColors.green,
                BreakfastDayStatus.missed => AppColors.error.withValues(
                  alpha: 0.14,
                ),
                BreakfastDayStatus.pending => AppColors.paleGreen,
              };

              final textColor = switch (status) {
                BreakfastDayStatus.completed => AppColors.white,
                BreakfastDayStatus.missed => AppColors.error,
                BreakfastDayStatus.pending =>
                  isToday ? AppColors.deepGreen : AppColors.ink,
              };

              final border = isSelected
                  ? Border.all(color: AppColors.deepGreen, width: 2)
                  : isToday
                  ? Border.all(color: AppColors.green, width: 1.5)
                  : null;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: '$dayNumber: ${status.label}',
                  child: GestureDetector(
                    onTap: () => onSelectDate(date),
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxs,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        border: border,
                      ),
                      child: Text(
                        '$dayNumber',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: textColor,
                          fontWeight: isToday || isSelected
                              ? FontWeight.w700
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard({
    required this.date,
    required this.today,
    required this.status,
    required this.completedAt,
    required this.weekdayNames,
    required this.monthNames,
  });

  final DateTime date;
  final DateTime today;
  final BreakfastDayStatus status;
  final DateTime? completedAt;
  final List<String> weekdayNames;
  final List<String> monthNames;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formattedDate =
        '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} '
        '${date.day}, ${date.year}';

    final detailText = switch (status) {
      BreakfastDayStatus.completed =>
        completedAt == null
            ? 'Breakfast was logged on this day.'
            : 'Breakfast logged at '
                  '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(completedAt!))}.',
      BreakfastDayStatus.missed => 'No breakfast was logged on this day.',
      BreakfastDayStatus.pending =>
        date == today
            ? 'Today is still open — mark breakfast completed on Home.'
            : 'Upcoming day.',
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  formattedDate,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.deepGreen,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              BreakfastStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            detailText,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
