import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../data/models/daily_task_model.dart';
import '../controller/tasks_controller.dart';

class EditTaskBottomSheet extends StatefulWidget {
  final DailyTaskModel task;

  const EditTaskBottomSheet({
    super.key,
    required this.task,
  });

  @override
  State<EditTaskBottomSheet> createState() => _EditTaskBottomSheetState();
}

class _EditTaskBottomSheetState extends State<EditTaskBottomSheet> {
  TimeOfDay? _start;
  TimeOfDay? _end;
  bool _alarm = false;

  @override
  void initState() {
    super.initState();
    _start = _parse(widget.task.startTime);
    _end = _parse(widget.task.endTime);
    _alarm = widget.task.hasAlarm;
  }

  // Helper: Parse "HH:mm" -> TimeOfDay
  TimeOfDay? _parse(String time) {
    if (!time.contains(':')) return null;
    final parts = time.split(':');
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  // Helper: Format TimeOfDay -> "HH:mm"
  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // Helper: Open Themed Time Picker
  Future<void> _pickTime(bool isStart) async {
    final initial = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial ?? TimeOfDay.now(),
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

  void _saveChanges() async {
    if (_start == null || _end == null) return;

    // Validation: End must be after Start
    final startMins = _start!.hour * 60 + _start!.minute;
    final endMins = _end!.hour * 60 + _end!.minute;

    if (endMins <= startMins) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End time must be after start time")),
      );
      return;
    }

    final error = await context.read<TasksController>().editTodayTask(
      task: widget.task,
      newStart: _fmt(_start!),
      newEnd: _fmt(_end!),
      enableAlarm: _alarm,
    );

    if (error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
    } else {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle Bar (Visual cue)
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Header
          Text(
            "EDIT TASK",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade400,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.task.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B), // Slate 800
            ),
          ),

          const SizedBox(height: 24),

          // Time Inputs Row
          Row(
            children: [
              Expanded(
                child: _buildTimeBox("START", _start, () => _pickTime(true)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTimeBox("END", _end, () => _pickTime(false)),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Alarm Toggle
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: SwitchListTile(
              title: const Text(
                'Alarm Notification',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              subtitle: const Text(
                'Ring at start time',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              secondary: FaIcon(
                FontAwesomeIcons.bell,
                color: _alarm ? const Color(0xFF0F766E) : Colors.grey.shade400,
                size: 20,
              ),
              value: _alarm,
              activeColor: const Color(0xFF0F766E),
              onChanged: (v) => setState(() => _alarm = v),
            ),
          ),

          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E), // Teal
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Save Changes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Add padding for bottom safe area
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  // Helper Widget for Time Boxes
  Widget _buildTimeBox(String label, TimeOfDay? time, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              time != null ? time.format(context) : "--:--",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}