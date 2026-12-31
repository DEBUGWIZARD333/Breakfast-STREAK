import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import 'app_card.dart';

class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({super.key, required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      color: AppColors.softGreen,
      padding: const EdgeInsets.all(AppSpacing.xl),
      showShadow: false,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR CURRENT STREAK',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$streak ${streak == 1 ? 'day' : 'days'}',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: AppColors.deepGreen),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  streak == 0
                      ? 'Start your streak with breakfast today.'
                      : 'A lovely start to every morning.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Icon(
            Icons.wb_sunny_rounded,
            color: AppColors.green,
            size: AppIconSizes.extraLarge,
          ),
        ],
      ),
    );
  }
}
