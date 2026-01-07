import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/glassmorphism.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/router.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/controllers/tasks_controller.dart';

/// Time range for analytics
enum DateRangePreset { today, last7Days, last30Days, thisMonth, custom }

/// Analytics state
class AnalyticsState {
  final DateRangePreset preset;
  final DateTime startDate;
  final DateTime endDate;

  const AnalyticsState({
    this.preset = DateRangePreset.last7Days,
    required this.startDate,
    required this.endDate,
  });

  AnalyticsState copyWith({
    DateRangePreset? preset,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return AnalyticsState(
      preset: preset ?? this.preset,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

/// Provider for analytics state
final analyticsStateProvider = StateProvider<AnalyticsState>((ref) {
  final now = DateTime.now();
  return AnalyticsState(
    startDate: now.subtract(const Duration(days: 7)),
    endDate: now,
  );
});

/// Analytics screen with dashboard and charts
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final analyticsState = ref.watch(analyticsStateProvider);
    final taskListState = ref.watch(taskListProvider);
    final allTasks = taskListState.tasks;

    // Calculate metrics for the date range
    final tasksInRange = allTasks.where((t) {
      return t.createdAt.isAfter(analyticsState.startDate) &&
          t.createdAt.isBefore(
            analyticsState.endDate.add(const Duration(days: 1)),
          );
    }).toList();

    final completedInRange = allTasks.where((t) {
      if (t.completedAt == null) return false;
      return t.completedAt!.isAfter(analyticsState.startDate) &&
          t.completedAt!.isBefore(
            analyticsState.endDate.add(const Duration(days: 1)),
          );
    }).toList();

    final overdueCount = allTasks.where((t) => t.isOverdue).length;
    final completionRate = tasksInRange.isEmpty
        ? 0.0
        : (completedInRange.length / tasksInRange.length) * 100;

    // Average completion time
    double avgCompletionHours = 0;
    if (completedInRange.isNotEmpty) {
      final totalHours = completedInRange
          .map((t) => t.hoursOpen)
          .reduce((a, b) => a + b);
      avgCompletionHours = totalHours / completedInRange.length;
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
            l10n.analyticsReports,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => context.push(AppRoutes.activityLog),
              tooltip: l10n.activityLog,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date range selector
              _DateRangeSelector(
                state: analyticsState,
                onChanged: (newState) {
                  ref.read(analyticsStateProvider.notifier).state = newState;
                },
              ),

              const SizedBox(height: 24),

              // Summary cards
              Text('Summary', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _MetricCard(
                    icon: Icons.task_alt,
                    label: l10n.totalTasks,
                    value: tasksInRange.length.toString(),
                    color: AppColors.primaryGradientStart,
                  ),
                  _MetricCard(
                    icon: Icons.check_circle,
                    label: l10n.tasksCompleted,
                    value: completedInRange.length.toString(),
                    color: AppColors.completed,
                  ),
                  _MetricCard(
                    icon: Icons.percent,
                    label: l10n.completionRate,
                    value: '${completionRate.toStringAsFixed(0)}%',
                    color: AppColors.secondaryGradientStart,
                  ),
                  _MetricCard(
                    icon: Icons.warning_amber,
                    label: l10n.overdueTasks,
                    value: overdueCount.toString(),
                    color: AppColors.overdue,
                  ),
                ],
              ),

              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.timer, color: AppColors.primaryGradientEnd),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.avgCompletionTime,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            avgCompletionHours < 24
                                ? '${avgCompletionHours.toStringAsFixed(1)} ${l10n.hours}'
                                : '${(avgCompletionHours / 24).toStringAsFixed(1)} ${l10n.days}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGradientEnd,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Tasks by Status chart
              Text(
                l10n.tasksByStatus,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _StatusPieChart(
                completed: completedInRange.length,
                pending: tasksInRange.length - completedInRange.length,
                l10n: l10n,
              ),

              const SizedBox(height: 24),

              // Tasks by Priority chart
              Text(
                l10n.tasksByPriority,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _PriorityBarChart(tasks: tasksInRange, l10n: l10n),

              const SizedBox(height: 24),

              // Tasks by Category
              Text(
                l10n.tasksByCategory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _CategoryChart(tasks: tasksInRange, l10n: l10n),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateRangeSelector extends StatelessWidget {
  final AnalyticsState state;
  final ValueChanged<AnalyticsState> onChanged;

  const _DateRangeSelector({required this.state, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GlassContainer(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _PresetChip(
              label: l10n.today,
              isSelected: state.preset == DateRangePreset.today,
              onTap: () {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                onChanged(
                  AnalyticsState(
                    preset: DateRangePreset.today,
                    startDate: today,
                    endDate: today.add(const Duration(days: 1)),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            _PresetChip(
              label: l10n.last7Days,
              isSelected: state.preset == DateRangePreset.last7Days,
              onTap: () {
                final now = DateTime.now();
                onChanged(
                  AnalyticsState(
                    preset: DateRangePreset.last7Days,
                    startDate: now.subtract(const Duration(days: 7)),
                    endDate: now,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            _PresetChip(
              label: l10n.last30Days,
              isSelected: state.preset == DateRangePreset.last30Days,
              onTap: () {
                final now = DateTime.now();
                onChanged(
                  AnalyticsState(
                    preset: DateRangePreset.last30Days,
                    startDate: now.subtract(const Duration(days: 30)),
                    endDate: now,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            _PresetChip(
              label: l10n.thisMonth,
              isSelected: state.preset == DateRangePreset.thisMonth,
              onTap: () {
                final now = DateTime.now();
                final firstDay = DateTime(now.year, now.month, 1);
                onChanged(
                  AnalyticsState(
                    preset: DateRangePreset.thisMonth,
                    startDate: firstDay,
                    endDate: now,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: isSelected ? AppGradients.primary : null,
        color: isSelected ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : context.textSecondaryColor.withOpacity(0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : context.textColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPieChart extends StatelessWidget {
  final int completed;
  final int pending;
  final AppLocalizations l10n;

  const _StatusPieChart({
    required this.completed,
    required this.pending,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final total = completed + pending;

    if (total == 0) {
      return GlassContainer(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No data available',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: completed.toDouble(),
                    color: AppColors.completed,
                    title: '',
                    radius: 25,
                  ),
                  PieChartSectionData(
                    value: pending.toDouble(),
                    color: AppColors.pending,
                    title: '',
                    radius: 25,
                  ),
                ],
                centerSpaceRadius: 30,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                  color: AppColors.completed,
                  label: l10n.completed,
                  value: completed.toString(),
                ),
                const SizedBox(height: 12),
                _LegendItem(
                  color: AppColors.pending,
                  label: l10n.pending,
                  value: pending.toString(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityBarChart extends StatelessWidget {
  final List<Task> tasks;
  final AppLocalizations l10n;

  const _PriorityBarChart({required this.tasks, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final high = tasks.where((t) => t.priority == Priority.high).length;
    final medium = tasks.where((t) => t.priority == Priority.medium).length;
    final low = tasks.where((t) => t.priority == Priority.low).length;
    final maxValue = [high, medium, low].reduce((a, b) => a > b ? a : b);

    if (tasks.isEmpty) {
      return GlassContainer(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No data available',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _PriorityBar(
            label: l10n.priorityHigh,
            value: high,
            maxValue: maxValue == 0 ? 1 : maxValue,
            color: AppColors.priorityHigh,
          ),
          const SizedBox(height: 12),
          _PriorityBar(
            label: l10n.priorityMedium,
            value: medium,
            maxValue: maxValue == 0 ? 1 : maxValue,
            color: AppColors.priorityMedium,
          ),
          const SizedBox(height: 12),
          _PriorityBar(
            label: l10n.priorityLow,
            value: low,
            maxValue: maxValue == 0 ? 1 : maxValue,
            color: AppColors.priorityLow,
          ),
        ],
      ),
    );
  }
}

class _PriorityBar extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final Color color;

  const _PriorityBar({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 24,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                height: 24,
                width:
                    (value / maxValue) *
                    (MediaQuery.of(context).size.width - 180),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value.toString(),
            textAlign: TextAlign.end,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _CategoryChart extends StatelessWidget {
  final List<Task> tasks;
  final AppLocalizations l10n;

  const _CategoryChart({required this.tasks, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final categoryCount = <TaskCategory, int>{};
    for (final category in TaskCategory.values) {
      categoryCount[category] = tasks
          .where((t) => t.category == category)
          .length;
    }

    if (tasks.isEmpty) {
      return GlassContainer(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No data available',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: TaskCategory.values.map((category) {
          final count = categoryCount[category] ?? 0;
          if (count == 0) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryGradientStart.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryGradientStart.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getCategoryIcon(category),
                  size: 16,
                  color: AppColors.primaryGradientStart,
                ),
                const SizedBox(width: 8),
                Text(
                  _getCategoryLabel(category),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGradientStart,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _getCategoryIcon(TaskCategory category) {
    switch (category) {
      case TaskCategory.personal:
        return Icons.person;
      case TaskCategory.work:
        return Icons.work;
      case TaskCategory.shopping:
        return Icons.shopping_cart;
      case TaskCategory.health:
        return Icons.favorite;
      case TaskCategory.other:
        return Icons.category;
    }
  }

  String _getCategoryLabel(TaskCategory category) {
    switch (category) {
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.shopping:
        return 'Shopping';
      case TaskCategory.health:
        return 'Health';
      case TaskCategory.other:
        return 'Other';
    }
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
