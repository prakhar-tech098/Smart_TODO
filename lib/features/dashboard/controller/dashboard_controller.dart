import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../data/models/task_log_model.dart';
import '../../../data/models/daily_task_model.dart';

// ---------------- STATE ----------------
class DashboardState {
  final double todayCompletion; // e.g., 45.5%
  final int todayStreak;        // e.g., 12 Days
  final List<double> weeklyCompletion; // 7 days of 0.0 - 100.0 values

  DashboardState({
    required this.todayCompletion,
    required this.todayStreak,
    required this.weeklyCompletion,
  });
}

// ---------------- CONTROLLER ----------------
class DashboardController extends Cubit<DashboardState> {
  late StreamSubscription _logSubscription;
  late StreamSubscription _taskSubscription;

  DashboardController()
      : super(DashboardState(
    todayCompletion: 0,
    todayStreak: 0,
    weeklyCompletion: List.filled(7, 0.0),
  )) {
    _init();
  }

  void _init() {
    loadStats();

    // LISTEN to changes in Hive so charts update instantly
    _logSubscription = LocalStorageService.taskLogBox.watch().listen((_) {
      loadStats();
    });
    _taskSubscription = LocalStorageService.dailyTaskBox.watch().listen((_) {
      loadStats();
    });
  }

  @override
  Future<void> close() {
    _logSubscription.cancel();
    _taskSubscription.cancel();
    return super.close();
  }

  void loadStats() {
    final logBox = LocalStorageService.taskLogBox;
    final dailyBox = LocalStorageService.dailyTaskBox;

    final now = DateTime.now();
    final today = _onlyDate(now);

    // 1️⃣ TODAY'S COMPLETION
    // We must count Total Tasks scheduled for today, not just logs.
    final todayTasks = dailyBox.values.where((t) => t.date == today).toList();

    // Count how many of these specific tasks are logged as "Done"
    int doneCount = 0;
    if (todayTasks.isNotEmpty) {
      for (var task in todayTasks) {
        // Check if a log exists for this specific task
        final isDone = logBox.values.any((l) =>
        l.taskId == task.templateId && // Match ID
            l.date == today &&             // Match Date
            l.isDone                       // Is Done
        );
        if (isDone) doneCount++;
      }
    }

    // Calculate Percentage
    final double todayPercent = todayTasks.isEmpty
        ? 0.0
        : (doneCount / todayTasks.length) * 100.0;


    // 2️⃣ WEEKLY COMPLETION (Last 7 Days)
    final List<double> weekly = [];

    // Loop backwards 6 days + today
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));

      // Get logs for that specific past day
      final dayLogs = logBox.values.where((l) => l.date == day).toList();

      // Note: For past days, we rely on logs. If no logs exist, we assume 0 activity.
      // Ideally, you'd check historical schedules, but relying on logs is faster for "History".
      if (dayLogs.isEmpty) {
        weekly.add(0.0);
      } else {
        final done = dayLogs.where((l) => l.isDone).length;
        // If we have logs, we assume the total tasks = total logs (simplified for history)
        weekly.add((done / dayLogs.length) * 100.0);
      }
    }

    // 3️⃣ STREAK CALCULATION (Bonus)
    int streak = 0;
    // Simple logic: consecutive days with > 0% completion
    // You can refine this logic later (e.g., must be 100% to count)
    // Checking backwards from Yesterday
    DateTime checkDay = today.subtract(const Duration(days: 1));
    while (true) {
      final dayLogs = logBox.values.where((l) => l.date == checkDay).toList();
      final hasDone = dayLogs.any((l) => l.isDone);

      if (hasDone) {
        streak++;
        checkDay = checkDay.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    // Add today to streak if active
    if (doneCount > 0) streak++;

    emit(DashboardState(
      todayCompletion: todayPercent,
      weeklyCompletion: weekly,
      todayStreak: streak,
    ));
  }

  DateTime _onlyDate(DateTime d) => DateTime(d.year, d.month, d.day);
}