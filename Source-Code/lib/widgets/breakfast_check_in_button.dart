import 'package:material_ui/material_ui.dart';

import 'app_button.dart';

class BreakfastCheckInButton extends StatelessWidget {
  const BreakfastCheckInButton({
    super.key,
    required this.isCompleted,
    required this.isSaving,
    required this.onPressed,
  });

  final bool isCompleted;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      isLoading: isSaving,
      icon: isCompleted ? Icons.undo_rounded : Icons.restaurant_rounded,
      label: isCompleted ? 'Undo today’s check-in' : 'I had breakfast',
      onPressed: onPressed,
    );
  }
}
