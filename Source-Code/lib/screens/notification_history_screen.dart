import 'package:material_ui/material_ui.dart';

import '../core/design_tokens.dart';
import '../models/notification_log_entry.dart';
import '../repositories/notification_history_repository.dart';
import '../utils/date_utils.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';

class NotificationHistoryScreen extends StatefulWidget {
  const NotificationHistoryScreen({super.key, required this.repository});

  final NotificationHistoryRepository repository;

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  late Future<List<NotificationLogEntry>> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.repository.getAll();
  }

  Future<void> _clearHistory() async {
    await widget.repository.clear();
    if (!mounted) return;
    setState(() {
      _entries = widget.repository.getAll();
    });
  }

  String _categoryLabel(String category) => switch (category) {
    'milestone' => 'Milestone',
    'daily_reminder' => 'Daily reminder',
    _ => 'Reminder',
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<NotificationLogEntry>>(
      future: _entries,
      builder: (context, snapshot) {
        final children = <Widget>[];

        if (snapshot.hasError) {
          children.add(
            AppCard(
              child: Text(
                'Could not load notification history: ${snapshot.error}',
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          children.add(const Center(child: CircularProgressIndicator()));
        } else {
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            children.add(
              const AppCard(
                child: Text(
                  'No notification history yet. Scheduled reminders and '
                  'milestone notifications will appear here.',
                ),
              ),
            );
          } else {
            children.add(
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearHistory,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Clear history'),
                ),
              ),
            );
            children.add(const SizedBox(height: AppSpacing.sm));
            for (final entry in entries) {
              final timeLabel = MaterialLocalizations.of(
                context,
              ).formatTimeOfDay(TimeOfDay.fromDateTime(entry.createdAt));
              children.add(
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
                                entry.title,
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softGreen,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: Text(
                                _categoryLabel(entry.category),
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(entry.body, style: textTheme.bodyMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${dateKey(entry.createdAt)} • $timeLabel',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          }
        }

        return AppPage(
          title: 'Notification history',
          subtitle: 'Reminders and milestone alerts logged on this device.',
          children: children,
        );
      },
    );
  }
}
