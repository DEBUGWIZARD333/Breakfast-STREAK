import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

enum TipCategory { breakfastIdeas, hydration, nutrition }

extension _TipCategoryLabel on TipCategory {
  String get label => switch (this) {
    TipCategory.breakfastIdeas => 'Breakfast ideas',
    TipCategory.hydration => 'Hydration',
    TipCategory.nutrition => 'General nutrition',
  };

  IconData get icon => switch (this) {
    TipCategory.breakfastIdeas => Icons.restaurant_menu_rounded,
    TipCategory.hydration => Icons.water_drop_outlined,
    TipCategory.nutrition => Icons.eco_outlined,
  };
}

class _TipItem {
  const _TipItem({
    required this.category,
    required this.icon,
    required this.title,
    required this.description,
  });

  final TipCategory category;
  final IconData icon;
  final String title;
  final String description;
}

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  TipCategory? _selectedCategory;

  static const _tips = <_TipItem>[
    _TipItem(
      category: TipCategory.breakfastIdeas,
      icon: Icons.schedule_rounded,
      title: 'Prep one step the night before',
      description:
          'Soak oats, set out a bowl, or slice fruit in advance so morning '
          'breakfast takes just a few minutes.',
    ),
    _TipItem(
      category: TipCategory.breakfastIdeas,
      icon: Icons.restaurant_menu_rounded,
      title: 'Keep a 5-minute fallback',
      description:
          'Stock a reliable quick option—like yogurt with berries, whole-grain '
          'toast with nut butter, or a boiled egg with fruit.',
    ),
    _TipItem(
      category: TipCategory.breakfastIdeas,
      icon: Icons.wb_sunny_outlined,
      title: 'Rotate 3 simple favorites',
      description:
          'Having three go-to breakfasts removes morning decision fatigue and '
          'makes consistency easier.',
    ),
    _TipItem(
      category: TipCategory.hydration,
      icon: Icons.water_drop_outlined,
      title: 'Start with a glass of water',
      description:
          'Drinking water shortly after waking helps rehydrate your body '
          'after overnight sleep.',
    ),
    _TipItem(
      category: TipCategory.hydration,
      icon: Icons.local_drink_outlined,
      title: 'Pair water with your morning drink',
      description:
          'Keep a glass of water next to your coffee or tea so hydration '
          'becomes an automatic habit.',
    ),
    _TipItem(
      category: TipCategory.hydration,
      icon: Icons.notifications_none_rounded,
      title: 'Keep a bottle visible',
      description:
          'Placing a filled bottle near your breakfast spot or workspace is a '
          'gentle visual cue to sip throughout the morning.',
    ),
    _TipItem(
      category: TipCategory.nutrition,
      icon: Icons.eco_outlined,
      title: 'Pair fiber with protein',
      description:
          'Combining whole grains or fruit with protein sources like eggs, '
          'yogurt, tofu, or nuts can support steady morning energy.',
    ),
    _TipItem(
      category: TipCategory.nutrition,
      icon: Icons.palette_outlined,
      title: 'Add a pop of color',
      description:
          'Including a handful of berries, sliced banana, or spinach adds '
          'varied vitamins and minerals to simple meals.',
    ),
    _TipItem(
      category: TipCategory.nutrition,
      icon: Icons.favorite_outline_rounded,
      title: 'Focus on steady habits',
      description:
          'A missed day is just a chance to begin again tomorrow—small, '
          'repeatable choices matter most over time.',
    ),
  ];

  _TipItem _tipOfTheDay() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return _tips[dayOfYear % _tips.length];
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dailyTip = _tipOfTheDay();
    final categoriesToShow = _selectedCategory == null
        ? TipCategory.values
        : [_selectedCategory!];

    return AppPage(
      title: 'Breakfast tips',
      subtitle: 'Simple ideas for making breakfast a little easier.',
      children: [
        AppCard(
          color: AppColors.softGreen,
          showShadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TODAY’S TIP • ${dailyTip.category.label.toUpperCase()}',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.deepGreen,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                dailyTip.title,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.deepGreen,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(dailyTip.description, style: textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _selectedCategory == null,
              onSelected: (_) => setState(() => _selectedCategory = null),
            ),
            for (final category in TipCategory.values)
              ChoiceChip(
                label: Text(category.label),
                selected: _selectedCategory == category,
                onSelected: (_) => setState(() => _selectedCategory = category),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final category in categoriesToShow) ...[
          Row(
            children: [
              Icon(
                category.icon,
                size: AppIconSizes.medium,
                color: AppColors.green,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                category.label,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.deepGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final tip in _tips.where((t) => t.category == category)) ...[
            _TipCard(
              icon: tip.icon,
              title: tip.title,
              description: tip.description,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          color: AppColors.paleGreen,
          showShadow: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: AppIconSizes.medium,
                color: AppColors.muted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'General educational information only, not personalized '
                  'medical or dietary advice. Consult a qualified healthcare '
                  'professional for individual guidance.',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ),
            ],
          ),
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
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: AppColors.deepGreen),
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
