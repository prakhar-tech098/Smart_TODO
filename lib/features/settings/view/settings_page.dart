import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../controller/settings_controller.dart';
import 'alarm_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        // AppBar style is now handled by the Theme file we created
      ),
      body: BlocBuilder<SettingsController, SettingsState>(
        builder: (context, state) {
          final controller = context.read<SettingsController>();
          final isDark = state.themeMode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // --- ALARM SECTION ---
              const _SectionHeader(title: 'PREFERENCES'),
              _SettingsTile(
                icon: FontAwesomeIcons.clock,
                iconColor: Colors.orange,
                title: 'Alarm Configuration',
                subtitle: 'Snooze, Puzzles, Defaults',
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AlarmSettingsPage())
                  );
                },
              ),

              const SizedBox(height: 16),

              // --- APP SECTION ---
              const _SectionHeader(title: 'APPLICATION'),

              // Theme Toggle
              Container(
                decoration: _tileDecoration(context),
                child: SwitchListTile(
                  title: const Text("Dark Mode", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Reduce eye strain", style: TextStyle(fontSize: 12)),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      // FIX: withOpacity -> withValues
                        color: Colors.purple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)
                    ),
                    child: const FaIcon(FontAwesomeIcons.moon, size: 18, color: Colors.purple),
                  ),
                  value: isDark,
                  activeColor: const Color(0xFF0F766E),
                  onChanged: (val) => controller.toggleTheme(val),
                ),
              ),

              const SizedBox(height: 12),

              // Permissions
              _SettingsTile(
                icon: FontAwesomeIcons.bell,
                iconColor: Colors.blue,
                title: 'Notifications',
                subtitle: 'Manage system permissions',
                onTap: () => openAppSettings(), // Opens OS settings
              ),

              const SizedBox(height: 16),

              // --- ABOUT SECTION ---
              const _SectionHeader(title: 'ABOUT'),
              _SettingsTile(
                icon: FontAwesomeIcons.circleInfo,
                iconColor: Colors.grey,
                title: 'About Disciplanary',
                subtitle: 'v1.0.0 • Build for Productivity',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Disciplanary',
                    applicationVersion: '1.0.0',
                    applicationLegalese: 'Designed to help you stay consistent.',
                    applicationIcon: const FaIcon(FontAwesomeIcons.layerGroup, size: 40, color: Color(0xFF0F766E)),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  BoxDecoration _tileDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          // FIX: withOpacity -> withValues
            color: Colors.black.withValues(alpha: isDark ? 0.0 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4)
        ),
      ],
    );
  }
}

/* ------------------ HELPERS ------------------ */

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          // Adaptive color for Dark/Light mode
          color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade400 : Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // FIX: withOpacity -> withValues
            color: Colors.black.withValues(alpha: isDark ? 0.0 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            // FIX: withOpacity -> withValues
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FaIcon(icon, size: 18, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}