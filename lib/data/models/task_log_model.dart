import 'package:hive/hive.dart';

part 'task_log_model.g.dart';

@HiveType(typeId: 2) // ⚠️ Must be unique (TaskModel used 0)
class TaskLogModel extends HiveObject {
  @HiveField(0)
  String taskId;

  @HiveField(1)
  DateTime date; // only date, no time

  @HiveField(2)
  bool isDone; // true = done, false = skipped

  TaskLogModel({
    required this.taskId,
    required this.date,
    required this.isDone,
  });
}
