import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../data/models/task_template_model.dart';
import '../../tasks/controller/tasks_controller.dart';

// --- STATE ---
abstract class TimetableState {}
class TimetableInitial extends TimetableState {}
class TimetableUpdated extends TimetableState {}

// --- CONTROLLER ---
class TimetableController extends Cubit<TimetableState> {
  // Optional: Accept TasksController to notify it of changes
  final TasksController? tasksController;

  TimetableController({this.tasksController}) : super(TimetableInitial());

  final box = LocalStorageService.taskTemplateBox;

  // ✅ GET ACTIVE TEMPLATES (Sorted)
  List<TaskTemplateModel> get templates {
    final list = box.values.where((t) => t.isActive).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  // 🛡️ HELPER: CHECK TIME OVERLAP
  bool _hasOverlap(String startStr, String endStr, {String? excludeId}) {
    final s1 = _toMinutes(startStr);
    final e1 = _toMinutes(endStr);

    // Check against all ACTIVE templates
    final activeTemplates = box.values.where((t) => t.isActive);

    for (var t in activeTemplates) {
      if (t.id == excludeId) continue; // Skip self if editing

      final s2 = _toMinutes(t.startTime);
      final e2 = _toMinutes(t.endTime);

      // 💥 Overlap Logic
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

  // ✅ ADD NEW ROUTINE ITEM (Updated to return error String?)
  String? addTemplate({
    required String title,
    required String category,
    required String startTime,
    required String endTime,
    bool hasAlarm = false,
  }) {
    // 1. Check Overlap
    if (_hasOverlap(startTime, endTime)) {
      return "Routine conflict! Overlaps with another task.";
    }

    // 2. Add to Box
    final template = TaskTemplateModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: category,
      startTime: startTime,
      endTime: endTime,
      orderIndex: box.length,
      isActive: true, // Ensure it's active by default
      hasAlarm: hasAlarm,
    );

    box.add(template);
    emit(TimetableUpdated());

    // 🔔 SYNC: Notify TasksController to refresh "Today" view
    tasksController?.addTodayTask(
      title: title,
      category: category,
      startTime: startTime,
      endTime: endTime,
      isDaily: true, // It is a template, so it is daily
      enableAlarm: hasAlarm,
    );

    return null; // Success
  }

  // ✅ EDIT ROUTINE ITEM (Updated to return error String?)
  String? editTemplate(TaskTemplateModel template, {
    required String title,
    required String category,
    required String startTime,
    required String endTime,
    required bool hasAlarm,
  }) {
    // 1. Check Overlap (Exclude self)
    if (_hasOverlap(startTime, endTime, excludeId: template.id)) {
      return "Routine conflict! Overlaps with another task.";
    }

    template.title = title;
    template.category = category;
    template.startTime = startTime;
    template.endTime = endTime;
    template.hasAlarm = hasAlarm;

    template.save();
    emit(TimetableUpdated());

    return null; // Success
  }

  // ✅ DELETE (Soft Delete)
  void deleteTemplate(TaskTemplateModel template) {
    // We soft-delete so we don't break historical logs referencing this ID
    template.isActive = false;
    template.save();
    emit(TimetableUpdated());
  }

  // ✅ REORDER LOGIC
  void reorder(int oldIndex, int newIndex) {
    final items = templates; // Get currently visible/active items

    if (newIndex > oldIndex) newIndex--;

    // Safety check
    if (oldIndex < 0 || oldIndex >= items.length) return;
    if (newIndex < 0 || newIndex >= items.length) return;

    final moved = items.removeAt(oldIndex);
    items.insert(newIndex, moved);

    // Save new order to DB
    for (int i = 0; i < items.length; i++) {
      items[i].orderIndex = i;
      items[i].save();
    }

    emit(TimetableUpdated());
  }
}