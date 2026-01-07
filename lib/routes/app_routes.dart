import 'package:alarm/alarm.dart'; // Import for AlarmSettings type
import 'package:flutter/material.dart';

import '../features/alarm/view/alarm_screen.dart';
import '../features/tasks/view/add_task_page.dart';
import '../features/timetable/view/add_template_page.dart';
 // Ensure filename matches
import '../features/settings/view/alarm_settings_page.dart'; // Import Settings Page

class AppRoutes {
  // Route names
  static const addTask = '/add-task';
  static const addTemplate = '/add-template';
  static const alarmRinging = '/alarm-ringing';
  static const alarmSettings = '/alarm-settings';
  // static const diaryEditor = '/diary-editor'; // Uncomment when Diary is built

  static Route<dynamic>? generate(RouteSettings settings) {
    switch (settings.name) {

      case addTask:
        return MaterialPageRoute(
          builder: (_) => const AddTaskPage(),
        );

      case addTemplate:
        return MaterialPageRoute(
          builder: (_) => const AddTemplatePage(),
        );

      case alarmSettings:
        return MaterialPageRoute(
          builder: (_) => const AlarmSettingsPage(),
        );

    // This is rarely used via named route (usually pushed by stream listener),
    // but good to have just in case.
      case alarmRinging:
        final args = settings.arguments;
        if (args is AlarmSettings) {
          return MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => AlarmRingingPage(alarmSettings: args),
          );
        }
        return _errorRoute();

    // case diaryEditor:
    //   return MaterialPageRoute(
    //     builder: (_) => const DiaryEditorPage(),
    //   );

      default:
        return _errorRoute();
    }
  }

  // Simple error page if navigation fails
  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Page not found or invalid arguments')),
      );
    });
  }
}