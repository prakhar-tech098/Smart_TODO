import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../data/models/task_template_model.dart';
import '../../../data/models/daily_task_model.dart';
import '../../../data/models/task_log_model.dart';
import 'tasks_state.dart';

class TasksController extends Cubit<TasksState> {
  TasksController() : super(TasksInitial());

  final templateBox = LocalStorageService.taskTemplateBox;
  final dailyTaskBox = LocalStorageService.dailyTaskBox;
  final logBox = LocalStorageService.taskLogBox;

  // ---------- DATE HELPERS ----------
  DateTime _onlyDate(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _today => _onlyDate(DateTime.now());

  // ---------- 🛡️ HELPER: CHECK TIME OVERLAP ----------
  bool _hasOverlap(String startStr, String endStr, DateTime date, {String? excludeId}) {
    final s1 = _toMinutes(startStr);
    final e1 = _toMinutes(endStr);

    // Get all tasks for that day (Includes DB tasks + Templates if DB is empty)
    final dayTasks = getTasksForDate(date);

    for (var task in dayTasks) {
      if (task.id == excludeId) continue; // Skip self if editing

      final s2 = _toMinutes(task.startTime);
      final e2 = _toMinutes(task.endTime);

      // 💥 Overlap Logic: (StartA < EndB) and (EndA > StartB)
      if (s1 < e2 && e1 > s2) {
        return true;
      }
    }
    return false;
  }

  int _toMinutes(String time) {
    if (!time.contains(':')) return 0;
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // ---------- TASK STATUS ----------
  bool? getTaskStatusForDate({
    required String taskId,
    required DateTime date,
  }) {
    final day = _onlyDate(date);
    try {
      return logBox.values
          .firstWhere((l) => l.taskId == taskId && l.date == day)
          .isDone;
    } catch (_) {
      return null;
    }
  }

  // ---------- CORE: GET TASKS FOR DATE ----------
  List<DailyTaskModel> getTasksForDate(DateTime date) {
    final day = _onlyDate(date);
    final today = _onlyDate(DateTime.now());

    // 🔒 1️⃣ PAST → derive ONLY from logs (History View)
    if (day.isBefore(today)) {
      final logs = logBox.values.where((l) => l.date == day).toList();

      return logs.map((log) {
        final template = templateBox.values.firstWhere(
              (t) => t.id == log.taskId,
          orElse: () => TaskTemplateModel(
            id: log.taskId,
            title: '[Deleted Task]',
            category: '',
            startTime: '--',
            endTime: '--',
            orderIndex: 0,
          ),
        );
        return DailyTaskModel(
          id: '${log.taskId}_${day.toIso8601String()}',
          templateId: log.taskId,
          date: day,
          title: template.title,
          startTime: template.startTime,
          endTime: template.endTime,
          isEdited: true,
        );
      }).toList();
    }

    // 🔹 2️⃣ TODAY / FUTURE
    var dailyTasks = dailyTaskBox.values.where((d) => d.date == day).toList();

    // If we have "real" tasks saved for today, show them.
    if (dailyTasks.isNotEmpty) {
      dailyTasks.sort((a, b) => a.startTime.compareTo(b.startTime));
      return dailyTasks;
    }

    // Otherwise, show the Templates (Preview Mode)
    final templates = templateBox.values.where((t) => t.isActive).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return templates.map((t) {
      return DailyTaskModel(
        id: '${t.id}_${day.toIso8601String()}',
        templateId: t.id,
        date: day,
        title: t.title,
        startTime: t.startTime,
        endTime: t.endTime,
        isEdited: false, // Not yet saved to DB
      );
    }).toList();
  }

  // ---------- HELPER: MATERIALIZE TEMPLATES ----------
  void _ensureDailyTasksExist(DateTime date) {
    final dayTasks = dailyTaskBox.values.where((d) => d.date == date).toList();

    if (dayTasks.isEmpty) {
      final templates = templateBox.values.where((t) => t.isActive).toList();
      for (var t in templates) {
        final newTask = DailyTaskModel(
          id: '${t.id}_${date.toIso8601String()}',
          templateId: t.id,
          date: date,
          title: t.title,
          startTime: t.startTime,
          endTime: t.endTime,
          isEdited: false,
        );
        dailyTaskBox.add(newTask);
      }
    }
  }

  // ---------- ADD CUSTOM TASK (Updated) ----------
  Future<String?> addTodayTask({
    required String title,
    required String category,
    required String startTime,
    required String endTime,
    bool isDaily = false,
    bool enableAlarm = false,
  }) async {
    final today = _onlyDate(DateTime.now());

    // 1. Check Overlap
    if (_hasOverlap(startTime, endTime, today)) {
      return "Time overlaps with an existing task!";
    }

    // 2. 🛡️ NEW: Check Alarm Permission BEFORE saving
    if (enableAlarm) {
      // We try to schedule a dummy check or rely on the fact that if we schedule later it might fail.
      // Better approach: Let's try to schedule it at step 6, but if it fails, we need to handle it.
      // Since we can't easily "undo" the DB save, we should ideally check permissions first.
      final hasPerms = await AlarmService.checkPermissions();
      if (!hasPerms) {
        return "Please enable alarm permissions in settings";
      }
    }

    _ensureDailyTasksExist(today);
    final nowMs = DateTime.now().millisecondsSinceEpoch.toString();
    final templateId = isDaily ? nowMs : 'custom_$nowMs';

    // 3. Save Template
    if (isDaily) {
      final newTemplate = TaskTemplateModel(
        id: templateId,
        title: title,
        category: category,
        startTime: startTime,
        endTime: endTime,
        orderIndex: templateBox.length,
        isActive: true,
      );
      templateBox.add(newTemplate);
    }

    // 4. Create Task
    final task = DailyTaskModel(
      id: '${templateId}_${today.toIso8601String()}',
      templateId: templateId,
      date: today,
      title: title,
      startTime: startTime,
      endTime: endTime,
      isEdited: true,
      hasAlarm: enableAlarm,
    );
    dailyTaskBox.add(task);

    // 5. Schedule Alarm
    if (enableAlarm) {
      final parts = startTime.split(':');
      final alarmTime = DateTime(
        today.year, today.month, today.day,
        int.parse(parts[0]), int.parse(parts[1]),
      );

      // 👇 CAPTURE THE SUCCESS BOOLEAN
      final success = await AlarmService.scheduleAlarm(
        id: task.id.hashCode,
        dateTime: alarmTime,
        title: title,
      );

      // If it failed (user denied permission), the task is saved but alarm is silent.
      // You might want to return a warning, but since 'addTodayTask' returns String? as error,
      // returning a string here would keep the "Add Page" open, which gives the user a chance to fix it.
      if (!success) {
        return "Task saved, but Alarm permission was denied.";
      }
    }

    emit(TasksRefreshed());
    return null; // Success
  }

  // ---------- EDIT TODAY TASK (Updated) ----------
  Future<String?> editTodayTask({
    required DailyTaskModel task,
    required String newStart,
    required String newEnd,
    bool enableAlarm = false,
  }) async {
    final today = _onlyDate(DateTime.now());
    if (task.date != today) return "Can only edit today's tasks";

    if (_hasOverlap(newStart, newEnd, today, excludeId: task.id)) {
      return "Time overlaps with another task!";
    }

    // Check permissions early
    if (enableAlarm) {
      final hasPerms = await AlarmService.checkPermissions();
      if (!hasPerms) return "Please enable alarm permissions first";
    }

    if (!task.isInBox) _ensureDailyTasksExist(today);

    task.startTime = newStart;
    task.endTime = newEnd;
    task.isEdited = true;
    task.hasAlarm = enableAlarm;

    if (!task.isInBox) dailyTaskBox.add(task);
    else task.save();

    if (enableAlarm) {
      final parts = newStart.split(':');
      final alarmTime = DateTime(
        today.year, today.month, today.day,
        int.parse(parts[0]), int.parse(parts[1]),
      );

      final success = await AlarmService.scheduleAlarm(
        id: task.id.hashCode,
        dateTime: alarmTime,
        title: task.title,
      );

      if (!success) return "Alarm could not be set (Check permissions)";

    } else {
      await AlarmService.cancel(task.id.hashCode);
    }

    emit(TasksRefreshed());
    return null;
  }

  // ---------- MARK DONE / SKIP ----------
  void markTask({
    required String taskId,
    required DateTime date,
    required bool isDone,
  }) {
    final day = _onlyDate(date);
    if (day != _today) return;

    try {
      final log = logBox.values.firstWhere(
            (l) => l.taskId == taskId && l.date == day,
      );
      log.isDone = isDone;
      log.save();
    } catch (_) {
      logBox.add(
        TaskLogModel(
          taskId: taskId,
          date: day,
          isDone: isDone,
        ),
      );
    }
    emit(TasksRefreshed());
  }

  // ---------- DELETE TASK ----------
  void deleteTodayTask(DailyTaskModel task) {
    if (task.date != _today) return;

    _ensureDailyTasksExist(_today);

    if (task.isInBox) {
      if (task.hasAlarm) {
        AlarmService.cancel(task.id.hashCode);
      }
      task.delete();
    }
    emit(TasksRefreshed());
  }
}