import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Breakfast tips',
      subtitle: 'Simple ideas for making breakfast a little easier.',
      children: const [
        _TipCard(
          icon: Icons.schedule_rounded,
          title: 'Make it easy',
          description: 'Prepare one small part of breakfast the night before.',
        ),
        SizedBox(height: AppSpacing.md),
        _TipCard(
          icon: Icons.restaurant_menu_rounded,
          title: 'Keep a few favorites',
          description:
              'Choose simple options you enjoy and can reach for quickly.',
        ),
        SizedBox(height: AppSpacing.md),
        _TipCard(
          icon: Icons.favorite_outline_rounded,
          title: 'Be kind to yourself',
          description: 'A missed day is just a chance to begin again tomorrow.',
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: AppColors.deepGreen),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
