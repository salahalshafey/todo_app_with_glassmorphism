import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/router.dart';
import '../../../data/models/task_model.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/tasks_controller.dart';
import 'widgets/task_card.dart';
import 'widgets/empty_state.dart';
import 'widgets/add_edit_task_sheet.dart';
import 'widgets/filter_sort_bar.dart';
import 'widgets/search_bar.dart' as custom;

/// Main tasks screen
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskListState = ref.watch(taskListProvider);
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDark;

    return Container(
      decoration: BoxDecoration(gradient: context.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildAppBar(context, l10n),
        body: Column(
          children: [
            // Search bar (animated visibility)
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _isSearchVisible
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: custom.TaskSearchBar(
                        onChanged: (query) {
                          ref
                              .read(taskListProvider.notifier)
                              .setSearchQuery(query);
                        },
                        onClose: () {
                          setState(() => _isSearchVisible = false);
                          ref
                              .read(taskListProvider.notifier)
                              .setSearchQuery('');
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Filter and sort bar
            const FilterSortBar(),

            // Task list
            Expanded(
              child: taskListState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : taskListState.filteredTasks.isEmpty
                  ? EmptyStateWidget(
                      filter: taskListState.filter,
                      onAddTask: () => _showAddTaskSheet(context),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        ref.read(taskListProvider.notifier).loadTasks();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: taskListState.filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = taskListState.filteredTasks[index];
                          return AnimatedTaskCard(
                            key: ValueKey(task.id),
                            task: task,
                            index: index,
                            onTap: () =>
                                context.push(AppRoutes.taskDetailPath(task.id)),
                            onToggleComplete: () {
                              ref
                                  .read(taskListProvider.notifier)
                                  .toggleTaskCompletion(task.id);
                            },
                            onDelete: () {
                              _showDeleteConfirmation(context, task);
                            },
                            onEdit: () {
                              _showAddTaskSheet(context, task: task);
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
        floatingActionButton: ScaleTransition(
          scale: _fabAnimationController,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGradientStart.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () => _showAddTaskSheet(context),
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.add, size: 28),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return GlassAppBar(
      title: Text(
        l10n.appTitle,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => setState(() => _isSearchVisible = !_isSearchVisible),
          tooltip: l10n.search,
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => context.push(AppRoutes.notificationsManager),
          tooltip: l10n.notifications,
        ),
        IconButton(
          icon: const Icon(Icons.bar_chart_rounded),
          onPressed: () => context.push(AppRoutes.analytics),
          tooltip: l10n.analytics,
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push(AppRoutes.settings),
          tooltip: l10n.settings,
        ),
      ],
    );
  }

  void _showAddTaskSheet(BuildContext context, {Task? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditTaskSheet(task: task),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Task task) {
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
