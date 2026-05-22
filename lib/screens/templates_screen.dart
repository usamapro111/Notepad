import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'editor_screen.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final templates = AppConstants.templates;
    final templateNames = templates.keys.toList();

    final icons = {
      'Meeting Notes': Icons.groups_rounded,
      'To-Do List': Icons.checklist_rounded,
      'Journal Entry': Icons.book_rounded,
      'Shopping List': Icons.shopping_cart_rounded,
      'Study Notes': Icons.school_rounded,
      'Project Planner': Icons.assignment_rounded,
    };

    final colors = {
      'Meeting Notes': Colors.blue,
      'To-Do List': Colors.green,
      'Journal Entry': Colors.purple,
      'Shopping List': Colors.orange,
      'Study Notes': Colors.teal,
      'Project Planner': Colors.indigo,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: templateNames.length,
        itemBuilder: (context, index) {
          final name = templateNames[index];
          final content = templates[name]!;
          final icon = icons[name] ?? Icons.description_rounded;
          final color = colors[name] ?? theme.colorScheme.primary;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditorScreen(templateContent: content),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: color, size: 26),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            content
                                .split('\n')
                                .take(2)
                                .join(' ')
                                .replaceAll('#', '')
                                .trim(),
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
