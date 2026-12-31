import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Settings',
      subtitle: 'Your habit tracker, just the way you like it.',
      children: [
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.phone_iphone_rounded, color: AppColors.green),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Private by default',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: AppColors.deepGreen),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Your breakfast check-ins are stored on this device. '
                      'No account is needed.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
