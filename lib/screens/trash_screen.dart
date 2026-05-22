import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notes_provider.dart';
import '../services/database_service.dart';
import '../widgets/note_card.dart';
import '../utils/helpers.dart';

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final deletedNotes = DatabaseService.getDeletedNotes();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash'),
        actions: [
          if (deletedNotes.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                final confirm = await Helpers.showConfirmDialog(
                  context,
                  title: 'Empty Trash',
                  message:
                      'Permanently delete all notes in trash? This cannot be undone.',
                  confirmText: 'Empty Trash',
                  isDanger: true,
                );
                if (confirm == true) {
                  await DatabaseService.emptyTrash();
                  ref.read(notesProvider).loadNotes();
                }
              },
              icon: const Icon(Icons.delete_forever_rounded, size: 18),
              label: const Text('Empty'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
        ],
      ),
      body: deletedNotes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 40,
                      color: theme.colorScheme.error.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Trash is empty',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Deleted notes will appear here for 30 days',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: theme.colorScheme.error.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Notes in trash are automatically deleted after 30 days',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.error.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: deletedNotes.length,
                    itemBuilder: (context, index) {
                      final note = deletedNotes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: NoteCard(
                          note: note,
                          isGridView: false,
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              builder: (ctx) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    leading: const Icon(Icons.restore_rounded),
                                    title: const Text('Restore'),
                                    onTap: () {
                                      ref
                                          .read(notesProvider)
                                          .restoreNote(note.id);
                                      Navigator.pop(ctx);
                                      Helpers.showSnackBar(
                                        context,
                                        'Note restored',
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.delete_forever_rounded,
                                      color: Colors.red,
                                    ),
                                    title: const Text(
                                      'Delete Permanently',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    onTap: () async {
                                      final confirm =
                                          await Helpers.showConfirmDialog(
                                            context,
                                            title: 'Delete Permanently',
                                            message: 'This cannot be undone.',
                                            confirmText: 'Delete',
                                            isDanger: true,
                                          );
                                      if (confirm == true) {
                                        ref
                                            .read(notesProvider)
                                            .permanentlyDeleteNote(note.id);
                                        if (context.mounted) Navigator.pop(ctx);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
