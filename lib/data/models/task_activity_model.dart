import 'package:hive/hive.dart';

part 'task_activity_model.g.dart';

/// Types of task activities
@HiveType(typeId: 4)
enum ActivityType {
  @HiveField(0)
  created,

  @HiveField(1)
  completed,

  @HiveField(2)
  uncompleted,

  @HiveField(3)
  updated,

  @HiveField(4)
  deleted,

  @HiveField(5)
  reminderSet,

  @HiveField(6)
  reminderSent,

  @HiveField(7)
  reminderSnoozed,

  @HiveField(8)
  reminderCancelled,
}

/// Task activity log entry
@HiveType(typeId: 5)
class TaskActivity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String taskId;

  @HiveField(2)
  final String taskTitle;

  @HiveField(3)
  final ActivityType type;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String? details;

  const TaskActivity({
    required this.id,
    required this.taskId,
    required this.taskTitle,
    required this.type,
    required this.timestamp,
    this.details,
  });

  TaskActivity copyWith({
    String? id,
    String? taskId,
    String? taskTitle,
    ActivityType? type,
    DateTime? timestamp,
    String? details,
  }) {
    return TaskActivity(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      taskTitle: taskTitle ?? this.taskTitle,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskActivity &&
        other.id == id &&
        other.taskId == taskId &&
        other.taskTitle == taskTitle &&
        other.type == type &&
        other.timestamp == timestamp &&
        other.details == details;
  }

  @override
  int get hashCode {
    return Object.hash(id, taskId, taskTitle, type, timestamp, details);
  }

  @override
  String toString() {
    return 'TaskActivity(id: $id, taskId: $taskId, type: $type)';
  }
}
