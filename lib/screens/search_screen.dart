import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notes_provider.dart';
import '../providers/tags_provider.dart';
import '../widgets/note_card.dart';
import 'editor_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search notes, tags, folders...',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (q) => setState(() => _query = q),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body:
          _query.isEmpty
              ? _buildSuggestions(context)
              : _buildResults(context, notes),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    final theme = Theme.of(context);
    final tags = ref.watch(tagsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'QUICK FILTERS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _filterChip(context, Icons.star_rounded, 'Favorites', Colors.amber),
            _filterChip(
              context,
              Icons.checklist_rounded,
              'Checklists',
              Colors.green,
            ),
            _filterChip(context, Icons.lock_rounded, 'Locked', Colors.red),
          ],
        ),
        if (tags.allTags.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'TAGS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                tags.allTags
                    .map(
                      (tag) => ActionChip(
                        avatar: CircleAvatar(
                          backgroundColor: Color(tag.colorValue),
                          radius: 8,
                        ),
                        label: Text(tag.name),
                        onPressed: () {
                          setState(() {
                            _searchController.text = tag.name;
                            _query = tag.name;
                          });
                        },
                      ),
                    )
                    .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildResults(BuildContext context, NotesNotifier notes) {
    final theme = Theme.of(context);
    final q = _query.toLowerCase();
    final results =
        notes.allNotes
            .where(
              (n) =>
                  n.title.toLowerCase().contains(q) ||
                  n.plainText.toLowerCase().contains(q) ||
                  n.tagIds.any((id) {
                    final tag = ref.read(tagsProvider).getTag(id);
                    return tag?.name.toLowerCase().contains(q) ?? false;
                  }),
            )
            .toList();

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 60,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 16),
            Text(
              'No results for "$_query"',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final note = results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: NoteCard(
            note: note,
            isGridView: false,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
              );
            },
          ),
        );
      },
    );
  }

  Widget _filterChip(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      onPressed: () {
        setState(() {
          _searchController.text = label.toLowerCase();
          _query = label.toLowerCase();
        });
      },
    );
  }
}
