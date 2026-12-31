import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../utils/date_utils.dart';
import 'breakfast_status_badge.dart';

class WeekProgressRow extends StatelessWidget {
  const WeekProgressRow({super.key, required this.habit, required this.today});

  final BreakfastHabit habit;
  final DateTime today;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final monday = startOfWeek(today);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final date = monday.add(Duration(days: index));
        final status = habit.statusOn(date, today);
        final isToday = dateOnly(date) == dateOnly(today);

        final backgroundColor = switch (status) {
          BreakfastDayStatus.completed => colors.primary,
          BreakfastDayStatus.missed => status.backgroundColor,
          BreakfastDayStatus.pending => AppColors.white,
        };
        final border = switch (status) {
          BreakfastDayStatus.completed => null,
          BreakfastDayStatus.missed => Border.all(
            color: AppColors.error.withValues(alpha: 0.35),
          ),
          BreakfastDayStatus.pending => Border.all(
            color: isToday ? colors.primary : AppColors.border,
            width: isToday ? 1.5 : 1,
          ),
        };

        return Semantics(
          label: '${_dayLabels[index]} ${date.day}: ${status.label}',
          child: Column(
            children: [
              Text(
                _dayLabels[index],
                style: textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: border,
                ),
                child: switch (status) {
                  BreakfastDayStatus.completed => Icon(
                    status.icon,
                    color: colors.onPrimary,
                    size: AppIconSizes.medium,
                  ),
                  BreakfastDayStatus.missed => Icon(
                    status.icon,
                    color: status.foregroundColor,
                    size: AppIconSizes.medium,
                  ),
                  BreakfastDayStatus.pending => Text(
                    '${date.day}',
                    style: textTheme.labelLarge?.copyWith(
                      color: isToday ? colors.primary : colors.onSurface,
                      fontWeight: isToday ? FontWeight.w700 : null,
                    ),
                  ),
                },
              ),
            ],
          ),
        );
      }),
    );
  }
}
