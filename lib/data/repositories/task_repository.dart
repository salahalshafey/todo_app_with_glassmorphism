import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../models/task_activity_model.dart';

/// Provider for task repository
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

/// Repository for managing tasks and activities
class TaskRepository {
  static const String _tasksBoxName = 'tasks';
  static const String _activitiesBoxName = 'activities';

  final Uuid _uuid = const Uuid();

  Box<Task>? _tasksBox;
  Box<TaskActivity>? _activitiesBox;

  /// Initialize the repository (open Hive boxes)
  Future<void> init() async {
    _tasksBox = await Hive.openBox<Task>(_tasksBoxName);
    _activitiesBox = await Hive.openBox<TaskActivity>(_activitiesBoxName);
  }

  /// Get all tasks
  List<Task> getAllTasks() {
    return _tasksBox?.values.toList() ?? [];
  }

  /// Get task by ID
  Task? getTaskById(String id) {
    return _tasksBox?.get(id);
  }

  /// Get tasks filtered by completion status
  List<Task> getTasksByStatus({bool? isCompleted}) {
    final tasks = getAllTasks();
    if (isCompleted == null) return tasks;
    return tasks.where((task) => task.isCompleted == isCompleted).toList();
  }

  /// Get tasks filtered by category
  List<Task> getTasksByCategory(TaskCategory category) {
    return getAllTasks().where((task) => task.category == category).toList();
  }

  /// Get tasks filtered by priority
  List<Task> getTasksByPriority(Priority priority) {
    return getAllTasks().where((task) => task.priority == priority).toList();
  }

  /// Get overdue tasks
  List<Task> getOverdueTasks() {
    return getAllTasks().where((task) => task.isOverdue).toList();
  }

  /// Search tasks by title and description
  List<Task> searchTasks(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllTasks().where((task) {
      return task.title.toLowerCase().contains(lowerQuery) ||
          (task.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Add a new task
  Future<Task> addTask({
    required String title,
    String? description,
    DateTime? dueDate,
    Priority priority = Priority.medium,
    TaskCategory category = TaskCategory.personal,
    NotificationConfig notification = const NotificationConfig(),
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      dueDate: dueDate,
      priority: priority,
      category: category,
      notification: notification,
    );

    await _tasksBox?.put(task.id, task);
    await _logActivity(task.id, task.title, ActivityType.created);

    return task;
  }

  /// Update an existing task
  Future<Task> updateTask(Task task) async {
    final updatedTask = task.copyWith(
      editCount: task.editCount + 1,
      lastEditedAt: DateTime.now(),
    );

    await _tasksBox?.put(updatedTask.id, updatedTask);
    await _logActivity(updatedTask.id, updatedTask.title, ActivityType.updated);

    return updatedTask;
  }

  /// Toggle task completion status
  Future<Task> toggleTaskCompletion(String taskId) async {
    final task = getTaskById(taskId);
    if (task == null) throw Exception('Task not found');

    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );

    await _tasksBox?.put(updatedTask.id, updatedTask);
    await _logActivity(
      updatedTask.id,
      updatedTask.title,
      updatedTask.isCompleted
          ? ActivityType.completed
          : ActivityType.uncompleted,
    );

    return updatedTask;
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    final task = getTaskById(taskId);
    if (task != null) {
      await _logActivity(task.id, task.title, ActivityType.deleted);
      await _tasksBox?.delete(taskId);
    }
  }

  /// Delete all completed tasks
  Future<int> deleteAllCompletedTasks() async {
    final completedTasks = getTasksByStatus(isCompleted: true);
    for (final task in completedTasks) {
      await deleteTask(task.id);
    }
    return completedTasks.length;
  }

  /// Update task notification config
  Future<Task> updateTaskNotification(
    String taskId,
    NotificationConfig notification,
  ) async {
    final task = getTaskById(taskId);
    if (task == null) throw Exception('Task not found');

    final updatedTask = task.copyWith(notification: notification);
    await _tasksBox?.put(updatedTask.id, updatedTask);

    if (notification.enabled) {
      await _logActivity(task.id, task.title, ActivityType.reminderSet);
    } else {
      await _logActivity(task.id, task.title, ActivityType.reminderCancelled);
    }

    return updatedTask;
  }

  /// Log an activity
  Future<void> _logActivity(
    String taskId,
    String taskTitle,
    ActivityType type, [
    String? details,
  ]) async {
    final activity = TaskActivity(
      id: _uuid.v4(),
      taskId: taskId,
      taskTitle: taskTitle,
      type: type,
      timestamp: DateTime.now(),
      details: details,
    );

    await _activitiesBox?.put(activity.id, activity);
  }

  /// Public method to log custom activities
  Future<void> logActivity(
    String taskId,
    String taskTitle,
    ActivityType type, [
    String? details,
  ]) async {
    await _logActivity(taskId, taskTitle, type, details);
  }

  /// Get all activities
  List<TaskActivity> getAllActivities() {
    return _activitiesBox?.values.toList() ?? [];
  }

  /// Get activities for a specific task
  List<TaskActivity> getActivitiesForTask(String taskId) {
    return getAllActivities().where((a) => a.taskId == taskId).toList();
  }

  /// Get activities in date range
  List<TaskActivity> getActivitiesInRange(DateTime start, DateTime end) {
    return getAllActivities().where((a) {
      return a.timestamp.isAfter(start) && a.timestamp.isBefore(end);
    }).toList();
  }

  /// Get activities by type
  List<TaskActivity> getActivitiesByType(ActivityType type) {
    return getAllActivities().where((a) => a.type == type).toList();
  }

  /// Get tasks in date range
  List<Task> getTasksInRange(DateTime start, DateTime end) {
    return getAllTasks().where((task) {
      return task.createdAt.isAfter(start) && task.createdAt.isBefore(end);
    }).toList();
  }

  /// Get completed tasks in date range
  List<Task> getCompletedTasksInRange(DateTime start, DateTime end) {
    return getAllTasks().where((task) {
      if (task.completedAt == null) return false;
      return task.completedAt!.isAfter(start) &&
          task.completedAt!.isBefore(end);
    }).toList();
  }

  /// Clear all data (for testing or reset)
  Future<void> clearAll() async {
    await _tasksBox?.clear();
    await _activitiesBox?.clear();
  }
}
