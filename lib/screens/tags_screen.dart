import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tag.dart';
import '../providers/tags_provider.dart';
import '../providers/notes_provider.dart';
import '../utils/theme.dart';

class TagsScreen extends ConsumerWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tags = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tags'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showTagDialog(context, ref),
          ),
        ],
      ),
      body: tags.allTags.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.label_outline_rounded,
                      size: 40,
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tags yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create tags to categorize your notes',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _showTagDialog(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New Tag'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: tags.allTags.length,
              itemBuilder: (context, index) {
                final tag = tags.allTags[index];
                final noteCount = tags.getNoteCount(tag.id);

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(tag.colorValue).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.label_rounded,
                        color: Color(tag.colorValue),
                        size: 22,
                      ),
                    ),
                    title: Text(
                      tag.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '$noteCount notes',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'filter':
                            ref.read(notesProvider).setTag(tag.id);
                            Navigator.pop(context);
                            break;
                          case 'edit':
                            _showTagDialog(context, ref, tag: tag);
                            break;
                          case 'delete':
                            _deleteTag(context, ref, tag);
                            break;
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'filter',
                          child: Text('Filter by tag'),
                        ),
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      ref.read(notesProvider).setTag(tag.id);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showTagDialog(BuildContext context, WidgetRef ref, {Tag? tag}) {
    final nameCtrl = TextEditingController(text: tag?.name ?? '');
    int selectedColor = tag?.colorValue ?? AppTheme.primaryPurple.toARGB32();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(tag != null ? 'Edit Tag' : 'New Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Tag Name',
                  prefixIcon: Icon(Icons.label_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppTheme.accentColors.map((color) {
                  return GestureDetector(
                    onTap: () =>
                        setState(() => selectedColor = color.toARGB32()),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selectedColor == color.toARGB32()
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                      child: selectedColor == color.toARGB32()
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                if (tag != null) {
                  ref
                      .read(tagsProvider)
                      .updateTag(
                        tag.copyWith(
                          name: nameCtrl.text.trim(),
                          colorValue: selectedColor,
                        ),
                      );
                } else {
                  ref
                      .read(tagsProvider)
                      .addTag(
                        Tag(
                          name: nameCtrl.text.trim(),
                          colorValue: selectedColor,
                        ),
                      );
                }
                Navigator.pop(ctx);
              },
              child: Text(tag != null ? 'Save' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteTag(BuildContext context, WidgetRef ref, Tag tag) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Tag'),
        content: Text(
          'Delete "${tag.name}"? This tag will be removed from all notes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      ref.read(tagsProvider).deleteTag(tag.id);
    }
  }
}
