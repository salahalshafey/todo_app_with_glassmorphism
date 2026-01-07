import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_activity_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Activity log screen showing task history
class ActivityLogScreen extends ConsumerWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final taskRepo = ref.read(taskRepositoryProvider);
    final activities = taskRepo.getAllActivities();

    // Sort by newest first
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Container(
      decoration: BoxDecoration(gradient: context.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: Text(
            l10n.activityLog,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        body: activities.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 64,
                      color: context.textSecondaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.noActivity,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  final showDateHeader =
                      index == 0 ||
                      !_isSameDay(
                        activities[index - 1].timestamp,
                        activity.timestamp,
                      );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showDateHeader) ...[
                        if (index > 0) const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _formatDateHeader(activity.timestamp, l10n),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primaryGradientStart,
                                ),
                          ),
                        ),
                      ],
                      _ActivityCard(activity: activity, l10n: l10n),
                    ],
                  );
                },
              ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDateHeader(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return l10n.today;
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _ActivityCard extends StatelessWidget {
  final TaskActivity activity;
  final AppLocalizations l10n;

  const _ActivityCard({required this.activity, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _getActivityIcon(activity.type),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.taskTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getActivityColor(
                            activity.type,
                          ).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getActivityLabel(activity.type),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getActivityColor(activity.type),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(activity.timestamp),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (activity.details != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      activity.details!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getActivityIcon(ActivityType type) {
    IconData icon;
    Color color = _getActivityColor(type);

    switch (type) {
      case ActivityType.created:
        icon = Icons.add_circle;
        break;
      case ActivityType.completed:
        icon = Icons.check_circle;
        break;
      case ActivityType.uncompleted:
        icon = Icons.refresh;
        break;
      case ActivityType.updated:
        icon = Icons.edit;
        break;
      case ActivityType.deleted:
        icon = Icons.delete;
        break;
      case ActivityType.reminderSet:
        icon = Icons.notifications_active;
        break;
      case ActivityType.reminderSent:
        icon = Icons.notification_important;
        break;
      case ActivityType.reminderSnoozed:
        icon = Icons.snooze;
        break;
      case ActivityType.reminderCancelled:
        icon = Icons.notifications_off;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.created:
        return AppColors.primaryGradientStart;
      case ActivityType.completed:
        return AppColors.completed;
      case ActivityType.uncompleted:
        return AppColors.pending;
      case ActivityType.updated:
        return AppColors.primaryGradientEnd;
      case ActivityType.deleted:
        return AppColors.priorityHigh;
      case ActivityType.reminderSet:
      case ActivityType.reminderSent:
        return AppColors.accentSecondary;
      case ActivityType.reminderSnoozed:
        return AppColors.priorityMedium;
      case ActivityType.reminderCancelled:
        return AppColors.priorityLow;
    }
  }

  String _getActivityLabel(ActivityType type) {
    switch (type) {
      case ActivityType.created:
        return l10n.taskCreated;
      case ActivityType.completed:
        return l10n.taskCompleted;
      case ActivityType.uncompleted:
        return l10n.uncomplete;
      case ActivityType.updated:
        return l10n.taskUpdated;
      case ActivityType.deleted:
        return l10n.taskDeleted;
      case ActivityType.reminderSet:
        return l10n.notificationScheduled;
      case ActivityType.reminderSent:
        return 'Reminder sent';
      case ActivityType.reminderSnoozed:
        return l10n.notificationSnoozed;
      case ActivityType.reminderCancelled:
        return l10n.notificationCancelled;
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
