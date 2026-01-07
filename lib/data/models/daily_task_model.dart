import 'package:hive/hive.dart';

part 'daily_task_model.g.dart';

@HiveType(typeId: 1)
class DailyTaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String templateId;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String title;

  @HiveField(4)
  String startTime; // "HH:mm"

  @HiveField(5)
  String endTime; // "HH:mm"

  @HiveField(6)
  bool isEdited;

  @HiveField(7)
  bool hasAlarm;


  DailyTaskModel({
    required this.id,
    required this.templateId,
    required this.date,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.isEdited = false,
    this.hasAlarm = false,

  });
}
