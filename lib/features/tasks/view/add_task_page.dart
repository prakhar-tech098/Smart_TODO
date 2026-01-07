import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controller/tasks_controller.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  bool _isDaily = true;
  bool _hasAlarm = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hour.toString().padLeft(2, '0');
    final minute = t.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  bool _isValidInterval() {
    if (_startTime == null || _endTime == null) return false;
    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
    return endMinutes > startMinutes;
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        // Dark Theme Time Picker
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF0F766E), // Teal
              onPrimary: Colors.white,
              surface: Color(0xFF1E293B), // Slate 800
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  void _saveTask() async{
    if (_titleCtrl.text.isEmpty || !_isValidInterval()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please check title and times')),
      );
      return;
    }

    // ✅ FIX: Passing isDaily and hasAlarm to Controller
    final error = await context.read<TasksController>().addTodayTask(
      title: _titleCtrl.text.trim(),
      category: _categoryCtrl.text.isEmpty ? 'General' : _categoryCtrl.text.trim(),
      startTime: _formatTime(_startTime!),
      endTime: _formatTime(_endTime!),
      isDaily: _isDaily,
      enableAlarm: _hasAlarm,
    );

    if (error != null) {
      // ❌ Show Error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
    } else {
      // ✅ Success
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
      appBar: AppBar(
        title: const Text('New Task', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Input
            _buildLabel("TASK TITLE"),
            Container(
              decoration: _inputDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'e.g., Deep Work',
                  icon: FaIcon(FontAwesomeIcons.pen, size: 16, color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Category Input
            _buildLabel("CATEGORY"),
            Container(
              decoration: _inputDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'e.g., Work, Health',
                  icon: FaIcon(FontAwesomeIcons.tag, size: 16, color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Time Pickers
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("START TIME"),
                      GestureDetector(
                        onTap: () => _pickTime(true),
                        child: Container(
                          height: 50,
                          decoration: _inputDecoration(),
                          alignment: Alignment.center,
                          child: Text(
                            _startTime == null ? '--:--' : _startTime!.format(context),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _startTime == null ? Colors.grey : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("END TIME"),
                      GestureDetector(
                        onTap: () => _pickTime(false),
                        child: Container(
                          height: 50,
                          decoration: _inputDecoration(),
                          alignment: Alignment.center,
                          child: Text(
                            _endTime == null ? '--:--' : _endTime!.format(context),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _endTime == null ? Colors.grey : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (_startTime != null && _endTime != null && !_isValidInterval())
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text('End time must be after start time', style: TextStyle(color: Colors.red, fontSize: 12)),
              ),

            const SizedBox(height: 32),

            // Toggles
            _buildToggleTile(
              "Daily Routine",
              "Repeat this task every day",
              _isDaily,
                  (v) => setState(() => _isDaily = v),
            ),

            const SizedBox(height: 16),

            _buildToggleTile(
              "Enable Alarm",
              "Ring even if phone is silent",
              _hasAlarm,
                  (v) => setState(() => _hasAlarm = v),
            ),

            const SizedBox(height: 40),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E), // Teal
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  shadowColor: const Color(0xFF0F766E).withValues(alpha: 0.4),
                ),
                child: const Text(
                  'Create Task',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Helpers ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  BoxDecoration _inputDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildToggleTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Container(
      decoration: _inputDecoration(),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        value: value,
        activeColor: const Color(0xFF0F766E),
        onChanged: onChanged,
      ),
    );
  }
}