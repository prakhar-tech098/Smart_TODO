// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyTaskModelAdapter extends TypeAdapter<DailyTaskModel> {
  @override
  final int typeId = 1;

  @override
  DailyTaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyTaskModel(
      id: fields[0] as String,
      templateId: fields[1] as String,
      date: fields[2] as DateTime,
      title: fields[3] as String,
      startTime: fields[4] as String,
      endTime: fields[5] as String,
      isEdited: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, DailyTaskModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.templateId)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.startTime)
      ..writeByte(5)
      ..write(obj.endTime)
      ..writeByte(6)
      ..write(obj.isEdited);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyTaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
