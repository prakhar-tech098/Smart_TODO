import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure google_fonts is in pubspec

import '../../dashboard/view/dashboard_page.dart';
import '../controller/tasks_controller.dart';
import '../controller/tasks_state.dart';
import '../widgets/edit_task_bottom_sheet.dart';
import '../widgets/task_tile.dart'; // We will update this widget next
import 'add_task_page.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _TasksView();
  }
}

class _TasksView extends StatefulWidget {
  const _TasksView();

  @override
  State<_TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<_TasksView> {
  DateTime _selectedDate = DateTime.now();

  DateTime get _today => DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  DateTime get _selectedOnlyDate => DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

  bool get _isToday => _selectedOnlyDate == _today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER SECTION ---
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))), // Slate 200
              ),
              child: Column(
                children: [
                  // Top Row: Title + Stats Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "MY TASKS",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isToday ? "Today's Plan" : "Task History",
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E293B), // Slate 800
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const DashboardPage()),
                          );
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const FaIcon(FontAwesomeIcons.chartPie, size: 20, color: Color(0xFF0F766E)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Calendar Strip (Simplified for design consistency)
                  _CalendarStrip(
                    selectedDate: _selectedDate,
                    onDateSelected: (date) => setState(() => _selectedDate = date),
                  ),
                ],
              ),
            ),

            // --- TASK LIST ---
            Expanded(
              child: BlocBuilder<TasksController, TasksState>(
                builder: (context, state) {
                  final controller = context.read<TasksController>();
                  final tasks = controller.getTasksForDate(_selectedDate);

                  if (tasks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(FontAwesomeIcons.clipboardCheck, size: 60, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No tasks for this day',
                            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      // 1️⃣ Get status (null=Pending, true=Done, false=Skipped)
                      final status = controller.getTaskStatusForDate(
                        taskId: task.templateId,
                        date: _selectedDate,
                      );

                      // 2️⃣ Check if task is "locked" (already marked)
                      final isLocked = status != null;


                      return GestureDetector(
                        onTap: (_isToday && !isLocked) // 👈 ONLY allow edit if Today AND Not Locked
                            ? () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => BlocProvider.value(
                              value: context.read<TasksController>(),
                              child: EditTaskBottomSheet(task: task),
                            ),
                          );
                        }
                            : () {
                          // Optional: Show a message explaining why it's locked
                          if (isLocked) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Unmark task to edit it"),
                                duration: Duration(milliseconds: 1000),
                              ),
                            );
                          }
                        },
                        child: TaskTile(
                          task: task,
                          status: status,
                          // ... keep existing callbacks ...
                          onDone: _isToday ? () => controller.markTask(taskId: task.templateId, date: _selectedDate, isDone: true) : null,
                          onSkip: _isToday ? () => controller.markTask(taskId: task.templateId, date: _selectedDate, isDone: false) : null,
                          onDelete: _isToday ? () => controller.deleteTodayTask(task) : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Floating Action Button
      floatingActionButton: _isToday
          ? FloatingActionButton(
        backgroundColor: const Color(0xFF0F172A), // Slate 900
        elevation: 4,
        child: const FaIcon(FontAwesomeIcons.plus, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<TasksController>(),
                child: const AddTaskPage(),
              ),
            ),
          );
        },
      )
          : null,
    );
  }
}

// --- CALENDAR STRIP WIDGET (Internal for cleanliness) ---
class _CalendarStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _CalendarStrip({required this.selectedDate, required this.onDateSelected});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Generate last 3 days + today + next 3 days
    final dates = List.generate(7, (index) => now.subtract(const Duration(days: 3)).add(Duration(days: index)));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: dates.map((date) {
        final isSelected = date.day == selectedDate.day && date.month == selectedDate.month;
        final isToday = date.day == now.day && date.month == now.month;

        return GestureDetector(
          onTap: () => onDateSelected(date),
          child: Column(
            children: [
              Text(
                ['S','M','T','W','T','F','S'][date.weekday % 7],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? const Color(0xFF0F766E) : Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F766E) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSelected ? Border.all(color: const Color(0xFF0F766E), width: 1.5) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  date.day.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}