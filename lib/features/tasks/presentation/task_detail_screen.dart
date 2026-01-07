import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/tasks_controller.dart';
import 'widgets/add_edit_task_sheet.dart';

/// Task detail screen with per-task insights and activity
class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(taskByIdProvider(taskId));
    final l10n = AppLocalizations.of(context)!;

    if (task == null) {
      return Scaffold(body: Center(child: Text(l10n.errorGeneric)));
    }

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
            l10n.taskDetails,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditSheet(context, task),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref, task),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Task header card
              GlassContainer(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Completion checkbox
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(taskListProvider.notifier)
                                .toggleTaskCompletion(task.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: task.isCompleted
                                  ? AppGradients.secondary
                                  : null,
                              border: task.isCompleted
                                  ? null
                                  : Border.all(
                                      color: _getPriorityColor(task.priority),
                                      width: 2,
                                    ),
                            ),
                            child: task.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            task.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                        ),
                      ],
                    ),
                    if (task.description != null &&
                        task.description!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        task.description!,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                    const SizedBox(height: 16),
                    // Tags
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChip(
                          context,
                          _getPriorityLabel(task.priority, l10n),
                          _getPriorityColor(task.priority),
                        ),
                        _buildChip(
                          context,
                          _getCategoryLabel(task.category, l10n),
                          AppColors.primaryGradientStart,
                        ),
                        if (task.isOverdue)
                          _buildChip(context, 'Overdue', AppColors.overdue),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Insights section
              Text(
                'Task Insights',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InsightRow(
                      icon: Icons.calendar_today,
                      label: l10n.createdAt,
                      value: _formatDateTime(task.createdAt),
                    ),
                    if (task.dueDate != null)
                      _InsightRow(
                        icon: Icons.schedule,
                        label: l10n.dueDate,
                        value: _formatDateTime(task.dueDate!),
                        valueColor: task.isOverdue ? AppColors.overdue : null,
                      ),
                    if (task.completedAt != null)
                      _InsightRow(
                        icon: Icons.check_circle,
                        label: l10n.completedAt,
                        value: _formatDateTime(task.completedAt!),
                        valueColor: AppColors.completed,
                      ),
                    _InsightRow(
                      icon: Icons.timer,
                      label: l10n.timeOpen,
                      value: _formatDuration(task),
                    ),
                    _InsightRow(
                      icon: Icons.edit,
                      label: l10n.editCount,
                      value: task.editCount.toString(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Notification status
              Text(
                l10n.notifications,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      task.notification.enabled
                          ? Icons.notifications_active
                          : Icons.notifications_off,
                      color: task.notification.enabled
                          ? AppColors.accentSecondary
                          : context.textSecondaryColor,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.notification.enabled
                                ? l10n.enableNotifications
                                : l10n.noReminder,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (task.notification.enabled &&
                              task.notification.reminderMinutesBefore != null)
                            Text(
                              l10n.reminderBefore(
                                task.notification.reminderMinutesBefore!,
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          if (task.notification.snoozeCount > 0)
                            Text(
                              'Snoozed ${task.notification.snoozeCount} time(s)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Activity log for this task
              _TaskActivitySection(taskId: taskId),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.high:
        return AppColors.priorityHigh;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.low:
        return AppColors.priorityLow;
    }
  }

  String _getPriorityLabel(Priority priority, AppLocalizations l10n) {
    switch (priority) {
      case Priority.high:
        return l10n.priorityHigh;
      case Priority.medium:
        return l10n.priorityMedium;
      case Priority.low:
        return l10n.priorityLow;
    }
  }

  String _getCategoryLabel(TaskCategory category, AppLocalizations l10n) {
    switch (category) {
      case TaskCategory.personal:
        return l10n.categoryPersonal;
      case TaskCategory.work:
        return l10n.categoryWork;
      case TaskCategory.shopping:
        return l10n.categoryShopping;
      case TaskCategory.health:
        return l10n.categoryHealth;
      case TaskCategory.other:
        return l10n.categoryOther;
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Task task) {
    final hours = task.hoursOpen;
    if (hours < 24) {
      return '${hours.toStringAsFixed(1)} hours';
    }
    return '${task.daysOpen.toStringAsFixed(1)} days';
  }

  void _showEditSheet(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditTaskSheet(task: task),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Task task) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmDelete),
        content: Text(l10n.confirmDeleteTask),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.no),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(taskListProvider.notifier).deleteTask(task.id);
              context.pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.taskDeletedSuccess)));
            },
            child: Text(l10n.yes),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InsightRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.textSecondaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskActivitySection extends ConsumerWidget {
  final String taskId;

  const _TaskActivitySection({required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final taskRepo = ref.read(taskRepositoryProvider);
    final activities = taskRepo.getActivitiesForTask(taskId);

    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.activityLog, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (activities.isEmpty)
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                l10n.noActivity,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: activities.take(10).map((activity) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      _getActivityIcon(activity.type),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getActivityLabel(activity.type, l10n),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              _formatDateTime(activity.timestamp),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _getActivityIcon(dynamic type) {
    IconData icon;
    Color color;

    switch (type.toString()) {
      case 'ActivityType.created':
        icon = Icons.add_circle;
        color = AppColors.primaryGradientStart;
        break;
      case 'ActivityType.completed':
        icon = Icons.check_circle;
        color = AppColors.completed;
        break;
      case 'ActivityType.uncompleted':
        icon = Icons.refresh;
        color = AppColors.pending;
        break;
      case 'ActivityType.updated':
        icon = Icons.edit;
        color = AppColors.primaryGradientEnd;
        break;
      case 'ActivityType.deleted':
        icon = Icons.delete;
        color = AppColors.priorityHigh;
        break;
      default:
        icon = Icons.notifications;
        color = AppColors.accentSecondary;
    }

    return Icon(icon, color: color, size: 20);
  }

  String _getActivityLabel(dynamic type, AppLocalizations l10n) {
    switch (type.toString()) {
      case 'ActivityType.created':
        return l10n.taskCreated;
      case 'ActivityType.completed':
        return l10n.taskCompleted;
      case 'ActivityType.uncompleted':
        return l10n.uncomplete;
      case 'ActivityType.updated':
        return l10n.taskUpdated;
      case 'ActivityType.deleted':
        return l10n.taskDeleted;
      default:
        return l10n.notifications;
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
