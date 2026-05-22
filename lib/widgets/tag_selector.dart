import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tag.dart';
import '../providers/tags_provider.dart';

class TagSelector extends ConsumerStatefulWidget {
  final List<String> selectedTagIds;
  final ValueChanged<List<String>> onTagsChanged;

  const TagSelector({
    super.key,
    required this.selectedTagIds,
    required this.onTagsChanged,
  });

  @override
  ConsumerState<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends ConsumerState<TagSelector> {
  late List<String> _selectedIds;
  final _newTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedIds = List.from(widget.selectedTagIds);
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tags = ref.watch(tagsProvider).allTags;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tags',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // New tag input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newTagController,
                  decoration: const InputDecoration(
                    hintText: 'Create new tag...',
                    prefixIcon: Icon(Icons.add_rounded),
                    isDense: true,
                  ),
                  onSubmitted: (value) => _createTag(value),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () => _createTag(_newTagController.text),
                child: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Existing tags
          if (tags.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No tags yet. Create one above!',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((tag) {
                final isSelected = _selectedIds.contains(tag.id);
                return FilterChip(
                  label: Text(tag.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedIds.add(tag.id);
                      } else {
                        _selectedIds.remove(tag.id);
                      }
                    });
                    widget.onTagsChanged(_selectedIds);
                  },
                  avatar: CircleAvatar(
                    backgroundColor: Color(tag.colorValue),
                    radius: 8,
                  ),
                  selectedColor: Color(tag.colorValue).withValues(alpha: 0.2),
                  checkmarkColor: Color(tag.colorValue),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _createTag(String name) {
    if (name.trim().isEmpty) return;
    final tag = Tag(name: name.trim());
    ref.read(tagsProvider).addTag(tag);
    _newTagController.clear();
    setState(() {
      _selectedIds.add(tag.id);
    });
    widget.onTagsChanged(_selectedIds);
  }
}
