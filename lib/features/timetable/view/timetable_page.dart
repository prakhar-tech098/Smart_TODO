import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../tasks/controller/tasks_controller.dart';
import '../controller/timetable_controller.dart';
import '../widgets/template_tile.dart'; // We will create this next
import 'add_template_page.dart';

class TimetablePage extends StatelessWidget {
  const TimetablePage({super.key});

  @override
  Widget build(BuildContext context) {
    // 💉 INJECT BOTH CONTROLLERS
    return const _TimetableView();

  }
}

class _TimetableView extends StatelessWidget {
  const _TimetableView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ROUTINE DESIGNER",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Daily Flow",
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const FaIcon(FontAwesomeIcons.layerGroup, size: 20, color: Color(0xFF0F766E)),
                  ),
                ],
              ),
            ),

            // --- REORDERABLE LIST ---
            Expanded(
              child: BlocBuilder<TimetableController, TimetableState>(
                builder: (context, state) {
                  final controller = context.read<TimetableController>();
                  final templates = controller.templates;

                  if (templates.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(FontAwesomeIcons.clipboardList, size: 50, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'Your routine is empty',
                            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    );
                  }

                  return ReorderableListView(
                    padding: const EdgeInsets.all(24),
                    onReorder: controller.reorder,
                    proxyDecorator: (child, index, animation) {
                      // Style the item while dragging
                      return Material(
                        color: Colors.transparent,
                        elevation: 6,
                        shadowColor: Colors.black.withOpacity(0.2),
                        child: child,
                      );
                    },
                    children: [
                      for (final t in templates)
                        TemplateTile(
                          key: ValueKey(t.id),
                          template: t,
                          onDelete: () => controller.deleteTemplate(t),
                          // We will add onEdit later if needed
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // --- FAB ---
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0F172A), // Slate 900
        child: const FaIcon(FontAwesomeIcons.plus, color: Colors.white),
        onPressed: () async {
          // Pass the controller to the next page
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<TimetableController>(),
                child: const AddTemplatePage(),
              ),
            ),
          );
          // Removed the Navigator.pop here logic - it was closing the page
        },
      ),
    );
  }
}