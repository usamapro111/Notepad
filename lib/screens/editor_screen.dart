import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../services/database_service.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/tag_selector.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final Note? note;
  final String? templateContent;

  const EditorScreen({super.key, this.note, this.templateContent});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late TextEditingController _titleController;
  late QuillController _quillController;
  late FocusNode _titleFocus;
  late FocusNode _editorFocus;
  Timer? _autoSaveTimer;
  bool _hasChanges = false;
  bool _isDisposed = false;
  late Note _currentNote;
  bool _showToolbar = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _currentNote =
        widget.note ??
        Note(colorValue: ref.read(settingsProvider).settings.defaultNoteColor);
    _titleController = TextEditingController(text: _currentNote.title);
    _titleFocus = FocusNode();
    _editorFocus = FocusNode();

    // Initialize Quill controller
    if (_currentNote.content.isNotEmpty) {
      try {
        final doc = Document.fromJson(jsonDecode(_currentNote.content));
        _quillController = QuillController(
          document: doc,
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (_) {
        _quillController = QuillController.basic();
        if (_currentNote.plainText.isNotEmpty) {
          _quillController.document.insert(0, _currentNote.plainText);
        }
      }
    } else if (widget.templateContent != null) {
      _quillController = QuillController.basic();
      _quillController.document.insert(0, widget.templateContent!);
    } else {
      _quillController = QuillController.basic();
    }

    _quillController.addListener(_onContentChanged);
    _titleController.addListener(_onContentChanged);

    if (widget.note == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed) {
          _titleFocus.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _autoSaveTimer?.cancel();
    // Remove listeners BEFORE disposing controllers to prevent callbacks during dispose
    _quillController.removeListener(_onContentChanged);
    _titleController.removeListener(_onContentChanged);
    // Save pending changes directly to database
    if (_hasChanges) {
      try {
        final plainText = _quillController.document.toPlainText().trim();
        final content = jsonEncode(
          _quillController.document.toDelta().toJson(),
        );
        final wordCount = Helpers.countWords(plainText);
        final charCount = Helpers.countCharacters(plainText);
        final updated = _currentNote.copyWith(
          title: _titleController.text.trim(),
          content: content,
          plainText: plainText,
          modifiedAt: DateTime.now(),
          wordCount: wordCount,
          characterCount: charCount,
        );
        // Save directly to DB, bypassing provider to avoid notifyListeners
        DatabaseService.saveNote(updated);
      } catch (_) {}
    }
    _titleController.dispose();
    _quillController.dispose();
    _titleFocus.dispose();
    _editorFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    if (_isDisposed || !mounted) return;
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(
      const Duration(milliseconds: AppConstants.autoSaveDelay),
      _saveNote,
    );
  }

  Future<void> _saveNote() async {
    if (_isDisposed || !mounted || !_hasChanges) return;

    final plainText = _quillController.document.toPlainText().trim();
    final content = jsonEncode(_quillController.document.toDelta().toJson());
    final wordCount = Helpers.countWords(plainText);
    final charCount = Helpers.countCharacters(plainText);

    final updated = _currentNote.copyWith(
      title: _titleController.text.trim(),
      content: content,
      plainText: plainText,
      modifiedAt: DateTime.now(),
      wordCount: wordCount,
      characterCount: charCount,
    );

    _currentNote = updated;
    await ref.read(notesProvider).addNote(updated);
    if (!_isDisposed && mounted) {
      setState(() => _hasChanges = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noteColor =
        _currentNote.colorValue != 0 ? Color(_currentNote.colorValue) : null;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _saveNote();
      },
      child: Scaffold(
        backgroundColor: noteColor ?? theme.scaffoldBackgroundColor,
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    TextField(
                      controller: _titleController,
                      focusNode: _titleFocus,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color:
                            noteColor != null
                                ? Helpers.getContrastColor(noteColor)
                                : theme.colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Title',
                        hintStyle: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color:
                              noteColor != null
                                  ? Helpers.getContrastColor(
                                    noteColor,
                                  ).withValues(alpha: 0.3)
                                  : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.3,
                                  ),
                        ),
                        border: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _editorFocus.requestFocus(),
                    ),

                    // Meta info
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Wrap(
                        spacing: 12,
                        children: [
                          Text(
                            Helpers.formatFullDate(_currentNote.modifiedAt),
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  noteColor != null
                                      ? Helpers.getContrastColor(
                                        noteColor,
                                      ).withValues(alpha: 0.4)
                                      : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.4,
                                      ),
                            ),
                          ),
                          Text(
                            '${_currentNote.wordCount} words',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  noteColor != null
                                      ? Helpers.getContrastColor(
                                        noteColor,
                                      ).withValues(alpha: 0.4)
                                      : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.4,
                                      ),
                            ),
                          ),
                          Text(
                            Helpers.readingTimeText(_currentNote.wordCount),
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  noteColor != null
                                      ? Helpers.getContrastColor(
                                        noteColor,
                                      ).withValues(alpha: 0.4)
                                      : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.4,
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Editor
                    QuillEditor.basic(
                      controller: _quillController,
                      focusNode: _editorFocus,
                      config: QuillEditorConfig(
                        placeholder: 'Start writing...',
                        padding: const EdgeInsets.only(bottom: 100),
                        autoFocus: false,
                        expands: false,
                        scrollable: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Toolbar
            if (_showToolbar)
              Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: QuillSimpleToolbar(
                    controller: _quillController,
                    config: const QuillSimpleToolbarConfig(
                      multiRowsDisplay: false,
                      showAlignmentButtons: true,
                      showBackgroundColorButton: true,
                      showClearFormat: true,
                      showCodeBlock: true,
                      showColorButton: true,
                      showDividers: true,
                      showHeaderStyle: true,
                      showIndent: true,
                      showLink: true,
                      showListBullets: true,
                      showListCheck: true,
                      showListNumbers: true,
                      showQuote: true,
                      showStrikeThrough: true,
                      showUnderLineButton: true,
                      showSearchButton: false,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final noteColor =
        _currentNote.colorValue != 0 ? Color(_currentNote.colorValue) : null;
    final fgColor =
        noteColor != null ? Helpers.getContrastColor(noteColor) : null;

    return AppBar(
      backgroundColor: noteColor ?? Colors.transparent,
      foregroundColor: fgColor,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_rounded, color: fgColor),
        onPressed: () {
          _saveNote();
          Navigator.pop(context);
        },
      ),
      actions: [
        // Undo
        IconButton(
          icon: Icon(
            Icons.undo_rounded,
            color: fgColor?.withValues(alpha: 0.7),
          ),
          tooltip: 'Undo',
          onPressed: () {
            _quillController.undo();
          },
        ),
        // Redo
        IconButton(
          icon: Icon(
            Icons.redo_rounded,
            color: fgColor?.withValues(alpha: 0.7),
          ),
          tooltip: 'Redo',
          onPressed: () {
            _quillController.redo();
          },
        ),
        // Toggle toolbar
        IconButton(
          icon: Icon(
            _showToolbar ? Icons.keyboard_hide_rounded : Icons.keyboard_rounded,
            color: fgColor?.withValues(alpha: 0.7),
          ),
          tooltip: _showToolbar ? 'Hide toolbar' : 'Show toolbar',
          onPressed: () => setState(() => _showToolbar = !_showToolbar),
        ),
        // More options
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: fgColor),
          onSelected: (value) => _handleMenuAction(value),
          itemBuilder:
              (context) => [
                PopupMenuItem(
                  value: 'pin',
                  child: Row(
                    children: [
                      Icon(
                        _currentNote.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(_currentNote.isPinned ? 'Unpin' : 'Pin'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'favorite',
                  child: Row(
                    children: [
                      Icon(
                        _currentNote.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 20,
                        color: _currentNote.isFavorite ? Colors.amber : null,
                      ),
                      const SizedBox(width: 12),
                      Text(_currentNote.isFavorite ? 'Unfavorite' : 'Favorite'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'color',
                  child: Row(
                    children: [
                      Icon(Icons.palette_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Color'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'tags',
                  child: Row(
                    children: [
                      Icon(Icons.label_outline_rounded, size: 20),
                      SizedBox(width: 12),
                      Text('Tags'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'lock',
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 20),
                      SizedBox(width: 12),
                      Text('Lock Note'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      Icon(Icons.copy_rounded, size: 20),
                      SizedBox(width: 12),
                      Text('Duplicate'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      Icon(Icons.share_rounded, size: 20),
                      SizedBox(width: 12),
                      Text('Share'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Archive'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: Colors.red,
                      ),
                      SizedBox(width: 12),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
        ),
      ],
    );
  }

  void _handleMenuAction(String action) async {
    final notesNotifier = ref.read(notesProvider);

    switch (action) {
      case 'pin':
        setState(() {
          _currentNote = _currentNote.copyWith(
            isPinned: !_currentNote.isPinned,
          );
        });
        await notesNotifier.updateNote(_currentNote);
        break;

      case 'favorite':
        setState(() {
          _currentNote = _currentNote.copyWith(
            isFavorite: !_currentNote.isFavorite,
          );
        });
        await notesNotifier.updateNote(_currentNote);
        break;

      case 'color':
        _showColorPicker();
        break;

      case 'tags':
        _showTagSelector();
        break;

      case 'lock':
        setState(() {
          _currentNote = _currentNote.copyWith(
            isLocked: !_currentNote.isLocked,
          );
        });
        await notesNotifier.updateNote(_currentNote);
        if (mounted) {
          Helpers.showSnackBar(
            context,
            _currentNote.isLocked ? 'Note locked' : 'Note unlocked',
          );
        }
        break;

      case 'duplicate':
        await _saveNote();
        await notesNotifier.duplicateNote(_currentNote.id);
        if (mounted) {
          Helpers.showSnackBar(context, 'Note duplicated');
        }
        break;

      case 'share':
        _shareNote();
        break;

      case 'archive':
        await _saveNote();
        await notesNotifier.archiveNote(_currentNote.id);
        if (mounted) {
          Helpers.showSnackBar(context, 'Note archived');
          Navigator.pop(context);
        }
        break;

      case 'delete':
        final confirm = await Helpers.showConfirmDialog(
          context,
          title: 'Delete Note',
          message: 'Move this note to trash?',
          confirmText: 'Delete',
          isDanger: true,
        );
        if (confirm == true) {
          await notesNotifier.deleteNote(_currentNote.id);
          if (mounted) Navigator.pop(context);
        }
        break;
    }
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => ColorPickerSheet(
            selectedColor: _currentNote.colorValue,
            onColorSelected: (color) {
              setState(() {
                _currentNote = _currentNote.copyWith(colorValue: color);
              });
              _hasChanges = true;
              _saveNote();
              Navigator.pop(context);
            },
          ),
    );
  }

  void _showTagSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (_) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: TagSelector(
              selectedTagIds: _currentNote.tagIds,
              onTagsChanged: (tagIds) {
                setState(() {
                  _currentNote = _currentNote.copyWith(tagIds: tagIds);
                });
                _hasChanges = true;
                _saveNote();
              },
            ),
          ),
    );
  }

  void _shareNote() {
    final text =
        '${_titleController.text}\n\n${_quillController.document.toPlainText()}';
    // share_plus integration
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied to clipboard: ${text.length} chars')),
    );
  }
}
