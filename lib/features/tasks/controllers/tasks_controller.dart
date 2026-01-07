import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../core/services/notification_service.dart';

/// Filter options for task list
enum TaskFilter { all, active, completed }

/// Sort options for task list
enum TaskSort { createdDate, dueDate, priority, title }

/// Task list state
class TaskListState {
  final List<Task> tasks;
  final TaskFilter filter;
  final TaskSort sort;
  final bool sortAscending;
  final String searchQuery;
  final TaskCategory? categoryFilter;
  final bool isLoading;
  final String? error;

  const TaskListState({
    this.tasks = const [],
    this.filter = TaskFilter.all,
    this.sort = TaskSort.createdDate,
    this.sortAscending = false,
    this.searchQuery = '',
    this.categoryFilter,
    this.isLoading = false,
    this.error,
  });

  TaskListState copyWith({
    List<Task>? tasks,
    TaskFilter? filter,
    TaskSort? sort,
    bool? sortAscending,
    String? searchQuery,
    TaskCategory? categoryFilter,
    bool? isLoading,
    String? error,
  }) {
    return TaskListState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      sortAscending: sortAscending ?? this.sortAscending,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Get filtered and sorted tasks
  List<Task> get filteredTasks {
    List<Task> result = List.from(tasks);

    // Apply status filter
    switch (filter) {
      case TaskFilter.active:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case TaskFilter.all:
        break;
    }

    // Apply category filter
    if (categoryFilter != null) {
      result = result.where((t) => t.category == categoryFilter).toList();
    }

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((t) {
        return t.title.toLowerCase().contains(query) ||
            (t.description?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Apply sorting
    result.sort((a, b) {
      int comparison;
      switch (sort) {
        case TaskSort.createdDate:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case TaskSort.dueDate:
          final aDue = a.dueDate ?? DateTime(9999);
          final bDue = b.dueDate ?? DateTime(9999);
          comparison = aDue.compareTo(bDue);
          break;
        case TaskSort.priority:
          comparison = b.priority.index.compareTo(a.priority.index);
          break;
        case TaskSort.title:
          comparison = a.title.toLowerCase().compareTo(b.title.toLowerCase());
          break;
      }
      return sortAscending ? comparison : -comparison;
    });

    return result;
  }

  /// Get count of active tasks
  int get activeCount => tasks.where((t) => !t.isCompleted).length;

  /// Get count of completed tasks
  int get completedCount => tasks.where((t) => t.isCompleted).length;

  /// Get count of overdue tasks
  int get overdueCount => tasks.where((t) => t.isOverdue).length;
}

/// Provider for task list state
final taskListProvider = StateNotifierProvider<TaskListNotifier, TaskListState>(
  (ref) {
    final taskRepo = ref.watch(taskRepositoryProvider);
    final notificationService = ref.watch(notificationServiceProvider);
    return TaskListNotifier(taskRepo, notificationService);
  },
);

/// State notifier for task list
class TaskListNotifier extends StateNotifier<TaskListState> {
  final TaskRepository _taskRepo;
  final NotificationService _notificationService;

  TaskListNotifier(this._taskRepo, this._notificationService)
    : super(const TaskListState()) {
    loadTasks();
  }

  /// Load all tasks from repository
  void loadTasks() {
    state = state.copyWith(isLoading: true);
    try {
      final tasks = _taskRepo.getAllTasks();
      state = state.copyWith(tasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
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
    final task = await _taskRepo.addTask(
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      category: category,
      notification: notification,
    );

    // Schedule notification if enabled
    if (notification.enabled) {
      await _notificationService.scheduleTaskNotification(task);
    }

    loadTasks();
    return task;
  }

  /// Update an existing task
  Future<Task> updateTask(Task task) async {
    final updatedTask = await _taskRepo.updateTask(task);

    // Update notification
    await _notificationService.cancelTaskNotification(task.id);
    if (updatedTask.notification.enabled && !updatedTask.isCompleted) {
      await _notificationService.scheduleTaskNotification(updatedTask);
    }

    loadTasks();
    return updatedTask;
  }

  /// Toggle task completion
  Future<void> toggleTaskCompletion(String taskId) async {
    final updatedTask = await _taskRepo.toggleTaskCompletion(taskId);

    // Cancel notification if completed
    if (updatedTask.isCompleted) {
      await _notificationService.cancelTaskNotification(taskId);
    } else if (updatedTask.notification.enabled) {
      await _notificationService.scheduleTaskNotification(updatedTask);
    }

    loadTasks();
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    await _notificationService.cancelTaskNotification(taskId);
    await _taskRepo.deleteTask(taskId);
    loadTasks();
  }

  /// Delete all completed tasks
  Future<int> deleteAllCompleted() async {
    final completed = state.tasks.where((t) => t.isCompleted).toList();
    for (final task in completed) {
      await _notificationService.cancelTaskNotification(task.id);
    }
    final count = await _taskRepo.deleteAllCompletedTasks();
    loadTasks();
    return count;
  }

  /// Set filter
  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }

  /// Set sort
  void setSort(TaskSort sort, {bool? ascending}) {
    state = state.copyWith(
      sort: sort,
      sortAscending: ascending ?? state.sortAscending,
    );
  }

  /// Toggle sort direction
  void toggleSortDirection() {
    state = state.copyWith(sortAscending: !state.sortAscending);
  }

  /// Set search query
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Set category filter
  void setCategoryFilter(TaskCategory? category) {
    state = state.copyWith(categoryFilter: category);
  }

  /// Clear all filters
  void clearFilters() {
    state = state.copyWith(
      filter: TaskFilter.all,
      categoryFilter: null,
      searchQuery: '',
    );
  }

  /// Update task notification
  Future<void> updateTaskNotification(
    String taskId,
    NotificationConfig config,
  ) async {
    await _notificationService.cancelTaskNotification(taskId);
    final task = await _taskRepo.updateTaskNotification(taskId, config);

    if (config.enabled && !task.isCompleted) {
      await _notificationService.scheduleTaskNotification(task);
    }

    loadTasks();
  }

  /// Snooze task notification
  Future<void> snoozeTask(String taskId, Duration snoozeFor) async {
    await _notificationService.snoozeNotification(taskId, snoozeFor);
    loadTasks();
  }
}

/// Provider for a single task by ID
final taskByIdProvider = Provider.family<Task?, String>((ref, id) {
  final taskList = ref.watch(taskListProvider);
  try {
    return taskList.tasks.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
});
