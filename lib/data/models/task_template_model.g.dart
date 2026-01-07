// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_template_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskTemplateModelAdapter extends TypeAdapter<TaskTemplateModel> {
  @override
  final int typeId = 0;

  @override
  TaskTemplateModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskTemplateModel(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as String,
      startTime: fields[3] as String,
      endTime: fields[4] as String,
      orderIndex: fields[6] as int,
      hasAlarm: fields[5] as bool,
      isActive: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TaskTemplateModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.hasAlarm)
      ..writeByte(6)
      ..write(obj.orderIndex)
      ..writeByte(7)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskTemplateModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
