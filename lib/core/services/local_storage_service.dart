import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/task_template_model.dart';
import '../../data/models/daily_task_model.dart';
import '../../data/models/task_log_model.dart';

class LocalStorageService {
  // 📦 Box names
  static const taskTemplateBoxName = 'task_templates';
  static const dailyTaskBoxName = 'daily_tasks';
  static const taskLogBoxName = 'task_logs';

  static late Box<TaskTemplateModel> taskTemplateBox;
  static late Box<DailyTaskModel> dailyTaskBox;
  static late Box<TaskLogModel> taskLogBox;
  static late Box settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    // 🔌 Register adapters
    Hive.registerAdapter(TaskTemplateModelAdapter());
    Hive.registerAdapter(DailyTaskModelAdapter());
    Hive.registerAdapter(TaskLogModelAdapter());



    // 📂 Open boxes

    settingsBox =
    await Hive.openBox('settings');

    taskTemplateBox =
    await Hive.openBox<TaskTemplateModel>(taskTemplateBoxName);

    dailyTaskBox =
    await Hive.openBox<DailyTaskModel>(dailyTaskBoxName);

    taskLogBox =
    await Hive.openBox<TaskLogModel>(taskLogBoxName);
  }
}
