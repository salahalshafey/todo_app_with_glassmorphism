// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_activity_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ActivityTypeAdapter extends TypeAdapter<ActivityType> {
  @override
  final int typeId = 4;

  @override
  ActivityType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ActivityType.created;
      case 1:
        return ActivityType.completed;
      case 2:
        return ActivityType.uncompleted;
      case 3:
        return ActivityType.updated;
      case 4:
        return ActivityType.deleted;
      case 5:
        return ActivityType.reminderSet;
      case 6:
        return ActivityType.reminderSent;
      case 7:
        return ActivityType.reminderSnoozed;
      case 8:
        return ActivityType.reminderCancelled;
      default:
        return ActivityType.created;
    }
  }

  @override
  void write(BinaryWriter writer, ActivityType obj) {
    switch (obj) {
      case ActivityType.created:
        writer.writeByte(0);
        break;
      case ActivityType.completed:
        writer.writeByte(1);
        break;
      case ActivityType.uncompleted:
        writer.writeByte(2);
        break;
      case ActivityType.updated:
        writer.writeByte(3);
        break;
      case ActivityType.deleted:
        writer.writeByte(4);
        break;
      case ActivityType.reminderSet:
        writer.writeByte(5);
        break;
      case ActivityType.reminderSent:
        writer.writeByte(6);
        break;
      case ActivityType.reminderSnoozed:
        writer.writeByte(7);
        break;
      case ActivityType.reminderCancelled:
        writer.writeByte(8);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskActivityAdapter extends TypeAdapter<TaskActivity> {
  @override
  final int typeId = 5;

  @override
  TaskActivity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskActivity(
      id: fields[0] as String,
      taskId: fields[1] as String,
      taskTitle: fields[2] as String,
      type: fields[3] as ActivityType,
      timestamp: fields[4] as DateTime,
      details: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskActivity obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.taskId)
      ..writeByte(2)
      ..write(obj.taskTitle)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.details);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskActivityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
