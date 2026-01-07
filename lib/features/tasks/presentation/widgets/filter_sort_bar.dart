import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../core/theme/glassmorphism.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/task_model.dart';
import '../../controllers/tasks_controller.dart';

/// Filter and sort bar for task list
class FilterSortBar extends ConsumerWidget {
  const FilterSortBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskListState = ref.watch(taskListProvider);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Filter chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: l10n.allTasks,
                    isSelected: taskListState.filter == TaskFilter.all,
                    onTap: () => ref
                        .read(taskListProvider.notifier)
                        .setFilter(TaskFilter.all),
                    count: taskListState.tasks.length,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: l10n.activeTasks,
                    isSelected: taskListState.filter == TaskFilter.active,
                    onTap: () => ref
                        .read(taskListProvider.notifier)
                        .setFilter(TaskFilter.active),
                    count: taskListState.activeCount,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: l10n.completedTasks,
                    isSelected: taskListState.filter == TaskFilter.completed,
                    onTap: () => ref
                        .read(taskListProvider.notifier)
                        .setFilter(TaskFilter.completed),
                    count: taskListState.completedCount,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Sort button
          GlassButton(
            onPressed: () => _showSortOptions(context, ref),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  taskListState.sortAscending
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  size: 16,
                  color: context.textColor,
                ),
                const SizedBox(width: 4),
                Icon(Icons.sort, size: 18, color: context.textColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final taskListState = ref.read(taskListProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        borderRadius: 24,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.sortBy, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _SortOption(
              label: l10n.sortByCreatedDate,
              icon: Icons.calendar_today,
              isSelected: taskListState.sort == TaskSort.createdDate,
              onTap: () {
                ref
                    .read(taskListProvider.notifier)
                    .setSort(TaskSort.createdDate);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: l10n.sortByDueDate,
              icon: Icons.schedule,
              isSelected: taskListState.sort == TaskSort.dueDate,
              onTap: () {
                ref.read(taskListProvider.notifier).setSort(TaskSort.dueDate);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: l10n.sortByPriority,
              icon: Icons.flag,
              isSelected: taskListState.sort == TaskSort.priority,
              onTap: () {
                ref.read(taskListProvider.notifier).setSort(TaskSort.priority);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: l10n.sortByTitle,
              icon: Icons.sort_by_alpha,
              isSelected: taskListState.sort == TaskSort.title,
              onTap: () {
                ref.read(taskListProvider.notifier).setSort(TaskSort.title);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
            // Toggle ascending/descending
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    onPressed: () {
                      ref.read(taskListProvider.notifier).toggleSortDirection();
                      Navigator.pop(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          taskListState.sortAscending
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          size: 18,
                          color: context.textColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          taskListState.sortAscending
                              ? 'Descending'
                              : 'Ascending',
                          style: TextStyle(color: context.textColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int count;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: isSelected ? AppGradients.primary : null,
        color: isSelected ? null : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : Colors.white.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : context.textColor,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.2)
                          : AppColors.primaryGradientStart.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppColors.primaryGradientStart,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? AppColors.primaryGradientStart
            : context.textSecondaryColor,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? AppColors.primaryGradientStart
              : context.textColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primaryGradientStart)
          : null,
      onTap: onTap,
    );
  }
}
