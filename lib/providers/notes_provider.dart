import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

// ─── Filter State ──────────────────────────────────
class NoteFilter {
  final String searchQuery;
  final String filterType;
  final String? selectedFolderId;
  final String? selectedTagId;
  final int sortBy;
  final bool sortAscending;

  const NoteFilter({
    this.searchQuery = '',
    this.filterType = AppConstants.filterAll,
    this.selectedFolderId,
    this.selectedTagId,
    this.sortBy = AppConstants.sortByDateModified,
    this.sortAscending = false,
  });

  NoteFilter copyWith({
    String? searchQuery,
    String? filterType,
    String? selectedFolderId,
    String? selectedTagId,
    int? sortBy,
    bool? sortAscending,
    bool clearFolder = false,
    bool clearTag = false,
  }) {
    return NoteFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
      selectedFolderId: clearFolder
          ? null
          : (selectedFolderId ?? this.selectedFolderId),
      selectedTagId: clearTag ? null : (selectedTagId ?? this.selectedTagId),
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }
}

// ─── Notes Notifier ────────────────────────────────
class NotesNotifier extends ChangeNotifier {
  List<Note> _notes = [];
  NoteFilter _filter = const NoteFilter();
  final Set<String> _selectedIds = {};
  bool _isSelectionMode = false;

  List<Note> get allNotes => _notes;
  NoteFilter get filter => _filter;
  Set<String> get selectedIds => _selectedIds;
  bool get isSelectionMode => _isSelectionMode;

  List<Note> get filteredNotes {
    var filtered = List<Note>.from(_notes);

    // Apply filter type
    switch (_filter.filterType) {
      case AppConstants.filterChecklists:
        filtered = filtered.where((n) => n.isChecklist).toList();
        break;
      case AppConstants.filterLocked:
        filtered = filtered.where((n) => n.isLocked).toList();
        break;
      case AppConstants.filterFavorites:
        filtered = filtered.where((n) => n.isFavorite).toList();
        break;
      case AppConstants.filterNotes:
        filtered = filtered.where((n) => !n.isChecklist).toList();
        break;
    }

    // Filter by folder
    if (_filter.selectedFolderId != null) {
      filtered = filtered
          .where((n) => n.folderId == _filter.selectedFolderId)
          .toList();
    }

    // Filter by tag
    if (_filter.selectedTagId != null) {
      filtered = filtered
          .where((n) => n.tagIds.contains(_filter.selectedTagId))
          .toList();
    }

    // Search
    if (_filter.searchQuery.isNotEmpty) {
      final query = _filter.searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (n) =>
                n.title.toLowerCase().contains(query) ||
                n.plainText.toLowerCase().contains(query),
          )
          .toList();
    }

    // Sort
    switch (_filter.sortBy) {
      case AppConstants.sortByDateCreated:
        filtered.sort(
          (a, b) => _filter.sortAscending
              ? a.createdAt.compareTo(b.createdAt)
              : b.createdAt.compareTo(a.createdAt),
        );
        break;
      case AppConstants.sortByAlphabetical:
        filtered.sort(
          (a, b) => _filter.sortAscending
              ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
              : b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
        break;
      case AppConstants.sortByPinnedFirst:
        filtered.sort((a, b) {
          if (a.isPinned && !b.isPinned) return -1;
          if (!a.isPinned && b.isPinned) return 1;
          return b.modifiedAt.compareTo(a.modifiedAt);
        });
        break;
      default: // sortByDateModified
        filtered.sort(
          (a, b) => _filter.sortAscending
              ? a.modifiedAt.compareTo(b.modifiedAt)
              : b.modifiedAt.compareTo(a.modifiedAt),
        );
    }

    return filtered;
  }

  List<Note> get recentNotes {
    final active = List<Note>.from(_notes);
    active.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return active.take(5).toList();
  }

  void loadNotes() {
    _notes = DatabaseService.getActiveNotes();
    notifyListeners();
  }

  void setFilter(NoteFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _filter = _filter.copyWith(searchQuery: query);
    notifyListeners();
  }

  void setFilterType(String type) {
    _filter = _filter.copyWith(filterType: type);
    notifyListeners();
  }

  void setSortBy(int sortBy) {
    _filter = _filter.copyWith(sortBy: sortBy);
    notifyListeners();
  }

  void setFolder(String? folderId) {
    _filter = _filter.copyWith(
      selectedFolderId: folderId,
      clearFolder: folderId == null,
    );
    notifyListeners();
  }

  void setTag(String? tagId) {
    _filter = _filter.copyWith(selectedTagId: tagId, clearTag: tagId == null);
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    await DatabaseService.saveNote(note);
    loadNotes();
  }

  Future<void> updateNote(Note note) async {
    await DatabaseService.saveNote(note);
    loadNotes();
  }

  Future<void> deleteNote(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isDeleted: true, deletedAt: DateTime.now());
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> archiveNote(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isArchived: true);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> unarchiveNote(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isArchived: false);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> togglePin(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isPinned: !note.isPinned);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> toggleFavorite(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isFavorite: !note.isFavorite);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> setNoteColor(String id, int colorValue) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(colorValue: colorValue);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> moveToFolder(String noteId, String? folderId) async {
    final note = DatabaseService.getNote(noteId);
    if (note != null) {
      final updated = note.copyWith(folderId: folderId);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> duplicateNote(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final duplicate = Note(
        title: '${note.title} (Copy)',
        content: note.content,
        plainText: note.plainText,
        folderId: note.folderId,
        tagIds: List.from(note.tagIds),
        colorValue: note.colorValue,
        isChecklist: note.isChecklist,
        wordCount: note.wordCount,
        characterCount: note.characterCount,
      );
      await DatabaseService.saveNote(duplicate);
      loadNotes();
    }
  }

  Future<void> restoreNote(String id) async {
    final note = DatabaseService.getNote(id);
    if (note != null) {
      final updated = note.copyWith(isDeleted: false);
      await DatabaseService.saveNote(updated);
      loadNotes();
    }
  }

  Future<void> permanentlyDeleteNote(String id) async {
    await DatabaseService.deleteNotePermanently(id);
    loadNotes();
  }

  // Selection mode
  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) _selectedIds.clear();
    notifyListeners();
  }

  void toggleSelection(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    if (_selectedIds.isEmpty) _isSelectionMode = false;
    notifyListeners();
  }

  void selectAll() {
    _selectedIds.addAll(filteredNotes.map((n) => n.id));
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  Future<void> deleteSelected() async {
    for (final id in _selectedIds) {
      await deleteNote(id);
    }
    clearSelection();
  }

  Future<void> archiveSelected() async {
    for (final id in _selectedIds) {
      await archiveNote(id);
    }
    clearSelection();
  }

  Future<void> moveSelectedToFolder(String? folderId) async {
    for (final id in _selectedIds) {
      await moveToFolder(id, folderId);
    }
    clearSelection();
  }
}

// ─── Provider ──────────────────────────────────────
final notesProvider = ChangeNotifierProvider<NotesNotifier>((ref) {
  final notifier = NotesNotifier();
  notifier.loadNotes();
  return notifier;
});
