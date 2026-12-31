import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/activity_history_item.dart';
import '../models/breakfast_habit.dart';
import '../repositories/daily_breakfast_repository.dart';
import '../repositories/journal_repository.dart';
import '../utils/date_utils.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/breakfast_status_badge.dart';

enum _HistoryFilter { all, last7Days, last30Days, specificDate }

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({
    super.key,
    required this.dailyBreakfastRepository,
    required this.journalRepository,
  });

  final DailyBreakfastRepository dailyBreakfastRepository;
  final JournalRepository journalRepository;

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  late Future<List<ActivityHistoryItem>> _history;
  _HistoryFilter _filter = _HistoryFilter.all;
  DateTime? _selectedDate;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _history = _loadHistory();
  }

  Future<List<ActivityHistoryItem>> _loadHistory() async {
    final records = await widget.dailyBreakfastRepository.getAll();
    final journalEntries = await widget.journalRepository.getAll();
    return ActivityHistoryItem.buildFromStorage(
      records: records,
      journalEntries: journalEntries,
      today: DateTime.now(),
    );
  }

  Future<void> _pickFilterDate() async {
    final now = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = dateOnly(picked);
      _filter = _HistoryFilter.specificDate;
    });
  }

  List<ActivityHistoryItem> _applyFilter(List<ActivityHistoryItem> items) {
    final today = dateOnly(DateTime.now());
    return switch (_filter) {
      _HistoryFilter.all => items,
      _HistoryFilter.last7Days => items.where((item) {
        final diff = today.difference(item.date).inDays;
        return diff >= 0 && diff < 7;
      }).toList(),
      _HistoryFilter.last30Days => items.where((item) {
        final diff = today.difference(item.date).inDays;
        return diff >= 0 && diff < 30;
      }).toList(),
      _HistoryFilter.specificDate =>
        _selectedDate == null
            ? items
            : items
                  .where((item) => item.dateKey == dateKey(_selectedDate!))
                  .toList(),
    };
  }

  String _formatDate(DateTime date) {
    return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<ActivityHistoryItem>>(
      future: _history,
      builder: (context, snapshot) {
        final children = <Widget>[];

        if (snapshot.hasError) {
          children.add(
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Could not load activity history',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('${snapshot.error}', style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _history = _loadHistory();
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          children.add(
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        } else {
          final allItems = snapshot.data!;
          final filteredItems = _applyFilter(allItems);

          children.add(
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == _HistoryFilter.all,
                  onSelected: (_) =>
                      setState(() => _filter = _HistoryFilter.all),
                ),
                ChoiceChip(
                  label: const Text('7 days'),
                  selected: _filter == _HistoryFilter.last7Days,
                  onSelected: (_) =>
                      setState(() => _filter = _HistoryFilter.last7Days),
                ),
                ChoiceChip(
                  label: const Text('30 days'),
                  selected: _filter == _HistoryFilter.last30Days,
                  onSelected: (_) =>
                      setState(() => _filter = _HistoryFilter.last30Days),
                ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    _filter == _HistoryFilter.specificDate &&
                            _selectedDate != null
                        ? dateKey(_selectedDate!)
                        : 'Pick date',
                  ),
                  onPressed: _pickFilterDate,
                ),
              ],
            ),
          );
          children.add(const SizedBox(height: AppSpacing.lg));

          if (allItems.isEmpty) {
            children.add(
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No activity history yet',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Your daily breakfast check-ins and journal reflections '
                      'will appear here in chronological order.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (filteredItems.isEmpty) {
            children.add(
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No entries match this date filter',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Try another date range or view all saved activity.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: () =>
                          setState(() => _filter = _HistoryFilter.all),
                      child: const Text('Show all activity'),
                    ),
                  ],
                ),
              ),
            );
          } else {
            for (final item in filteredItems) {
              children.add(_HistoryItemCard(
                item: item,
                formattedDate: _formatDate(item.date),
              ));
              children.add(const SizedBox(height: AppSpacing.md));
            }
          }
        }

        return AppPage(
          title: 'Activity history',
          subtitle: 'Your breakfast check-ins and journal notes over time.',
          children: children,
        );
      },
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({
    required this.item,
    required this.formattedDate,
  });

  final ActivityHistoryItem item;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final completedAt = item.completedAt;
    final timeLabel = completedAt == null
        ? null
        : MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(TimeOfDay.fromDateTime(completedAt));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  formattedDate,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.deepGreen,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              BreakfastStatusBadge(status: item.status),
            ],
          ),
          if (item.status == BreakfastDayStatus.completed &&
              timeLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: AppIconSizes.small,
                  color: AppColors.muted,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Completed at $timeLabel',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ],
          if (item.journalEntries.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < item.journalEntries.length; i++) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
                child: Text(
                  item.journalEntries[i].text,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                ),
              ),
              if (i < item.journalEntries.length - 1)
                const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ],
      ),
    );
  }
}
