class AppConstants {
  // App Info
  static const String appName = 'Smart Notepad Pro';
  static const String appVersion = '1.0.0';

  // Hive Boxes
  static const String notesBox = 'notes';
  static const String foldersBox = 'folders';
  static const String tagsBox = 'tags';
  static const String settingsBox = 'settings';

  // Sort Options
  static const int sortByDateModified = 0;
  static const int sortByDateCreated = 1;
  static const int sortByAlphabetical = 2;
  static const int sortByPinnedFirst = 3;

  // Theme Modes
  static const int themeModeSystem = 0;
  static const int themeModeLight = 1;
  static const int themeModeDark = 2;

  // Filter Types
  static const String filterAll = 'all';
  static const String filterNotes = 'notes';
  static const String filterChecklists = 'checklists';
  static const String filterLocked = 'locked';
  static const String filterFavorites = 'favorites';

  // Recurring Types
  static const String recurringDaily = 'daily';
  static const String recurringWeekly = 'weekly';
  static const String recurringMonthly = 'monthly';

  // Reading speed (words per minute)
  static const int readingSpeed = 200;

  // Auto-save delay (milliseconds)
  static const int autoSaveDelay = 1500;

  // Trash auto-delete (days)
  static const int trashRetentionDays = 30;

  // Templates
  static const Map<String, String> templates = {
    'Meeting Notes':
        '''# Meeting Notes\n\n**Date:** \n**Attendees:** \n\n## Agenda\n- \n\n## Discussion\n\n\n## Action Items\n- [ ] \n\n## Next Steps\n''',
    'To-Do List':
        '''# To-Do List\n\n## High Priority\n- [ ] \n\n## Medium Priority\n- [ ] \n\n## Low Priority\n- [ ] \n\n## Done\n- [x] \n''',
    'Journal Entry':
        '''# Journal Entry\n\n**Date:** \n**Mood:** \n\n## Today's Highlights\n\n\n## Gratitude\n1. \n2. \n3. \n\n## Reflections\n\n\n## Tomorrow's Goals\n- \n''',
    'Shopping List':
        '''# Shopping List\n\n## Groceries\n- [ ] \n\n## Household\n- [ ] \n\n## Personal\n- [ ] \n\n## Other\n- [ ] \n''',
    'Study Notes':
        '''# Study Notes\n\n**Subject:** \n**Topic:** \n**Date:** \n\n## Key Concepts\n\n\n## Important Terms\n- **Term:** Definition\n\n## Summary\n\n\n## Questions\n- \n''',
    'Project Planner':
        '''# Project Planner\n\n**Project Name:** \n**Start Date:** \n**Deadline:** \n\n## Objectives\n1. \n\n## Milestones\n- [ ] Phase 1: \n- [ ] Phase 2: \n- [ ] Phase 3: \n\n## Resources\n- \n\n## Risks\n- \n\n## Notes\n\n''',
  };
}
