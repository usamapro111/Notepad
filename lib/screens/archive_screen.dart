import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import '../services/database_service.dart';
import '../widgets/note_card.dart';
import '../utils/helpers.dart';
import 'editor_screen.dart';

class ArchiveScreen extends ConsumerWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final archivedNotes = DatabaseService.getArchivedNotes();

    return Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: archivedNotes.isEmpty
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
                      Icons.archive_outlined,
                      size: 40,
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No archived notes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Archived notes will appear here',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: archivedNotes.length,
              itemBuilder: (context, index) {
                final note = archivedNotes[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Dismissible(
                    key: Key(note.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.delete_rounded,
                        color: Colors.white,
                      ),
                    ),
                    confirmDismiss: (_) async {
                      return await Helpers.showConfirmDialog(
                        context,
                        title: 'Delete Note',
                        message: 'Move this note to trash?',
                        confirmText: 'Delete',
                        isDanger: true,
                      );
                    },
                    onDismissed: (_) =>
                        ref.read(notesProvider).deleteNote(note.id),
                    child: NoteCard(
                      note: note,
                      isGridView: false,
                      onTap: () {
                        _showNoteOptions(context, ref, note);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showNoteOptions(BuildContext context, WidgetRef ref, Note note) {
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
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.unarchive_rounded),
            title: const Text('Unarchive'),
            onTap: () {
              ref.read(notesProvider).unarchiveNote(note.id);
              Navigator.pop(ctx);
              Helpers.showSnackBar(context, 'Note unarchived');
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit_rounded),
            title: const Text('Edit'),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.red,
            ),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              ref.read(notesProvider).deleteNote(note.id);
              Navigator.pop(ctx);
              Helpers.showSnackBar(context, 'Note moved to trash');
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
