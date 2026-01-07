import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../data/models/daily_task_model.dart';

class TaskTile extends StatelessWidget {
  final DailyTaskModel task;
  final VoidCallback? onDone;
  final VoidCallback? onSkip;
  final VoidCallback? onDelete;
  final bool? status; // null = pending, true = done, false = skipped

  const TaskTile({
    super.key,
    required this.task,
    required this.status,
    this.onDone,
    this.onSkip,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // 🎨 Determine Design Colors based on Status
    final isDone = status == true;
    final isSkipped = status == false;
    final isPending = status == null;

    Color statusColor = const Color(0xFF3B82F6); // Blue (Pending)
    Color bgColor = Colors.white;
    IconData statusIcon = FontAwesomeIcons.clock;

    if (isDone) {
      statusColor = const Color(0xFF10B981); // Emerald (Done)
      statusIcon = FontAwesomeIcons.circleCheck;
    } else if (isSkipped) {
      statusColor = Colors.red.shade400; // Red (Skipped)
      bgColor = Colors.red.shade50;
      statusIcon = FontAwesomeIcons.ban;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        // Left Colored Border Strip
        border: Border(
          left: BorderSide(color: statusColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // 🕒 TIME COLUMN
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayTime(task.startTime),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _displayTime(task.endTime),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),

              const SizedBox(width: 16),

              // 📝 TITLE & DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                              color: isDone || isSkipped
                                  ? Colors.grey.shade400
                                  : const Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Edited Icon
                        if (task.isEdited) ...[
                          const SizedBox(width: 6),
                          FaIcon(FontAwesomeIcons.pen,
                              size: 10, color: Colors.amber.shade600),
                        ],
                      ],
                    ),
                    // Alarm Indicator (if applicable)
                    if (task.hasAlarm)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            FaIcon(FontAwesomeIcons.bell,
                                size: 10, color: Colors.amber.shade600),
                            const SizedBox(width: 4),
                            Text("Alarm set",
                                style: TextStyle(
                                    fontSize: 10, color: Colors.amber.shade700)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // 🕹️ ACTION BUTTONS
              // If Pending: Show Check & X Buttons
              if (isPending) ...[
                _ActionButton(
                  icon: FontAwesomeIcons.xmark,
                  color: Colors.grey.shade400,
                  onTap: onSkip,
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: FontAwesomeIcons.check,
                  color: const Color(0xFF10B981), // Emerald
                  onTap: onDone,
                ),
              ] else ...[
                // If Done/Skipped: Show Static Status Icon
                FaIcon(statusIcon, color: statusColor.withValues(alpha: 0.5), size: 20),
              ],

              // 🗑️ DELETE BUTTON (Always visible for editing)
              // Only show if onDelete is provided (usually only on Today)
              if (onDelete != null) ...[
                const SizedBox(width: 12),
                Container(
                  height: 24,
                  width: 1,
                  color: Colors.grey.shade200, // Separator line
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(), // Removes default padding
                  icon: Icon(Icons.delete_outline,
                      size: 20, color: Colors.red.shade300),
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Your Helper for Time Formatting
  String _displayTime(String time) {
    if (!time.contains(':')) return time;
    final parts = time.split(':');
    if (parts.length != 2) return time;

    final hourStr = parts[0];
    final minuteStr = parts[1];

    if (int.tryParse(hourStr) == null || int.tryParse(minuteStr) == null) {
      return time;
    }

    int hour = int.parse(hourStr);
    final minute = minuteStr;
    final period = hour >= 12 ? 'PM' : 'AM';

    if (hour == 0) hour = 12;
    if (hour > 12) hour -= 12;

    return '$hour:$minute $period';
  }
}

// 🔹 Small Helper Widget for Buttons
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: FaIcon(icon, size: 16, color: color),
      ),
    );
  }
}