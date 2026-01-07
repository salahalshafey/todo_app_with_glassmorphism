import 'package:hive/hive.dart';

part 'task_model.g.dart';

/// Task priority levels
@HiveType(typeId: 0)
enum Priority {
  @HiveField(0)
  low,

  @HiveField(1)
  medium,

  @HiveField(2)
  high,
}

/// Task categories
@HiveType(typeId: 1)
enum TaskCategory {
  @HiveField(0)
  personal,

  @HiveField(1)
  work,

  @HiveField(2)
  shopping,

  @HiveField(3)
  health,

  @HiveField(4)
  other,
}

/// Notification configuration for a task
@HiveType(typeId: 2)
class NotificationConfig {
  @HiveField(0)
  final bool enabled;

  @HiveField(1)
  final DateTime? reminderTime;

  @HiveField(2)
  final int? reminderMinutesBefore;

  @HiveField(3)
  final DateTime? snoozedUntil;

  @HiveField(4)
  final int snoozeCount;

  const NotificationConfig({
    this.enabled = false,
    this.reminderTime,
    this.reminderMinutesBefore,
    this.snoozedUntil,
    this.snoozeCount = 0,
  });

  NotificationConfig copyWith({
    bool? enabled,
    DateTime? reminderTime,
    int? reminderMinutesBefore,
    DateTime? snoozedUntil,
    int? snoozeCount,
  }) {
    return NotificationConfig(
      enabled: enabled ?? this.enabled,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      snoozeCount: snoozeCount ?? this.snoozeCount,
    );
  }

  static const empty = NotificationConfig();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationConfig &&
        other.enabled == enabled &&
        other.reminderTime == reminderTime &&
        other.reminderMinutesBefore == reminderMinutesBefore &&
        other.snoozedUntil == snoozedUntil &&
        other.snoozeCount == snoozeCount;
  }

  @override
  int get hashCode {
    return Object.hash(
      enabled,
      reminderTime,
      reminderMinutesBefore,
      snoozedUntil,
      snoozeCount,
    );
  }
}

/// Task data model
@HiveType(typeId: 3)
class Task {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final DateTime? dueDate;

  @HiveField(5)
  final DateTime? completedAt;

  @HiveField(6)
  final Priority priority;

  @HiveField(7)
  final bool isCompleted;

  @HiveField(8)
  final TaskCategory category;

  @HiveField(9)
  final NotificationConfig notification;

  @HiveField(10)
  final int editCount;

  @HiveField(11)
  final DateTime? lastEditedAt;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.priority = Priority.medium,
    this.isCompleted = false,
    this.category = TaskCategory.personal,
    this.notification = const NotificationConfig(),
    this.editCount = 0,
    this.lastEditedAt,
  });

  /// Check if task is overdue
  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  /// Get time task has been open (in hours)
  double get hoursOpen {
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(createdAt).inMinutes / 60;
  }

  /// Get time task has been open (in days)
  double get daysOpen {
    return hoursOpen / 24;
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? completedAt,
    Priority? priority,
    bool? isCompleted,
    TaskCategory? category,
    NotificationConfig? notification,
    int? editCount,
    DateTime? lastEditedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      notification: notification ?? this.notification,
      editCount: editCount ?? this.editCount,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
    );
  }

  /// Create a copy with cleared optional fields
  Task copyWithClearedDueDate() {
    return Task(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt,
      dueDate: null,
      completedAt: completedAt,
      priority: priority,
      isCompleted: isCompleted,
      category: category,
      notification: notification,
      editCount: editCount,
      lastEditedAt: lastEditedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.createdAt == createdAt &&
        other.dueDate == dueDate &&
        other.completedAt == completedAt &&
        other.priority == priority &&
        other.isCompleted == isCompleted &&
        other.category == category &&
        other.notification == notification &&
        other.editCount == editCount &&
        other.lastEditedAt == lastEditedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      createdAt,
      dueDate,
      completedAt,
      priority,
      isCompleted,
      category,
      notification,
      editCount,
      lastEditedAt,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, isCompleted: $isCompleted, priority: $priority)';
  }
}
