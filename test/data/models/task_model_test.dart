import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app_with_glassmorphism/data/models/task_model.dart';

void main() {
  group('Task Model', () {
    test('creates task with required fields', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
      );

      expect(task.id, 'test-id');
      expect(task.title, 'Test Task');
      expect(task.isCompleted, false);
      expect(task.priority, Priority.medium);
      expect(task.category, TaskCategory.personal);
    });

    test('copyWith updates only specified fields', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
        priority: Priority.low,
      );

      final updatedTask = task.copyWith(
        title: 'Updated Title',
        priority: Priority.high,
      );

      expect(updatedTask.id, 'test-id');
      expect(updatedTask.title, 'Updated Title');
      expect(updatedTask.priority, Priority.high);
      expect(updatedTask.createdAt, task.createdAt);
    });

    test('isOverdue returns true when due date is past', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 1),
        dueDate: DateTime(2026, 1, 5),
      );

      expect(task.isOverdue, true);
    });

    test('isOverdue returns false when completed', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 1),
        dueDate: DateTime(2026, 1, 5),
        isCompleted: true,
        completedAt: DateTime(2026, 1, 4),
      );

      expect(task.isOverdue, false);
    });

    test('isOverdue returns false when no due date', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 1),
      );

      expect(task.isOverdue, false);
    });

    test('hoursOpen calculates correct duration', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
        completedAt: DateTime(2026, 1, 7, 12, 0),
        isCompleted: true,
      );

      expect(task.hoursOpen, 2.0);
    });

    test('daysOpen calculates correct duration', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 5, 10, 0),
        completedAt: DateTime(2026, 1, 7, 10, 0),
        isCompleted: true,
      );

      expect(task.daysOpen, 2.0);
    });

    test('equality works correctly', () {
      final task1 = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
      );

      final task2 = Task(
        id: 'test-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
      );

      final task3 = Task(
        id: 'different-id',
        title: 'Test Task',
        createdAt: DateTime(2026, 1, 7, 10, 0),
      );

      expect(task1, equals(task2));
      expect(task1, isNot(equals(task3)));
    });
  });

  group('NotificationConfig', () {
    test('creates with default values', () {
      const config = NotificationConfig();

      expect(config.enabled, false);
      expect(config.reminderTime, null);
      expect(config.reminderMinutesBefore, null);
      expect(config.snoozeCount, 0);
    });

    test('copyWith updates only specified fields', () {
      const config = NotificationConfig(
        enabled: true,
        reminderMinutesBefore: 30,
      );

      final updated = config.copyWith(snoozeCount: 2);

      expect(updated.enabled, true);
      expect(updated.reminderMinutesBefore, 30);
      expect(updated.snoozeCount, 2);
    });
  });

  group('Priority', () {
    test('has correct values', () {
      expect(Priority.values.length, 3);
      expect(Priority.low.index, 0);
      expect(Priority.medium.index, 1);
      expect(Priority.high.index, 2);
    });
  });

  group('TaskCategory', () {
    test('has correct values', () {
      expect(TaskCategory.values.length, 5);
      expect(TaskCategory.personal.index, 0);
      expect(TaskCategory.work.index, 1);
      expect(TaskCategory.shopping.index, 2);
      expect(TaskCategory.health.index, 3);
      expect(TaskCategory.other.index, 4);
    });
  });
}
