import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/journal_entry.dart';
import '../repositories/journal_repository.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_text_field.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.repository});

  final JournalRepository repository;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _controller = TextEditingController();
  late Future<List<JournalEntry>> _entries;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _entries = widget.repository.getAll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      await widget.repository.save(
        JournalEntry(
          id: now.microsecondsSinceEpoch.toString(),
          dateKey: dateKey(now),
          text: text,
          createdAt: now,
          updatedAt: now,
        ),
      );
      if (!mounted) return;
      setState(() {
        _controller.clear();
        _entries = widget.repository.getAll();
        _isSaving = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your journal entry: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Journal',
      subtitle: 'A little space to reflect on your breakfast routine.',
      children: [
        AppTextField(
          controller: _controller,
          label: 'Breakfast reflection',
          hint: 'What did you enjoy today?',
          maxLines: 3,
          textInputAction: TextInputAction.newline,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Save entry',
          icon: Icons.bookmark_add_outlined,
          isLoading: _isSaving,
          onPressed: _controller.text.trim().isEmpty ? null : _saveEntry,
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Your entries',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppColors.deepGreen),
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<List<JournalEntry>>(
          future: _entries,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load your journal: ${snapshot.error}');
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data!.isEmpty) {
              return const AppCard(
                child: Text('Your breakfast reflections will appear here.'),
              );
            }
            return Column(
              children: [
                for (final entry in snapshot.data!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.dateKey,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: AppColors.muted),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(entry.text),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
