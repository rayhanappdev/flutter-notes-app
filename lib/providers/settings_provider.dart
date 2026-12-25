import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';

/// Theme / layout / sort preferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;

  ThemeMode get themeMode => switch (_settings.themeModeIndex) {
        1 => ThemeMode.light,
        2 => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> load() async {
    _settings = await _storage.loadSettings();
    notifyListeners();
  }

  void _update(AppSettings next) {
    _settings = next;
    notifyListeners();
    _storage.saveSettings(next).catchError((Object error) {
      debugPrint('Khata BD: could not save settings: $error');
    });
  }

  void setThemeModeIndex(int index) =>
      _update(_settings.copyWith(themeModeIndex: index));
  void setLayout(NoteLayout layout) =>
      _update(_settings.copyWith(layout: layout));
  void setSort(NoteSort sort) => _update(_settings.copyWith(sort: sort));
  void setShowPreview(bool value) =>
      _update(_settings.copyWith(showPreview: value));
}
