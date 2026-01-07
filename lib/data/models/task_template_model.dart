import 'package:hive/hive.dart';

part 'task_template_model.g.dart';

@HiveType(typeId: 0)
class TaskTemplateModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String category;

  @HiveField(3)
  String startTime; // "HH:mm"

  @HiveField(4)
  String endTime; // "HH:mm"

  @HiveField(5)
  bool hasAlarm;

  @HiveField(6)
  int orderIndex;

  @HiveField(7)
  bool isActive;

  TaskTemplateModel({
    required this.id,
    required this.title,
    required this.category,
    required this.startTime,
    required this.endTime,
    required this.orderIndex,
    this.hasAlarm = false,
    this.isActive = true,
  });
}
