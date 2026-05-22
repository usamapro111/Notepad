import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/folder.dart';
import '../services/database_service.dart';

class FoldersNotifier extends ChangeNotifier {
  List<Folder> _folders = [];

  List<Folder> get allFolders => _folders;

  List<Folder> get rootFolders =>
      _folders.where((f) => f.parentId == null).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  List<Folder> getSubFolders(String parentId) =>
      _folders.where((f) => f.parentId == parentId).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  int getNoteCount(String folderId) =>
      DatabaseService.getNotesByFolder(folderId).length;

  void loadFolders() {
    _folders = DatabaseService.getAllFolders();
    notifyListeners();
  }

  Future<void> addFolder(Folder folder) async {
    await DatabaseService.saveFolder(folder);
    loadFolders();
  }

  Future<void> updateFolder(Folder folder) async {
    await DatabaseService.saveFolder(folder);
    loadFolders();
  }

  Future<void> deleteFolder(String id) async {
    await DatabaseService.deleteFolder(id);
    loadFolders();
  }

  Folder? getFolder(String id) {
    try {
      return _folders.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }
}

final foldersProvider = ChangeNotifierProvider<FoldersNotifier>((ref) {
  final notifier = FoldersNotifier();
  notifier.loadFolders();
  return notifier;
});
