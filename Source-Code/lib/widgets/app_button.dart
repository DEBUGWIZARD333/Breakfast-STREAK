import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final leading = isLoading
        ? const SizedBox(
            width: AppIconSizes.medium,
            height: AppIconSizes.medium,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.deepGreen,
            ),
          )
        : icon == null
        ? null
        : Icon(icon, size: AppIconSizes.large);

    return SizedBox(
      width: expand ? double.infinity : null,
      height: AppSpacing.buttonHeight,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                isLoading ? 'Saving...' : label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
