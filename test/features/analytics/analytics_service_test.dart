import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app_with_glassmorphism/data/models/task_model.dart';

void main() {
  group('Analytics Calculations', () {
    // Sample tasks for testing
    List<Task> createSampleTasks() {
      final now = DateTime(2026, 1, 7, 12, 0);
      return [
        // Completed task (high priority, took 2 hours)
        Task(
          id: '1',
          title: 'Task 1',
          createdAt: now.subtract(const Duration(hours: 2)),
          completedAt: now,
          isCompleted: true,
          priority: Priority.high,
          category: TaskCategory.work,
        ),
        // Completed task (medium priority, took 1 day)
        Task(
          id: '2',
          title: 'Task 2',
          createdAt: now.subtract(const Duration(days: 1)),
          completedAt: now,
          isCompleted: true,
          priority: Priority.medium,
          category: TaskCategory.personal,
        ),
        // Pending task (low priority)
        Task(
          id: '3',
          title: 'Task 3',
          createdAt: now.subtract(const Duration(hours: 5)),
          priority: Priority.low,
          category: TaskCategory.shopping,
        ),
        // Overdue task
        Task(
          id: '4',
          title: 'Task 4',
          createdAt: now.subtract(const Duration(days: 2)),
          dueDate: now.subtract(const Duration(days: 1)),
          priority: Priority.high,
          category: TaskCategory.work,
        ),
      ];
    }

    test('calculates completion rate correctly', () {
      final tasks = createSampleTasks();
      final completed = tasks.where((t) => t.isCompleted).length;
      final total = tasks.length;
      final rate = (completed / total) * 100;

      expect(rate, 50.0);
    });

    test('counts overdue tasks correctly', () {
      final tasks = createSampleTasks();
      final overdueCount = tasks.where((t) => t.isOverdue).length;

      expect(overdueCount, 1);
    });

    test('calculates average completion time correctly', () {
      final tasks = createSampleTasks();
      final completedTasks = tasks.where((t) => t.isCompleted).toList();

      expect(completedTasks.length, 2);

      final totalHours = completedTasks
          .map((t) => t.hoursOpen)
          .reduce((a, b) => a + b);
      final avgHours = totalHours / completedTasks.length;

      // Task 1: 2 hours, Task 2: 24 hours => avg = 13 hours
      expect(avgHours, 13.0);
    });

    test('groups tasks by priority correctly', () {
      final tasks = createSampleTasks();

      final highPriority = tasks
          .where((t) => t.priority == Priority.high)
          .length;
      final mediumPriority = tasks
          .where((t) => t.priority == Priority.medium)
          .length;
      final lowPriority = tasks.where((t) => t.priority == Priority.low).length;

      expect(highPriority, 2);
      expect(mediumPriority, 1);
      expect(lowPriority, 1);
    });

    test('groups tasks by category correctly', () {
      final tasks = createSampleTasks();

      final workTasks = tasks
          .where((t) => t.category == TaskCategory.work)
          .length;
      final personalTasks = tasks
          .where((t) => t.category == TaskCategory.personal)
          .length;
      final shoppingTasks = tasks
          .where((t) => t.category == TaskCategory.shopping)
          .length;

      expect(workTasks, 2);
      expect(personalTasks, 1);
      expect(shoppingTasks, 1);
    });

    test('filters tasks by status correctly', () {
      final tasks = createSampleTasks();

      final completedTasks = tasks.where((t) => t.isCompleted).length;
      final pendingTasks = tasks.where((t) => !t.isCompleted).length;

      expect(completedTasks, 2);
      expect(pendingTasks, 2);
    });

    test('filters tasks by date range correctly', () {
      final now = DateTime(2026, 1, 7, 12, 0);
      final tasks = createSampleTasks();

      // Tasks created in last 6 hours
      final startDate = now.subtract(const Duration(hours: 6));
      final recentTasks = tasks
          .where(
            (t) =>
                t.createdAt.isAfter(startDate) &&
                t.createdAt.isBefore(now.add(const Duration(days: 1))),
          )
          .length;

      expect(recentTasks, 2); // Task 1 (2h ago) and Task 3 (5h ago)
    });

    test('handles empty task list', () {
      final tasks = <Task>[];

      final completionRate = tasks.isEmpty
          ? 0.0
          : (tasks.where((t) => t.isCompleted).length / tasks.length) * 100;
      final overdueCount = tasks.where((t) => t.isOverdue).length;

      expect(completionRate, 0.0);
      expect(overdueCount, 0);
    });
  });
}
