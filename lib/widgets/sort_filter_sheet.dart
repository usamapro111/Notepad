import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SortFilterSheet extends StatelessWidget {
  final int currentSort;
  final String currentFilter;
  final ValueChanged<int> onSortChanged;
  final ValueChanged<String> onFilterChanged;

  const SortFilterSheet({
    super.key,
    required this.currentSort,
    required this.currentFilter,
    required this.onSortChanged,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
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
            'Sort & Filter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 20),

          // Sort options
          Text(
            'SORT BY',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          _buildSortOption(
            context,
            'Date Modified',
            AppConstants.sortByDateModified,
            Icons.edit_calendar_rounded,
          ),
          _buildSortOption(
            context,
            'Date Created',
            AppConstants.sortByDateCreated,
            Icons.calendar_today_rounded,
          ),
          _buildSortOption(
            context,
            'Alphabetical',
            AppConstants.sortByAlphabetical,
            Icons.sort_by_alpha_rounded,
          ),
          _buildSortOption(
            context,
            'Pinned First',
            AppConstants.sortByPinnedFirst,
            Icons.push_pin_rounded,
          ),

          const SizedBox(height: 20),

          // Filter options
          Text(
            'FILTER',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                context,
                'All',
                AppConstants.filterAll,
                Icons.note_rounded,
              ),
              _buildFilterChip(
                context,
                'Notes',
                AppConstants.filterNotes,
                Icons.description_rounded,
              ),
              _buildFilterChip(
                context,
                'Checklists',
                AppConstants.filterChecklists,
                Icons.checklist_rounded,
              ),
              _buildFilterChip(
                context,
                'Locked',
                AppConstants.filterLocked,
                Icons.lock_rounded,
              ),
              _buildFilterChip(
                context,
                'Favorites',
                AppConstants.filterFavorites,
                Icons.star_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    String label,
    int value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final isSelected = currentSort == value;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(
        icon,
        size: 20,
        color:
            isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.5),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color:
              isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
        ),
      ),
      trailing:
          isSelected
              ? Icon(
                Icons.check_rounded,
                color: theme.colorScheme.primary,
                size: 20,
              )
              : null,
      onTap: () => onSortChanged(value),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final isSelected = currentFilter == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onFilterChanged(value),
      avatar: Icon(icon, size: 16),
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      checkmarkColor: theme.colorScheme.primary,
    );
  }
}
