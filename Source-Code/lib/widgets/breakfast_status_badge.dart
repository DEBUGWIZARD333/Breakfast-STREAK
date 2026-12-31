import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';

extension BreakfastDayStatusPresentation on BreakfastDayStatus {
  String get label => switch (this) {
    BreakfastDayStatus.completed => 'Completed',
    BreakfastDayStatus.missed => 'Missed',
    BreakfastDayStatus.pending => 'Pending',
  };

  IconData get icon => switch (this) {
    BreakfastDayStatus.completed => Icons.check_rounded,
    BreakfastDayStatus.missed => Icons.close_rounded,
    BreakfastDayStatus.pending => Icons.schedule_rounded,
  };

  Color get foregroundColor => switch (this) {
    BreakfastDayStatus.completed => AppColors.deepGreen,
    BreakfastDayStatus.missed => AppColors.error,
    BreakfastDayStatus.pending => AppColors.muted,
  };

  Color get backgroundColor => switch (this) {
    BreakfastDayStatus.completed => AppColors.softGreen,
    BreakfastDayStatus.missed => AppColors.error.withValues(alpha: 0.12),
    BreakfastDayStatus.pending => AppColors.paleGreen,
  };
}

class BreakfastStatusBadge extends StatelessWidget {
  const BreakfastStatusBadge({super.key, required this.status});

  final BreakfastDayStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.icon,
            size: AppIconSizes.small,
            color: status.foregroundColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            status.label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: status.foregroundColor),
          ),
        ],
      ),
    );
  }
}

class BreakfastStatusLegend extends StatelessWidget {
  const BreakfastStatusLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: const [
        BreakfastStatusBadge(status: BreakfastDayStatus.completed),
        BreakfastStatusBadge(status: BreakfastDayStatus.pending),
        BreakfastStatusBadge(status: BreakfastDayStatus.missed),
      ],
    );
  }
}
