import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../core/theme/glassmorphism.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/task_model.dart';
import '../../controllers/tasks_controller.dart';

/// Animated task card with swipe actions
class AnimatedTaskCard extends StatefulWidget {
  final Task task;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const AnimatedTaskCard({
    super.key,
    required this.task,
    required this.index,
    required this.onTap,
    required this.onToggleComplete,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<AnimatedTaskCard> createState() => _AnimatedTaskCardState();
}

class _AnimatedTaskCardState extends State<AnimatedTaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Staggered animation delay based on index
    Future.delayed(Duration(milliseconds: 50 * widget.index), () {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Dismissible(
          key: Key(widget.task.id),
          direction: DismissDirection.horizontal,
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              widget.onToggleComplete();
              return false;
            } else {
              return true;
            }
          },
          onDismissed: (direction) {
            if (direction == DismissDirection.endToStart) {
              widget.onDelete();
            }
          },
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: AppColors.completed.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerLeft,
            child: Icon(
              widget.task.isCompleted
                  ? Icons.refresh_rounded
                  : Icons.check_circle_rounded,
              color: AppColors.completed,
              size: 28,
            ),
          ),
          secondaryBackground: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: AppColors.priorityHigh.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerRight,
            child: const Icon(
              Icons.delete_rounded,
              color: AppColors.priorityHigh,
              size: 28,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: TaskCard(
              task: widget.task,
              onTap: widget.onTap,
              onToggleComplete: widget.onToggleComplete,
              onEdit: widget.onEdit,
            ),
          ),
        ),
      ),
    );
  }
}

/// Task card widget with glassmorphism
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final l10n = AppLocalizations.of(context)!;

    return GlassContainer(
      opacity: task.isCompleted ? 0.05 : 0.15,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Checkbox
                GestureDetector(
                  onTap: onToggleComplete,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 28,
                    height: 28,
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
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),

                const SizedBox(width: 16),

                // Task content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted
                                  ? context.textSecondaryColor
                                  : context.textColor,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      if (task.description != null &&
                          task.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      const SizedBox(height: 8),

                      // Tags row
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          // Priority chip
                          _buildChip(
                            context,
                            _getPriorityLabel(task.priority, l10n),
                            _getPriorityColor(task.priority),
                          ),

                          // Category chip
                          _buildChip(
                            context,
                            _getCategoryLabel(task.category, l10n),
                            AppColors.primaryGradientStart.withOpacity(0.7),
                          ),

                          // Due date
                          if (task.dueDate != null)
                            _buildChip(
                              context,
                              _formatDueDate(task.dueDate!, l10n),
                              task.isOverdue
                                  ? AppColors.overdue
                                  : AppColors.pending,
                              icon: Icons.schedule,
                            ),

                          // Notification indicator
                          if (task.notification.enabled)
                            _buildChip(
                              context,
                              '',
                              AppColors.accentSecondary,
                              icon: Icons.notifications_active,
                              iconOnly: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                  color: context.textSecondaryColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(
    BuildContext context,
    String label,
    Color color, {
    IconData? icon,
    bool iconOnly = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: iconOnly ? 6 : 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 12, color: color),
          if (icon != null && !iconOnly) const SizedBox(width: 4),
          if (!iconOnly)
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
        ],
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

  String _formatDueDate(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return '${l10n.today} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (taskDate == tomorrow) {
      return 'Tomorrow ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
