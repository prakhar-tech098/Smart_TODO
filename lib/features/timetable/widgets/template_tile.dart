import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../data/models/task_template_model.dart';

class TemplateTile extends StatelessWidget {
  final TaskTemplateModel template;
  final VoidCallback onDelete;

  const TemplateTile({
    super.key,
    required this.template,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // DRAG HANDLE
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: FaIcon(FontAwesomeIcons.gripLines, size: 16, color: Colors.grey.shade400),
        ),

        // TITLE & TIME
        title: Text(
          template.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              FaIcon(FontAwesomeIcons.clock, size: 12, color: Colors.teal.shade600),
              const SizedBox(width: 6),
              Text(
                "${template.startTime} - ${template.endTime}",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),

        // DELETE BUTTON
        trailing: IconButton(
          icon: FaIcon(FontAwesomeIcons.trash, size: 18, color: Colors.red.shade300),
          onPressed: onDelete,
        ),
      ),
    );
  }
}