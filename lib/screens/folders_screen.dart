import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/folder.dart';
import '../providers/folders_provider.dart';
import '../providers/notes_provider.dart';
import '../utils/theme.dart';

class FoldersScreen extends ConsumerStatefulWidget {
  const FoldersScreen({super.key});

  @override
  ConsumerState<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends ConsumerState<FoldersScreen> {
  @override
  Widget build(BuildContext context) {
    final folders = ref.watch(foldersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: 'New Folder',
            onPressed: () => _showFolderDialog(context),
          ),
        ],
      ),
      body:
          folders.rootFolders.isEmpty
              ? _buildEmpty(context)
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: folders.rootFolders.length,
                itemBuilder: (context, index) {
                  final folder = folders.rootFolders[index];
                  return _buildFolderTile(context, folder, folders);
                },
              ),
    );
  }

  Widget _buildFolderTile(
    BuildContext context,
    Folder folder,
    FoldersNotifier foldersNotifier,
  ) {
    final theme = Theme.of(context);
    final subFolders = foldersNotifier.getSubFolders(folder.id);
    final noteCount = foldersNotifier.getNoteCount(folder.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(folder.colorValue).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            IconData(folder.iconCodePoint, fontFamily: 'MaterialIcons'),
            color: Color(folder.colorValue),
            size: 22,
          ),
        ),
        title: Text(
          folder.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$noteCount notes',
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.add_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => _showFolderDialog(context, parentId: folder.id),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, size: 20),
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _showFolderDialog(context, folder: folder);
                    break;
                  case 'delete':
                    _deleteFolder(folder);
                    break;
                }
              },
              itemBuilder:
                  (_) => const [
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
          ],
        ),
        children: [
          if (subFolders.isNotEmpty)
            ...subFolders.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(left: 24),
                child: _buildFolderTile(context, sub, foldersNotifier),
              ),
            ),
          // Show notes in this folder
          ListTile(
            dense: true,
            leading: const Icon(Icons.open_in_new_rounded, size: 18),
            title: const Text(
              'View notes in folder',
              style: TextStyle(fontSize: 13),
            ),
            onTap: () {
              ref.read(notesProvider).setFolder(folder.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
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
              Icons.folder_open_rounded,
              size: 40,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No folders yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create folders to organize your notes',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _showFolderDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Folder'),
          ),
        ],
      ),
    );
  }

  void _showFolderDialog(
    BuildContext context, {
    Folder? folder,
    String? parentId,
  }) {
    final nameController = TextEditingController(text: folder?.name ?? '');
    int selectedColor = folder?.colorValue ?? AppTheme.primaryPurple.toARGB32();

    showDialog(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setDialogState) => AlertDialog(
                  title: Text(folder != null ? 'Edit Folder' : 'New Folder'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Folder Name',
                          prefixIcon: Icon(Icons.folder_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            AppTheme.accentColors.map((color) {
                              return GestureDetector(
                                onTap:
                                    () => setDialogState(
                                      () => selectedColor = color.toARGB32(),
                                    ),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border:
                                        selectedColor == color.toARGB32()
                                            ? Border.all(
                                              color: Colors.white,
                                              width: 3,
                                            )
                                            : null,
                                    boxShadow:
                                        selectedColor == color.toARGB32()
                                            ? [
                                              BoxShadow(
                                                color: color.withValues(
                                                  alpha: 0.4,
                                                ),
                                                blurRadius: 8,
                                              ),
                                            ]
                                            : null,
                                  ),
                                  child:
                                      selectedColor == color.toARGB32()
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
                        if (nameController.text.trim().isEmpty) return;
                        if (folder != null) {
                          ref
                              .read(foldersProvider)
                              .updateFolder(
                                folder.copyWith(
                                  name: nameController.text.trim(),
                                  colorValue: selectedColor,
                                ),
                              );
                        } else {
                          ref
                              .read(foldersProvider)
                              .addFolder(
                                Folder(
                                  name: nameController.text.trim(),
                                  parentId: parentId,
                                  colorValue: selectedColor,
                                ),
                              );
                        }
                        Navigator.pop(ctx);
                      },
                      child: Text(folder != null ? 'Save' : 'Create'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _deleteFolder(Folder folder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Folder'),
            content: Text(
              'Delete "${folder.name}"? Notes in this folder will be moved to root.',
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
      ref.read(foldersProvider).deleteFolder(folder.id);
    }
  }
}
