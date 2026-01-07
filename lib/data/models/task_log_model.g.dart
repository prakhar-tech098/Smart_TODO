// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskLogModelAdapter extends TypeAdapter<TaskLogModel> {
  @override
  final int typeId = 2;

  @override
  TaskLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskLogModel(
      taskId: fields[0] as String,
      date: fields[1] as DateTime,
      isDone: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TaskLogModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.taskId)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.isDone);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
