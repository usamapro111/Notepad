import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_settings.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';

class SettingsNotifier extends ChangeNotifier {
  AppSettings _settings = AppSettings();

  AppSettings get settings => _settings;

  ThemeMode get themeMode {
    switch (_settings.themeMode) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Color get accentColor => Color(_settings.accentColorValue);

  ThemeData get lightTheme => AppTheme.lightTheme(accentColor);
  ThemeData get darkTheme => AppTheme.darkTheme(accentColor);

  void loadSettings() {
    _settings = DatabaseService.getSettings();
    notifyListeners();
  }

  Future<void> setThemeMode(int mode) async {
    _settings.themeMode = mode;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setAccentColor(int colorValue) async {
    _settings.accentColorValue = colorValue;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setFontFamily(String fontFamily) async {
    _settings.fontFamily = fontFamily;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleGridView() async {
    _settings.isGridView = !_settings.isGridView;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleCompactMode() async {
    _settings.isCompactMode = !_settings.isCompactMode;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setDefaultNoteColor(int color) async {
    _settings.defaultNoteColor = color;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleAutoSave() async {
    _settings.autoSaveEnabled = !_settings.autoSaveEnabled;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setSortBy(int sortBy) async {
    _settings.sortBy = sortBy;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setFontSize(double size) async {
    _settings.fontSize = size;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleSpellCheck() async {
    _settings.spellCheckEnabled = !_settings.spellCheckEnabled;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleMarkdown() async {
    _settings.markdownEnabled = !_settings.markdownEnabled;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setVaultPin(String? pin) async {
    _settings.vaultPin = pin;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleBiometric() async {
    _settings.biometricEnabled = !_settings.biometricEnabled;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await DatabaseService.saveSettings(_settings);
    notifyListeners();
  }
}

final settingsProvider = ChangeNotifierProvider<SettingsNotifier>((ref) {
  final notifier = SettingsNotifier();
  notifier.loadSettings();
  return notifier;
});
