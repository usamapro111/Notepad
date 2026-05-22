import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../providers/folders_provider.dart';
import '../providers/tags_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/note_card.dart';
import '../widgets/sort_filter_sheet.dart';
import '../utils/constants.dart';
import 'editor_screen.dart';
import 'folders_screen.dart';
import 'tags_screen.dart';
import 'archive_screen.dart';
import 'trash_screen.dart';
import 'settings_screen.dart';
import 'templates_screen.dart';
import 'stats_screen.dart';
import 'vault_screen.dart';
import 'backup_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  late AnimationController _fabAnimController;

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final settings = ref.watch(settingsProvider);
    final isGrid = settings.settings.isGridView;

    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: _buildAppBar(context, notes),
      body: _buildBody(context, notes, isGrid),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimController,
        child: FloatingActionButton.extended(
          onPressed: () => _openEditor(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Note'),
          heroTag: 'fab_new_note',
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, NotesNotifier notes) {
    final settings = ref.watch(settingsProvider);

    if (notes.isSelectionMode) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => notes.clearSelection(),
        ),
        title: Text('${notes.selectedIds.length} selected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.select_all_rounded),
            tooltip: 'Select All',
            onPressed: () => notes.selectAll(),
          ),
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: 'Archive',
            onPressed: () {
              notes.archiveSelected();
              _showSnack('Notes archived');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete',
            onPressed: () {
              notes.deleteSelected();
              _showSnack('Notes moved to trash');
            },
          ),
        ],
      );
    }

    if (_isSearching) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            setState(() => _isSearching = false);
            _searchController.clear();
            notes.setSearchQuery('');
          },
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search notes...',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (query) => notes.setSearchQuery(query),
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () {
                _searchController.clear();
                notes.setSearchQuery('');
              },
            ),
        ],
      );
    }

    return AppBar(
      title: const Text(AppConstants.appName),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          tooltip: 'Search',
          onPressed: () => setState(() => _isSearching = true),
        ),
        IconButton(
          icon: Icon(
            settings.settings.isGridView
                ? Icons.view_list_rounded
                : Icons.grid_view_rounded,
          ),
          tooltip: settings.settings.isGridView ? 'List View' : 'Grid View',
          onPressed: () => settings.toggleGridView(),
        ),
        IconButton(
          icon: const Icon(Icons.filter_list_rounded),
          tooltip: 'Sort & Filter',
          onPressed: () => _showSortFilter(context, notes),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, NotesNotifier notes, bool isGrid) {
    final theme = Theme.of(context);
    final filteredNotes = notes.filteredNotes;

    if (filteredNotes.isEmpty) {
      return _buildEmptyState(context);
    }

    // Separate pinned and unpinned
    final pinnedNotes = filteredNotes.where((n) => n.isPinned).toList();
    final unpinnedNotes = filteredNotes.where((n) => !n.isPinned).toList();

    return RefreshIndicator(
      onRefresh: () async => notes.loadNotes(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Pinned Notes Section
          if (pinnedNotes.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Icon(
                      Icons.push_pin_rounded,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'PINNED',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildNotesList(pinnedNotes, isGrid, notes),
          ],

          // Other Notes Section
          if (unpinnedNotes.isNotEmpty) ...[
            if (pinnedNotes.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'OTHERS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            _buildNotesList(unpinnedNotes, isGrid, notes),
          ],

          // Bottom padding for FAB
          const SliverPadding(padding: EdgeInsets.only(bottom: 88)),
        ],
      ),
    );
  }

  Widget _buildNotesList(
    List<Note> notesList,
    bool isGrid,
    NotesNotifier notes,
  ) {
    if (isGrid) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childCount: notesList.length,
          itemBuilder: (context, index) {
            final note = notesList[index];
            return SizedBox(
              height: note.plainText.length > 80 ? 200 : 160,
              child: NoteCard(
                note: note,
                isGridView: true,
                isSelected: notes.selectedIds.contains(note.id),
                isSelectionMode: notes.isSelectionMode,
                onTap: () {
                  if (notes.isSelectionMode) {
                    notes.toggleSelection(note.id);
                  } else {
                    _openEditor(context, note: note);
                  }
                },
                onLongPress: () {
                  if (!notes.isSelectionMode) {
                    notes.toggleSelectionMode();
                  }
                  notes.toggleSelection(note.id);
                },
              ),
            );
          },
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final note = notesList[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: NoteCard(
              note: note,
              isGridView: false,
              isSelected: notes.selectedIds.contains(note.id),
              isSelectionMode: notes.isSelectionMode,
              onTap: () {
                if (notes.isSelectionMode) {
                  notes.toggleSelection(note.id);
                } else {
                  _openEditor(context, note: note);
                }
              },
              onLongPress: () {
                if (!notes.isSelectionMode) {
                  notes.toggleSelectionMode();
                }
                notes.toggleSelection(note.id);
              },
            ),
          );
        }, childCount: notesList.length),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.note_add_rounded,
              size: 48,
              color: theme.colorScheme.primary.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create your first note',
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    final notes = ref.watch(notesProvider);
    final folders = ref.watch(foldersProvider);
    final tags = ref.watch(tagsProvider);

    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${notes.allNotes.length} notes',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  context,
                  Icons.home_rounded,
                  'All Notes',
                  onTap: () {
                    notes.setFilter(const NoteFilter());
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.star_rounded,
                  'Favorites',
                  color: Colors.amber.shade600,
                  onTap: () {
                    notes.setFilterType(AppConstants.filterFavorites);
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.checklist_rounded,
                  'Checklists',
                  onTap: () {
                    notes.setFilterType(AppConstants.filterChecklists);
                    Navigator.pop(context);
                  },
                ),

                const Divider(height: 24),

                // Folders
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'FOLDERS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FoldersScreen(),
                            ),
                          );
                        },
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...folders.rootFolders
                    .take(5)
                    .map(
                      (folder) => _buildDrawerItem(
                        context,
                        IconData(
                          folder.iconCodePoint,
                          fontFamily: 'MaterialIcons',
                        ),
                        folder.name,
                        color: Color(folder.colorValue),
                        trailing: '${folders.getNoteCount(folder.id)}',
                        onTap: () {
                          notes.setFolder(folder.id);
                          Navigator.pop(context);
                        },
                      ),
                    ),

                const Divider(height: 24),

                // Tags
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'TAGS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TagsScreen(),
                            ),
                          );
                        },
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...tags.allTags
                    .take(5)
                    .map(
                      (tag) => _buildDrawerItem(
                        context,
                        Icons.label_rounded,
                        tag.name,
                        color: Color(tag.colorValue),
                        trailing: '${tags.getNoteCount(tag.id)}',
                        onTap: () {
                          notes.setTag(tag.id);
                          Navigator.pop(context);
                        },
                      ),
                    ),

                const Divider(height: 24),

                _buildDrawerItem(
                  context,
                  Icons.archive_outlined,
                  'Archive',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ArchiveScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.delete_outline_rounded,
                  'Trash',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TrashScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.lock_outlined,
                  'Hidden Vault',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const VaultScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.backup_outlined,
                  'Backup',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BackupScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.dashboard_customize_outlined,
                  'Templates',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TemplatesScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  Icons.bar_chart_rounded,
                  'Statistics',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StatsScreen()),
                    );
                  },
                ),

                const Divider(height: 24),

                _buildDrawerItem(
                  context,
                  Icons.settings_rounded,
                  'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    IconData icon,
    String label, {
    Color? color,
    String? trailing,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        size: 22,
        color: color ?? theme.colorScheme.onSurface.withValues(alpha: 0.6),
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      trailing:
          trailing != null
              ? Text(
                trailing,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              )
              : null,
      onTap: onTap,
    );
  }

  void _openEditor(BuildContext context, {Note? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
    ).then((_) {
      ref.read(notesProvider).loadNotes();
    });
  }

  void _showSortFilter(BuildContext context, NotesNotifier notes) {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => SortFilterSheet(
            currentSort: notes.filter.sortBy,
            currentFilter: notes.filter.filterType,
            onSortChanged: (sort) {
              notes.setSortBy(sort);
              Navigator.pop(context);
            },
            onFilterChanged: (filter) {
              notes.setFilterType(filter);
              Navigator.pop(context);
            },
          ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
