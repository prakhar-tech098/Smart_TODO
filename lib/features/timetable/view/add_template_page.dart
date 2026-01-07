import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controller/timetable_controller.dart';

class AddTemplatePage extends StatefulWidget {
  const AddTemplatePage({super.key});

  @override
  State<AddTemplatePage> createState() => _AddTemplatePageState();
}

class _AddTemplatePageState extends State<AddTemplatePage> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  TimeOfDay? _start;
  TimeOfDay? _end;
  bool _hasAlarm = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // Helper: Open Themed Time Picker
  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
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

    if (picked != null) {
      setState(() {
        if (isStart) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  void _save() {
    if (_titleCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    if (_start == null || _end == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and end times')),
      );
      return;
    }

    // Validation: End > Start
    final startMins = _start!.hour * 60 + _start!.minute;
    final endMins = _end!.hour * 60 + _end!.minute;

    if (endMins <= startMins) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    // Call Controller and Check for Overlap Error
    final error = context.read<TimetableController>().addTemplate(
      title: _titleCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      startTime: _fmt(_start!),
      endTime: _fmt(_end!),
      hasAlarm: _hasAlarm,
    );

    if (error != null) {
      // ❌ Show Conflict Error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      // ✅ Success
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
      appBar: AppBar(
        title: const Text('New Routine', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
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
            _buildLabel("ROUTINE TITLE"),
            Container(
              decoration: _inputDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'e.g., Morning Jog',
                  icon: FaIcon(FontAwesomeIcons.personRunning, size: 16, color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Category Input
            _buildLabel("CATEGORY (Optional)"),
            Container(
              decoration: _inputDecoration(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'e.g., Health',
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
                            _start == null ? '--:--' : _start!.format(context),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _start == null ? Colors.grey : const Color(0xFF1E293B),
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
                            _end == null ? '--:--' : _end!.format(context),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _end == null ? Colors.grey : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Alarm Toggle
            Container(
              decoration: _inputDecoration(),
              child: SwitchListTile(
                title: const Text(
                  'Enable Alarm',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                subtitle: const Text(
                  'Ring automatically when created',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                secondary: FaIcon(
                  FontAwesomeIcons.bell,
                  color: _hasAlarm ? const Color(0xFF0F766E) : Colors.grey.shade400,
                  size: 20,
                ),
                value: _hasAlarm,
                activeColor: const Color(0xFF0F766E),
                onChanged: (v) => setState(() => _hasAlarm = v),
              ),
            ),

            const SizedBox(height: 40),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E), // Teal
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  // FIX: withValues
                  shadowColor: const Color(0xFF0F766E).withValues(alpha: 0.4),
                ),
                child: const Text(
                  'Add to Routine',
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
          // FIX: withValues
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}