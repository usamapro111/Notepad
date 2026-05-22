import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tag.dart';
import '../services/database_service.dart';

class TagsNotifier extends ChangeNotifier {
  List<Tag> _tags = [];

  List<Tag> get allTags => _tags;

  int getNoteCount(String tagId) => DatabaseService.getNotesByTag(tagId).length;

  void loadTags() {
    _tags = DatabaseService.getAllTags();
    notifyListeners();
  }

  Future<void> addTag(Tag tag) async {
    await DatabaseService.saveTag(tag);
    loadTags();
  }

  Future<void> updateTag(Tag tag) async {
    await DatabaseService.saveTag(tag);
    loadTags();
  }

  Future<void> deleteTag(String id) async {
    await DatabaseService.deleteTag(id);
    loadTags();
  }

  Tag? getTag(String id) {
    try {
      return _tags.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}

final tagsProvider = ChangeNotifierProvider<TagsNotifier>((ref) {
  final notifier = TagsNotifier();
  notifier.loadTags();
  return notifier;
});
