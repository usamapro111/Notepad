import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 3)
class AppSettings extends HiveObject {
  @HiveField(0)
  int themeMode; // 0=system, 1=light, 2=dark

  @HiveField(1)
  int accentColorValue;

  @HiveField(2)
  String fontFamily;

  @HiveField(3)
  bool isGridView;

  @HiveField(4)
  bool isCompactMode;

  @HiveField(5)
  int defaultNoteColor;

  @HiveField(6)
  bool autoSaveEnabled;

  @HiveField(7)
  int sortBy; // 0=dateModified, 1=dateCreated, 2=alphabetical, 3=pinnedFirst

  @HiveField(8)
  bool sortAscending;

  @HiveField(9)
  double fontSize;

  @HiveField(10)
  bool spellCheckEnabled;

  @HiveField(11)
  bool markdownEnabled;

  @HiveField(12)
  String? vaultPin;

  @HiveField(13)
  bool biometricEnabled;

  AppSettings({
    this.themeMode = 0,
    this.accentColorValue = 0xFF6C63FF,
    this.fontFamily = 'Poppins',
    this.isGridView = true,
    this.isCompactMode = false,
    this.defaultNoteColor = 0x00000000,
    this.autoSaveEnabled = true,
    this.sortBy = 0,
    this.sortAscending = false,
    this.fontSize = 16.0,
    this.spellCheckEnabled = true,
    this.markdownEnabled = false,
    this.vaultPin,
    this.biometricEnabled = false,
  });

  AppSettings copyWith({
    int? themeMode,
    int? accentColorValue,
    String? fontFamily,
    bool? isGridView,
    bool? isCompactMode,
    int? defaultNoteColor,
    bool? autoSaveEnabled,
    int? sortBy,
    bool? sortAscending,
    double? fontSize,
    bool? spellCheckEnabled,
    bool? markdownEnabled,
    String? vaultPin,
    bool? biometricEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      fontFamily: fontFamily ?? this.fontFamily,
      isGridView: isGridView ?? this.isGridView,
      isCompactMode: isCompactMode ?? this.isCompactMode,
      defaultNoteColor: defaultNoteColor ?? this.defaultNoteColor,
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
      fontSize: fontSize ?? this.fontSize,
      spellCheckEnabled: spellCheckEnabled ?? this.spellCheckEnabled,
      markdownEnabled: markdownEnabled ?? this.markdownEnabled,
      vaultPin: vaultPin ?? this.vaultPin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}
