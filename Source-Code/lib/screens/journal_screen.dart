import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Journal',
      subtitle: 'A little space to reflect on your breakfast routine.',
      children: [
        AppCard(
          color: AppColors.softGreen,
          showShadow: false,
          child: Column(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                size: AppIconSizes.extraLarge,
                color: AppColors.green,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Your breakfast reflections will live here.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.deepGreen),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
