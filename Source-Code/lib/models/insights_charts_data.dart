import '../utils/date_utils.dart';
import 'breakfast_habit.dart';

class LabeledChartValue {
  const LabeledChartValue({required this.label, required this.value});

  final String label;
  final double value;
}

class InsightsChartsData {
  const InsightsChartsData({
    required this.hasAnyData,
    required this.completionTrend,
    required this.weekdayConsistency,
    required this.monthlyPerformance,
  });

  final bool hasAnyData;
  final List<LabeledChartValue> completionTrend;
  final List<LabeledChartValue> weekdayConsistency;
  final List<LabeledChartValue> monthlyPerformance;

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  factory InsightsChartsData.fromHabit(BreakfastHabit habit, DateTime today) {
    if (habit.completedDates.isEmpty) {
      return const InsightsChartsData(
        hasAnyData: false,
        completionTrend: [],
        weekdayConsistency: [],
        monthlyPerformance: [],
      );
    }

    final currentDay = DateTime.utc(today.year, today.month, today.day);
    final thisMonday = currentDay.subtract(
      Duration(days: currentDay.weekday - DateTime.monday),
    );

    // 1. Completion trend over the last 4 weeks (real completion % of elapsed days).
    final trend = <LabeledChartValue>[];
    for (var weekOffset = 3; weekOffset >= 0; weekOffset--) {
      final weekStart = thisMonday.subtract(Duration(days: weekOffset * 7));
      var completed = 0;
      var elapsed = 0;
      for (var d = 0; d < 7; d++) {
        final day = weekStart.add(Duration(days: d));
        final status = habit.statusOn(
          DateTime(day.year, day.month, day.day),
          DateTime(currentDay.year, currentDay.month, currentDay.day),
        );
        if (status == BreakfastDayStatus.completed) {
          completed++;
          elapsed++;
        } else if (status == BreakfastDayStatus.missed) {
          elapsed++;
        }
      }
      final pct = elapsed == 0 ? 0.0 : ((completed / elapsed) * 100).roundToDouble();
      trend.add(
        LabeledChartValue(
          label: '${weekStart.month}/${weekStart.day}',
          value: pct,
        ),
      );
    }

    // 2. Weekly consistency: total completed check-ins per weekday (Mon..Sun).
    final weekdayCounts = List<int>.filled(7, 0);
    for (final key in habit.completedDates) {
      final parsed = DateTime.parse(key);
      final cal = DateTime.utc(parsed.year, parsed.month, parsed.day);
      weekdayCounts[cal.weekday - 1]++;
    }
    final consistency = [
      for (var i = 0; i < 7; i++)
        LabeledChartValue(
          label: _weekdayLabels[i],
          value: weekdayCounts[i].toDouble(),
        ),
    ];

    // 3. Monthly performance: completed days in each of the last 4 months.
    final monthly = <LabeledChartValue>[];
    for (var monthOffset = 3; monthOffset >= 0; monthOffset--) {
      final monthStart = DateTime.utc(
        currentDay.year,
        currentDay.month - monthOffset,
        1,
      );
      final daysInMonth = DateTime.utc(
        monthStart.year,
        monthStart.month + 1,
        0,
      ).day;
      var count = 0;
      for (var day = 1; day <= daysInMonth; day++) {
        final key = dateKey(DateTime(monthStart.year, monthStart.month, day));
        if (habit.completedDates.contains(key)) {
          count++;
        }
      }
      monthly.add(
        LabeledChartValue(
          label: _shortMonths[monthStart.month - 1],
          value: count.toDouble(),
        ),
      );
    }

    return InsightsChartsData(
      hasAnyData: true,
      completionTrend: trend,
      weekdayConsistency: consistency,
      monthlyPerformance: monthly,
    );
  }
}
