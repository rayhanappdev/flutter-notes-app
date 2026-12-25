/// App-wide constants for Khata BD.
class AppConstants {
  AppConstants._();

  static const String appName = 'Khata BD';
  static const String appTagline = 'Smart notes, folders & checklists';
  static const String author = 'Md Rabbi Rayhan';
  static const String version = '1.0.0';

  static const String notesFile = 'khata_notes.json';
  static const String foldersFile = 'khata_folders.json';
  static const String settingsFile = 'khata_settings.json';

  static const List<String> defaultFolders = [
    'Personal',
    'Study',
    'Work',
    'Ideas',
    'Shopping',
  ];

  static const List<String> suggestedTags = [
    'important',
    'exam',
    'office',
    'bazar',
    'idea',
    'travel',
    'family',
    'project',
  ];
}
