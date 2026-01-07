import 'dart:io';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';
import 'local_storage_service.dart';

class AlarmService {

  static Future<void> init() async {
    await Alarm.init();
  }

  static Future<bool> checkPermissions() async {
    if (Platform.isAndroid) {
      // 1. Notification Permission
      final notification = await Permission.notification.status;
      if (!notification.isGranted) {
        final res = await Permission.notification.request();
        if (!res.isGranted) return false;
      }

      // 2. Exact Alarm Permission
      final schedule = await Permission.scheduleExactAlarm.status;
      if (schedule.isGranted) return true;

      final res = await Permission.scheduleExactAlarm.request();
      return res.isGranted;
    }
    return true;
  }

  static Future<bool> scheduleAlarm({
    required int id,
    required DateTime dateTime,
    required String title,
  }) async {
    final hasPermission = await checkPermissions();
    if (!hasPermission) return false;

    // 1. Read Settings
    final settingsBox = LocalStorageService.settingsBox;
    final vibration = settingsBox.get('isVibrationEnabled', defaultValue: true);

    // 2. Configure Alarm
    final alarmSettings = AlarmSettings(
      id: id,
      dateTime: dateTime,
      assetAudioPath: 'assets/sounds/alarm.mp3', // Make sure this matches pubspec
      loopAudio: true,
      vibrate: vibration,
      volume: 1.0,
      fadeDuration: 3.0,
      // 🚨 FIX: New NotificationSettings Object
      notificationSettings: NotificationSettings(
        title: 'Time for $title',
        body: 'Solve the puzzle to stop!',
        stopButton: 'Stop Alarm',
        icon: 'notification_icon', // Optional: Ensure you have a drawable or remove this line
      ),
      // 'enableNotificationOnKill' and 'androidFullScreenIntent' are handled automatically
      // or set globally in Alarm.init() in v4.
    );

    await Alarm.set(alarmSettings: alarmSettings);
    return true;
  }

  static Future<void> cancel(int id) async {
    await Alarm.stop(id);
  }

  static Future<void> snooze({
    required int id,
    required String title,
  }) async {
    final settingsBox = LocalStorageService.settingsBox;
    final minutes = settingsBox.get('snoozeDuration', defaultValue: 5);

    final now = DateTime.now();
    await scheduleAlarm(
        id: id,
        dateTime: now.add(Duration(minutes: minutes)),
        title: title
    );
  }
}