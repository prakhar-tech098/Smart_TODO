import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart'; // Ensure MyApp is defined here (or in main.dart)
import 'core/services/alarm_service.dart';
import 'core/services/local_storage_service.dart';
import 'features/settings/controller/settings_controller.dart';
import 'features/tasks/controller/tasks_controller.dart';
import 'features/timetable/controller/timetable_controller.dart';

// ✅ Define Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Storage
  await Hive.initFlutter();
  await LocalStorageService.init();

  // 2. Initialize Supabase
  await Supabase.initialize(
    url: 'https://wheuzurovnclnczlrgyc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndoZXV6dXJvdm5jbG5jemxyZ3ljIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU2MTA4MzAsImV4cCI6MjA4MTE4NjgzMH0.eic-1FqgNxOtTISCpHJ4LHch6YE2pvDjuV428pGGSDQ',
  );

  // 3. Initialize Alarm Service
  // The 'alarm' package automatically handles rescheduling on reboot.
  await AlarmService.init();

  runApp(
    MultiBlocProvider(
      providers: [
        // 1. Settings Controller (Global Theme/Prefs)
        BlocProvider(create: (_) => SettingsController()),

        // 2. Create TasksController first
        BlocProvider<TasksController>(
          create: (context) => TasksController(),
        ),

        // 3. Create TimetableController and inject TasksController
        BlocProvider<TimetableController>(
          create: (context) => TimetableController(
            tasksController: context.read<TasksController>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}