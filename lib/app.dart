import 'package:alarm/alarm.dart'; // 1. Add this import
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project_disciplanary/routes/app_routes.dart';

import 'core/theme/dark_theme.dart';
import 'core/theme/light_theme.dart';
// 2. Add this import
import 'features/alarm/view/alarm_screen.dart';
import 'features/navigation/main_shell.dart';
import 'features/settings/controller/settings_controller.dart';
import 'features/tasks/view/tasks_page.dart';

import 'main.dart'; // Ensure navigatorKey is defined here

// 3. Convert to StatefulWidget
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    // 🔔 4. LISTEN TO ALARM RINGING
    // When an alarm fires, this pushes the Ringing Page on top of whatever screen you are on.
    Alarm.ringStream.stream.listen((alarmSettings) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => AlarmRingingPage(alarmSettings: alarmSettings),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsController, SettingsState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Discipline App',
            navigatorKey: navigatorKey, // Crucial for the listener above to work
            debugShowCheckedModeBanner: false,
            themeMode: state.themeMode,

            // ✅ Use LightTheme from light_theme.dart
            theme: LightTheme.theme,

            // ✅ Use DarkTheme from dark_theme.dart
            darkTheme: DarkTheme.theme,

            home: const MainShell(),
            onGenerateRoute: AppRoutes.generate,
          );
        }
    );
  }
}