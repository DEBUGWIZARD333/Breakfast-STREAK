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

enum _JournalDateFilter { all, last7Days, last30Days, specificDate }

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
  JournalEntry? _editingEntry;
  _JournalDateFilter _filter = _JournalDateFilter.all;
  DateTime? _filterDate;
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

  Future<void> _pickFilterDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? today,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _filterDate = dateOnly(picked);
      _filter = _JournalDateFilter.specificDate;
    });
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

  void _startEditing(JournalEntry entry) {
    setState(() {
      _editingEntry = entry;
      _nameController.text = entry.breakfastName;
      _descriptionController.text = entry.text;
      _selectedDate = dateOnly(DateTime.parse(entry.dateKey));
      _pendingPhotoPath = entry.photoPath;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingEntry = null;
      _nameController.clear();
      _descriptionController.clear();
      _selectedDate = dateOnly(DateTime.now());
      _pendingPhotoPath = null;
    });
  }

  Future<void> _saveEntry() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final editing = _editingEntry;
    final oldPhotoPath = editing?.photoPath;
    String? newlySavedPhotoPath;

    try {
      final now = DateTime.now();
      final entryId = editing?.id ?? now.microsecondsSinceEpoch.toString();
      final targetDateKey = dateKey(_selectedDate);

      String? finalPhotoPath;
      if (_pendingPhotoPath != null) {
        if (editing != null && _pendingPhotoPath == oldPhotoPath) {
          finalPhotoPath = oldPhotoPath;
        } else {
          final photoId = '${entryId}_${now.microsecondsSinceEpoch}';
          newlySavedPhotoPath = await widget.photoStorage.savePhoto(
            entryId: photoId,
            sourcePath: _pendingPhotoPath!,
          );
          finalPhotoPath = newlySavedPhotoPath;
        }
      }

      await widget.repository.save(
        JournalEntry(
          id: entryId,
          dateKey: targetDateKey,
          breakfastName: _nameController.text.trim(),
          text: _descriptionController.text.trim(),
          photoPath: finalPhotoPath,
          dailyRecordDateKey: targetDateKey,
          createdAt: editing?.createdAt ?? now,
          updatedAt: now,
        ),
      );

      // Clean up replaced or removed photo only after the new record is saved.
      if (oldPhotoPath != null && oldPhotoPath != finalPhotoPath) {
        await widget.photoStorage.deletePhoto(oldPhotoPath);
      }

      if (!mounted) return;
      _nameController.clear();
      _descriptionController.clear();
      setState(() {
        _editingEntry = null;
        _pendingPhotoPath = null;
        _selectedDate = dateOnly(DateTime.now());
        _data = _loadData();
        _isSaving = false;
      });
    } on FormatException catch (error) {
      await widget.photoStorage.deletePhoto(newlySavedPhotoPath);
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on Exception catch (error) {
      await widget.photoStorage.deletePhoto(newlySavedPhotoPath);
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your journal entry: $error')),
      );
    }
  }

  Future<void> _confirmAndDeleteEntry(JournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete journal entry?'),
        content: const Text(
          'This will permanently remove this entry and any attached photo '
          'from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await widget.repository.delete(entry.id);
    await widget.photoStorage.deletePhoto(entry.photoPath);
    if (!mounted) return;
    setState(() {
      if (_editingEntry?.id == entry.id) {
        _editingEntry = null;
        _nameController.clear();
        _descriptionController.clear();
        _pendingPhotoPath = null;
      }
      _data = _loadData();
    });
  }

  void _showImagePreview(String path, String title) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(title),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  tooltip: 'Close preview',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Text('Photo unavailable on this device.'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEntryDetail(JournalEntry entry, BreakfastDayStatus status) {
    final textTheme = Theme.of(context).textTheme;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          entry.breakfastName.isEmpty
              ? 'Breakfast reflection'
              : entry.breakfastName,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.dateKey,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  BreakfastStatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(entry.text, style: textTheme.bodyMedium),
              if (entry.photoPath != null) ...[
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  child: Image.file(
                    File(entry.photoPath!),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Text(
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
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _confirmAndDeleteEntry(entry);
            },
            child: const Text('Delete'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _startEditing(entry);
            },
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<JournalEntry> _applyDateFilter(List<JournalEntry> entries) {
    final today = dateOnly(DateTime.now());
    return switch (_filter) {
      _JournalDateFilter.all => entries,
      _JournalDateFilter.last7Days => entries.where((entry) {
        final date = dateOnly(DateTime.parse(entry.dateKey));
        final diff = today.difference(date).inDays;
        return diff >= 0 && diff < 7;
      }).toList(),
      _JournalDateFilter.last30Days => entries.where((entry) {
        final date = dateOnly(DateTime.parse(entry.dateKey));
        final diff = today.difference(date).inDays;
        return diff >= 0 && diff < 30;
      }).toList(),
      _JournalDateFilter.specificDate =>
        _filterDate == null
            ? entries
            : entries
                  .where((entry) => entry.dateKey == dateKey(_filterDate!))
                  .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = dateOnly(DateTime.now());

    return AppPage(
      title: 'Journal',
      subtitle: 'Record what you ate, when, and an optional food photo.',
      children: [
        if (_editingEntry != null) ...[
          AppCard(
            color: AppColors.softGreen,
            showShadow: false,
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, color: AppColors.deepGreen),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Editing entry from ${_editingEntry!.dateKey}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _cancelEditing,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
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
                      GestureDetector(
                        onTap: () => _showImagePreview(
                          _pendingPhotoPath!,
                          'Photo preview',
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.small),
                          child: Image.file(
                            File(_pendingPhotoPath!),
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: _isSaving ? null : _pickPhoto,
                            icon: const Icon(Icons.swap_horiz_rounded),
                            label: const Text('Replace photo'),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _pendingPhotoPath = null),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Remove'),
                          ),
                        ],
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
                label: _editingEntry == null ? 'Save entry' : 'Update entry',
                icon: _editingEntry == null
                    ? Icons.bookmark_add_outlined
                    : Icons.check_rounded,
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
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _filter == _JournalDateFilter.all,
              onSelected: (_) =>
                  setState(() => _filter = _JournalDateFilter.all),
            ),
            ChoiceChip(
              label: const Text('7 days'),
              selected: _filter == _JournalDateFilter.last7Days,
              onSelected: (_) =>
                  setState(() => _filter = _JournalDateFilter.last7Days),
            ),
            ChoiceChip(
              label: const Text('30 days'),
              selected: _filter == _JournalDateFilter.last30Days,
              onSelected: (_) =>
                  setState(() => _filter = _JournalDateFilter.last30Days),
            ),
            ActionChip(
              avatar: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(
                _filter == _JournalDateFilter.specificDate &&
                        _filterDate != null
                    ? dateKey(_filterDate!)
                    : 'Pick date',
              ),
              onPressed: _pickFilterDate,
            ),
          ],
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
            final allEntries = snapshot.data!.entries;
            final habit = snapshot.data!.habit;
            final filteredEntries = _applyDateFilter(allEntries);

            if (allEntries.isEmpty) {
              return const AppCard(
                child: Text('Your breakfast reflections will appear here.'),
              );
            }
            if (filteredEntries.isEmpty) {
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('No journal entries match this date filter.'),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () =>
                          setState(() => _filter = _JournalDateFilter.all),
                      child: const Text('Show all entries'),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final entry in filteredEntries)
                  () {
                    final status = habit.statusOn(
                      DateTime.parse(entry.dailyRecordDateKey ?? entry.dateKey),
                      today,
                    );
                    final title = entry.breakfastName.isEmpty
                        ? 'Breakfast reflection'
                        : entry.breakfastName;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadii.large),
                          onTap: () => _showEntryDetail(entry, status),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: textTheme.titleSmall?.copyWith(
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit entry',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _startEditing(entry),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete entry',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                      ),
                                      onPressed: () =>
                                          _confirmAndDeleteEntry(entry),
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
                                    BreakfastStatusBadge(status: status),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(entry.text, style: textTheme.bodyMedium),
                                if (entry.photoPath != null) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  if (File(entry.photoPath!).existsSync())
                                    GestureDetector(
                                      onTap: () => _showImagePreview(
                                        entry.photoPath!,
                                        title,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.small,
                                        ),
                                        child: Image.file(
                                          File(entry.photoPath!),
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Text(
                                                    'Photo unavailable on this device.',
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color:
                                                              AppColors.muted,
                                                        ),
                                                  ),
                                        ),
                                      ),
                                    )
                                  else
                                    Text(
                                      'Photo unavailable on this device.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }(),
              ],
            );
          },
        ),
      ],
    );
  }
}
