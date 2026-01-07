import '../../../data/models/daily_task_model.dart';




abstract class TasksState {}

class TasksInitial extends TasksState {}

/// Emitted when any task-related change happens
class TasksRefreshed extends TasksState {}

