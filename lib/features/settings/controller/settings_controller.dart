import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/local_storage_service.dart';

// --- STATE ---
class SettingsState {
  final ThemeMode themeMode;
  final int snoozeDuration; // in minutes
  final String puzzleType;  // 'None', 'Math', 'Shake'
  final bool isVibrationEnabled;

  SettingsState({
    required this.themeMode,
    required this.snoozeDuration,
    required this.puzzleType,
    required this.isVibrationEnabled,
  });
}

// --- CONTROLLER ---
class SettingsController extends Cubit<SettingsState> {
  SettingsController()
      : super(SettingsState(
    themeMode: ThemeMode.system,
    snoozeDuration: 5,
    puzzleType: 'None',
    isVibrationEnabled: true,
  )) {
    loadSettings();
  }

  final _box = LocalStorageService.settingsBox;

  void loadSettings() {
    // 1. Load Theme
    final isDark = _box.get('isDark', defaultValue: false);

    // 2. Load Alarm Defaults
    final snooze = _box.get('snoozeDuration', defaultValue: 5);
    final puzzle = _box.get('puzzleType', defaultValue: 'None');
    final vib = _box.get('isVibrationEnabled', defaultValue: true);

    emit(SettingsState(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      snoozeDuration: snooze,
      puzzleType: puzzle,
      isVibrationEnabled: vib,
    ));
  }

  // ✅ TOGGLE THEME
  void toggleTheme(bool isDark) {
    _box.put('isDark', isDark);
    emit(SettingsState(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      snoozeDuration: state.snoozeDuration,
      puzzleType: state.puzzleType,
      isVibrationEnabled: state.isVibrationEnabled,
    ));
  }

  // ✅ UPDATE ALARM DEFAULTS
  void updateAlarmSettings({
    int? snooze,
    String? puzzle,
    bool? vibration, // 👈 Add this parameter
  }) {
    if (snooze != null) _box.put('snoozeDuration', snooze);
    if (puzzle != null) _box.put('puzzleType', puzzle);
    if (vibration != null) _box.put('isVibrationEnabled', vibration);

    emit(SettingsState(
      themeMode: state.themeMode,
      snoozeDuration: snooze ?? state.snoozeDuration,
      puzzleType: puzzle ?? state.puzzleType,
      isVibrationEnabled: vibration ?? state.isVibrationEnabled, // 👈 Use it here
    ));
  }
}
