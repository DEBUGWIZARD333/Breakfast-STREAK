import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/breakfast_habit.dart';
import '../models/journal_entry.dart';
import '../repositories/daily_breakfast_repository.dart';
import '../repositories/journal_repository.dart';
import '../storage/journal_photo_storage.dart';
import '../utils/date_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_text_field.dart';
import '../widgets/breakfast_status_badge.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({
    super.key,
    required this.repository,
    this.dailyBreakfastRepository,
    this.photoStorage = const JournalPhotoStorage(),
  });

  final JournalRepository repository;
  final DailyBreakfastRepository? dailyBreakfastRepository;
  final JournalPhotoStorage photoStorage;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  late Future<({List<JournalEntry> entries, BreakfastHabit habit})> _data;
  DateTime _selectedDate = dateOnly(DateTime.now());
  String? _pendingPhotoPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<({List<JournalEntry> entries, BreakfastHabit habit})>
  _loadData() async {
    final entries = await widget.repository.getAll();
    final records =
        await widget.dailyBreakfastRepository?.getAll() ?? const [];
    return (entries: entries, habit: BreakfastHabit.fromRecords(records));
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = dateOnly(picked));
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      final size = await File(picked.path).length();
      JournalPhotoStorage.validate(fileName: picked.name, byteLength: size);
      setState(() => _pendingPhotoPath = picked.path);
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $error')),
      );
    }
  }

  Future<void> _saveEntry() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final entryId = now.microsecondsSinceEpoch.toString();
      final targetDateKey = dateKey(_selectedDate);

      String? savedPhotoPath;
      if (_pendingPhotoPath != null) {
        savedPhotoPath = await widget.photoStorage.savePhoto(
          entryId: entryId,
          sourcePath: _pendingPhotoPath!,
        );
      }

      await widget.repository.save(
        JournalEntry(
          id: entryId,
          dateKey: targetDateKey,
          breakfastName: _nameController.text.trim(),
          text: _descriptionController.text.trim(),
          photoPath: savedPhotoPath,
          dailyRecordDateKey: targetDateKey,
          createdAt: now,
          updatedAt: now,
        ),
      );

      if (!mounted) return;
      _nameController.clear();
      _descriptionController.clear();
      setState(() {
        _pendingPhotoPath = null;
        _selectedDate = dateOnly(DateTime.now());
        _data = _loadData();
        _isSaving = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your journal entry: $error')),
      );
    }
  }

  Future<void> _deleteEntry(JournalEntry entry) async {
    await widget.repository.delete(entry.id);
    await widget.photoStorage.deletePhoto(entry.photoPath);
    if (!mounted) return;
    setState(() {
      _data = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = dateOnly(DateTime.now());

    return AppPage(
      title: 'Journal',
      subtitle: 'Record what you ate, when, and an optional food photo.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _nameController,
                label: 'Breakfast name',
                hint: 'e.g. Oatmeal & berries',
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a breakfast name.';
                  }
                  if (trimmed.length < 2) {
                    return 'Breakfast name must be at least 2 characters.';
                  }
                  if (trimmed.length > 80) {
                    return 'Breakfast name must be 80 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'How did it taste or make you feel?',
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please add a short description.';
                  }
                  if (trimmed.length > 500) {
                    return 'Description must be 500 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: EdgeInsets.zero,
                child: Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.green,
                    ),
                    title: const Text('Date'),
                    subtitle: Text(dateKey(_selectedDate)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickDate,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_pendingPhotoPath != null) ...[
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        child: Image.file(
                          File(_pendingPhotoPath!),
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _pendingPhotoPath = null),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Remove photo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _pickPhoto,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('Add food photo (optional)'),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppButton(
                label: 'Save entry',
                icon: Icons.bookmark_add_outlined,
                isLoading: _isSaving,
                onPressed: _saveEntry,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Your entries',
          style: textTheme.titleMedium?.copyWith(color: AppColors.deepGreen),
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<({List<JournalEntry> entries, BreakfastHabit habit})>(
          future: _data,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load your journal: ${snapshot.error}');
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final entries = snapshot.data!.entries;
            final habit = snapshot.data!.habit;
            if (entries.isEmpty) {
              return const AppCard(
                child: Text('Your breakfast reflections will appear here.'),
              );
            }
            return Column(
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  entry.breakfastName.isEmpty
                                      ? 'Breakfast reflection'
                                      : entry.breakfastName,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.deepGreen,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete entry',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => _deleteEntry(entry),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                entry.dateKey,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              BreakfastStatusBadge(
                                status: habit.statusOn(
                                  DateTime.parse(
                                    entry.dailyRecordDateKey ?? entry.dateKey,
                                  ),
                                  today,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(entry.text, style: textTheme.bodyMedium),
                          if (entry.photoPath != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadii.small,
                              ),
                              child: Image.file(
                                File(entry.photoPath!),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Text(
                                      'Photo unavailable on this device.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                              ),
                            ),
                          ],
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
