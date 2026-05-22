import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import '../models/folder.dart';
import '../models/tag.dart';
import '../models/app_settings.dart';

class DatabaseService {
  static const String notesBox = 'notes';
  static const String foldersBox = 'folders';
  static const String tagsBox = 'tags';
  static const String settingsBox = 'settings';
  static const String settingsKey = 'app_settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();

    Hive.registerAdapter(NoteAdapter());
    Hive.registerAdapter(FolderAdapter());
    Hive.registerAdapter(TagAdapter());
    Hive.registerAdapter(AppSettingsAdapter());

    await Hive.openBox<Note>(notesBox);
    await Hive.openBox<Folder>(foldersBox);
    await Hive.openBox<Tag>(tagsBox);
    await Hive.openBox<AppSettings>(settingsBox);
  }

  // ─── Notes ───────────────────────────────────────
  static Box<Note> get _notesBox => Hive.box<Note>(notesBox);

  static List<Note> getAllNotes() => _notesBox.values.toList();

  static List<Note> getActiveNotes() => _notesBox.values
      .where((n) => !n.isDeleted && !n.isArchived && !n.isHidden)
      .toList();

  static List<Note> getArchivedNotes() =>
      _notesBox.values.where((n) => n.isArchived && !n.isDeleted).toList();

  static List<Note> getDeletedNotes() =>
      _notesBox.values.where((n) => n.isDeleted).toList();

  static List<Note> getHiddenNotes() =>
      _notesBox.values.where((n) => n.isHidden && !n.isDeleted).toList();

  static List<Note> getFavoriteNotes() => _notesBox.values
      .where((n) => n.isFavorite && !n.isDeleted && !n.isArchived)
      .toList();

  static List<Note> getNotesByFolder(String folderId) => _notesBox.values
      .where((n) => n.folderId == folderId && !n.isDeleted && !n.isArchived)
      .toList();

  static List<Note> getNotesByTag(String tagId) => _notesBox.values
      .where((n) => n.tagIds.contains(tagId) && !n.isDeleted && !n.isArchived)
      .toList();

  static Note? getNote(String id) {
    try {
      return _notesBox.values.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveNote(Note note) async {
    await _notesBox.put(note.id, note);
  }

  static Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  static Future<void> deleteNotePermanently(String id) async {
    final key = _notesBox.keys.firstWhere(
      (k) => _notesBox.get(k)?.id == id,
      orElse: () => null,
    );
    if (key != null) await _notesBox.delete(key);
  }

  static Future<void> emptyTrash() async {
    final deletedKeys = _notesBox.keys.where((k) {
      final note = _notesBox.get(k);
      return note?.isDeleted ?? false;
    }).toList();
    await _notesBox.deleteAll(deletedKeys);
  }

  // ─── Folders ─────────────────────────────────────
  static Box<Folder> get _foldersBox => Hive.box<Folder>(foldersBox);

  static List<Folder> getAllFolders() => _foldersBox.values.toList();

  static List<Folder> getRootFolders() =>
      _foldersBox.values.where((f) => f.parentId == null).toList();

  static List<Folder> getSubFolders(String parentId) =>
      _foldersBox.values.where((f) => f.parentId == parentId).toList();

  static Folder? getFolder(String id) {
    try {
      return _foldersBox.values.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveFolder(Folder folder) async {
    await _foldersBox.put(folder.id, folder);
  }

  static Future<void> deleteFolder(String id) async {
    await _foldersBox.delete(id);
    // Move notes in this folder to root
    final notes = getNotesByFolder(id);
    for (final note in notes) {
      note.folderId = null;
      await saveNote(note);
    }
    // Delete subfolders
    final subs = getSubFolders(id);
    for (final sub in subs) {
      await deleteFolder(sub.id);
    }
  }

  // ─── Tags ────────────────────────────────────────
  static Box<Tag> get _tagsBox => Hive.box<Tag>(tagsBox);

  static List<Tag> getAllTags() => _tagsBox.values.toList();

  static Tag? getTag(String id) {
    try {
      return _tagsBox.values.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveTag(Tag tag) async {
    await _tagsBox.put(tag.id, tag);
  }

  static Future<void> deleteTag(String id) async {
    await _tagsBox.delete(id);
    // Remove tag from all notes
    final notes = getAllNotes().where((n) => n.tagIds.contains(id));
    for (final note in notes) {
      note.tagIds.remove(id);
      await saveNote(note);
    }
  }

  // ─── Settings ────────────────────────────────────
  static Box<AppSettings> get _settingsBox =>
      Hive.box<AppSettings>(settingsBox);

  static AppSettings getSettings() {
    return _settingsBox.get(settingsKey) ?? AppSettings();
  }

  static Future<void> saveSettings(AppSettings settings) async {
    await _settingsBox.put(settingsKey, settings);
  }

  // ─── Backup ──────────────────────────────────────
  static Map<String, dynamic> exportAll() {
    return {
      'notes': getAllNotes()
          .map(
            (n) => {
              'id': n.id,
              'title': n.title,
              'content': n.content,
              'plainText': n.plainText,
              'createdAt': n.createdAt.toIso8601String(),
              'modifiedAt': n.modifiedAt.toIso8601String(),
              'folderId': n.folderId,
              'tagIds': n.tagIds,
              'colorValue': n.colorValue,
              'isPinned': n.isPinned,
              'isFavorite': n.isFavorite,
              'isArchived': n.isArchived,
              'isChecklist': n.isChecklist,
              'wordCount': n.wordCount,
              'characterCount': n.characterCount,
            },
          )
          .toList(),
      'folders': getAllFolders()
          .map(
            (f) => {
              'id': f.id,
              'name': f.name,
              'parentId': f.parentId,
              'colorValue': f.colorValue,
              'iconCodePoint': f.iconCodePoint,
              'sortOrder': f.sortOrder,
            },
          )
          .toList(),
      'tags': getAllTags()
          .map((t) => {'id': t.id, 'name': t.name, 'colorValue': t.colorValue})
          .toList(),
    };
  }
}
