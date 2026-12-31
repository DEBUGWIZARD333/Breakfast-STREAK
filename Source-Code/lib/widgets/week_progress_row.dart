import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../utils/date_utils.dart';

class WeekProgressRow extends StatelessWidget {
  const WeekProgressRow({super.key, required this.habit, required this.today});

  final BreakfastHabit habit;
  final DateTime today;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final monday = startOfWeek(today);
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final date = monday.add(Duration(days: index));
        final isCompleted = habit.isCompletedOn(date);
        final isToday = dateOnly(date) == dateOnly(today);
        return Column(
          children: [
            Text(
              _dayLabels[index],
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
                color: isCompleted ? colors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: isToday && !isCompleted
                    ? Border.all(color: colors.primary, width: 1.5)
                    : null,
              ),
              child: isCompleted
                  ? Icon(
                      Icons.check_rounded,
                      color: colors.onPrimary,
                      size: AppIconSizes.medium,
                    )
                  : Text(
                      '${date.day}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: isToday ? FontWeight.w700 : null,
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }
}
