import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controller/settings_controller.dart';

class AlarmSettingsPage extends StatelessWidget {
  const AlarmSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Alarm Preferences', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<SettingsController, SettingsState>(
        builder: (context, state) {
          final controller = context.read<SettingsController>();

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildSectionTitle(context, "SOUND & HAPTICS"),

              // 1. RINGTONE (Informational Only)
              Container(
                decoration: _boxDecoration(context),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: _buildIconBox(Icons.music_note, Colors.purple),
                  title: const Text("Ringtone", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("System Default (Radar)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  trailing: const Text("Default", style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              ),

              const SizedBox(height: 16),

              // 2. VIBRATION TOGGLE
              Container(
                decoration: _boxDecoration(context),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: const Text("Vibration", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Vibrate when alarming", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  secondary: _buildIconBox(Icons.vibration, Colors.teal),
                  value: state.isVibrationEnabled,
                  activeColor: theme.colorScheme.primary,
                  onChanged: (val) => controller.updateAlarmSettings(vibration: val),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionTitle(context, "BEHAVIOR"),

              // 3. SNOOZE DURATION
              _buildDropdownTile(
                context, // ✅ Passed as positional
                title: "Snooze Duration",
                subtitle: "${state.snoozeDuration} Minutes",
                value: state.snoozeDuration,
                items: [5, 10, 15, 20],
                icon: FontAwesomeIcons.stopwatch,
                iconColor: Colors.blue,
                onChanged: (val) => controller.updateAlarmSettings(snooze: val),
              ),

              const SizedBox(height: 16),

              // 4. PUZZLE TYPE
              _buildDropdownTile(
                context, // ✅ Passed as positional
                title: "Challenge Type",
                subtitle: state.puzzleType == 'None'
                    ? "Standard Alarm"
                    : "Solve ${state.puzzleType} to stop",
                value: state.puzzleType,
                items: ['None', 'Math', 'Shake'],
                icon: FontAwesomeIcons.puzzlePiece,
                iconColor: Colors.orange,
                onChanged: (val) => controller.updateAlarmSettings(puzzle: val),
              ),

              const SizedBox(height: 24),

              Center(
                child: Text(
                  "Applies to all new alarms created.",
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.0 : 0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: FaIcon(icon, size: 18, color: color),
    );
  }

  // 🛠️ FIX: 'context' is now a POSITIONAL parameter (outside the curly braces)
  Widget _buildDropdownTile<T>(
      BuildContext context, {
        required String title,
        required String subtitle,
        required T value,
        required List<T> items,
        required IconData icon,
        required Color iconColor,
        required ValueChanged<T?> onChanged,
      }) {
    return Container(
      decoration: _boxDecoration(context),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: _buildIconBox(icon, iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              icon: const FaIcon(FontAwesomeIcons.chevronDown, size: 12, color: Colors.grey),
              dropdownColor: Theme.of(context).cardColor,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.toString()),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}