import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/controllers/tasks_controller.dart';

/// Notifications Manager screen for global and per-task notification controls
class NotificationsManagerScreen extends ConsumerWidget {
  const NotificationsManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider);
    final taskListState = ref.watch(taskListProvider);
    final l10n = AppLocalizations.of(context)!;

    // Get tasks with notifications enabled
    final tasksWithNotifications = taskListState.tasks
        .where(
          (t) =>
              !t.isCompleted && (t.notification.enabled || t.dueDate != null),
        )
        .toList();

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
            l10n.notificationsManager,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Global controls
              Text(
                'Global Settings',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Master toggle
                    Row(
                      children: [
                        Icon(
                          prefs.notificationsEnabled
                              ? Icons.notifications_active
                              : Icons.notifications_off,
                          color: prefs.notificationsEnabled
                              ? AppColors.primaryGradientStart
                              : context.textSecondaryColor,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.enableNotifications,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'Receive reminders for your tasks',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: prefs.notificationsEnabled,
                          onChanged: (value) {
                            ref
                                .read(userPreferencesProvider.notifier)
                                .setNotificationsEnabled(value);
                          },
                          activeThumbColor: AppColors.primaryGradientStart,
                        ),
                      ],
                    ),

                    const Divider(height: 24),

                    // Mute controls
                    Row(
                      children: [
                        Icon(
                          prefs.isCurrentlyMuted
                              ? Icons.notifications_off
                              : Icons.notifications_paused,
                          color: prefs.isCurrentlyMuted
                              ? AppColors.priorityMedium
                              : context.textSecondaryColor,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.muteNotifications,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (prefs.isCurrentlyMuted &&
                                  prefs.muteUntil != null)
                                Text(
                                  'Until ${_formatDateTime(prefs.muteUntil!)}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.priorityMedium,
                                      ),
                                ),
                            ],
                          ),
                        ),
                        if (prefs.isCurrentlyMuted)
                          GlassButton(
                            onPressed: () {
                              ref
                                  .read(userPreferencesProvider.notifier)
                                  .unmuteNotifications();
                            },
                            child: Text(l10n.unmute),
                          )
                        else
                          Row(
                            children: [
                              GlassButton(
                                onPressed: () {
                                  ref
                                      .read(userPreferencesProvider.notifier)
                                      .muteNotifications(
                                        duration: const Duration(hours: 1),
                                      );
                                },
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Text(
                                  l10n.snooze1Hour,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Per-task notifications
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Task Reminders',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    '${tasksWithNotifications.where((t) => t.notification.enabled).length} active',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primaryGradientStart,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (tasksWithNotifications.isEmpty)
                GlassContainer(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none,
                          size: 48,
                          color: context.textSecondaryColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No tasks with reminders',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'Create tasks with due dates to set up reminders',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...tasksWithNotifications.map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TaskNotificationCard(task: task),
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _TaskNotificationCard extends ConsumerWidget {
  final Task task;

  const _TaskNotificationCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (task.dueDate != null)
                      Text(
                        'Due: ${_formatDateTime(task.dueDate!)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: task.isOverdue ? AppColors.overdue : null,
                        ),
                      ),
                  ],
                ),
              ),
              Switch(
                value: task.notification.enabled,
                onChanged: (value) {
                  ref
                      .read(taskListProvider.notifier)
                      .updateTaskNotification(
                        task.id,
                        task.notification.copyWith(enabled: value),
                      );
                },
                activeColor: AppColors.primaryGradientStart,
              ),
            ],
          ),

          if (task.notification.enabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                // Reminder time selection
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [10, 30, 60].map((minutes) {
                      final isSelected =
                          task.notification.reminderMinutesBefore == minutes;
                      return GlassButton(
                        onPressed: () {
                          ref
                              .read(taskListProvider.notifier)
                              .updateTaskNotification(
                                task.id,
                                task.notification.copyWith(
                                  reminderMinutesBefore: minutes,
                                ),
                              );
                        },
                        color: isSelected
                            ? AppColors.primaryGradientStart.withOpacity(0.2)
                            : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          minutes < 60 ? l10n.reminderBefore(minutes) : '1h',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Snooze button
                PopupMenuButton<Duration>(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSecondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.snooze,
                          size: 14,
                          color: AppColors.accentSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.snooze,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.accentSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onSelected: (duration) {
                    ref
                        .read(taskListProvider.notifier)
                        .snoozeTask(task.id, duration);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.notificationSnoozed)),
                    );
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: const Duration(minutes: 10),
                      child: Text(l10n.snooze10Min),
                    ),
                    PopupMenuItem(
                      value: const Duration(minutes: 30),
                      child: Text(l10n.snooze30Min),
                    ),
                    PopupMenuItem(
                      value: const Duration(hours: 1),
                      child: Text(l10n.snooze1Hour),
                    ),
                  ],
                ),
              ],
            ),

            if (task.notification.snoozeCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Snoozed ${task.notification.snoozeCount} time(s)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.accentSecondary,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
