import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/helpers.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final bool isGridView;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const NoteCard({
    super.key,
    required this.note,
    this.isGridView = true,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final noteColor = note.colorValue != 0 ? Color(note.colorValue) : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: noteColor ?? theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : noteColor != null
              ? noteColor.withValues(alpha: 0.3)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.grey.shade200),
          width: isSelected ? 2.5 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: isGridView ? _buildGridCard(context) : _buildListCard(context),
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = note.colorValue != 0
        ? Helpers.getContrastColor(Color(note.colorValue))
        : null;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row (icons)
          Row(
            children: [
              if (note.isPinned)
                Icon(
                  Icons.push_pin_rounded,
                  size: 14,
                  color:
                      textColor?.withValues(alpha: 0.6) ??
                      theme.colorScheme.primary,
                ),
              if (note.isFavorite) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Colors.amber.shade600,
                ),
              ],
              if (note.isLocked) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.lock_rounded,
                  size: 14,
                  color:
                      textColor?.withValues(alpha: 0.6) ??
                      theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ],
              const Spacer(),
              if (isSelectionMode)
                AnimatedScale(
                  scale: 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : (isDark ? Colors.white38 : Colors.grey.shade400),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Title
          if (note.title.isNotEmpty) ...[
            Text(
              note.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor ?? theme.colorScheme.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
          ],

          // Content preview
          if (!note.isLocked) ...[
            Expanded(
              child: Text(
                note.plainText.isEmpty ? 'No content' : note.plainText,
                style: TextStyle(
                  fontSize: 13,
                  color:
                      textColor?.withValues(alpha: 0.7) ??
                      theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  height: 1.4,
                ),
                maxLines: isSelectionMode ? 3 : 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else ...[
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 28,
                      color:
                          textColor?.withValues(alpha: 0.4) ??
                          theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Locked',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            textColor?.withValues(alpha: 0.4) ??
                            theme.colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Bottom info
          Row(
            children: [
              if (note.isChecklist)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.checklist_rounded,
                    size: 13,
                    color:
                        textColor?.withValues(alpha: 0.5) ??
                        theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              Expanded(
                child: Text(
                  Helpers.formatDate(note.modifiedAt),
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        textColor?.withValues(alpha: 0.5) ??
                        theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ),
              if (note.tagIds.isNotEmpty)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = note.colorValue != 0
        ? Helpers.getContrastColor(Color(note.colorValue))
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (isSelectionMode) ...[
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : (isDark ? Colors.white38 : Colors.grey.shade400),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (note.isPinned)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 14,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: textColor ?? theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (note.isFavorite)
                      Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Colors.amber.shade600,
                      ),
                    if (note.isLocked)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.lock_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (!note.isLocked)
                  Text(
                    note.plainText.isEmpty ? 'No content' : note.plainText,
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          textColor?.withValues(alpha: 0.6) ??
                          theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Text(
                    'Note is locked',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      Helpers.formatDate(note.modifiedAt),
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            textColor?.withValues(alpha: 0.4) ??
                            theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                    if (note.tagIds.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${note.tagIds.length} tag${note.tagIds.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
