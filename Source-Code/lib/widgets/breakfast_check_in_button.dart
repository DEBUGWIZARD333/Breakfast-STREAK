import 'package:material_ui/material_ui.dart';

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
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton.icon(
        onPressed: isSaving ? null : onPressed,
        icon: isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(isCompleted ? Icons.undo_rounded : Icons.restaurant_rounded),
        label: Text(
          isSaving
              ? 'Saving...'
              : isCompleted
              ? 'Undo today’s check-in'
              : 'I had breakfast',
        ),
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
