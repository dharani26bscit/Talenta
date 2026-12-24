import 'package:material_ui/material_ui.dart';

import '../storage/local_storage_service.dart';

/// Holds and persists the active [ThemeMode] for the application.
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeMode initialMode = ThemeMode.system, this._storage})
    : _themeMode = initialMode;

  final LocalStorageService? _storage;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    final storage = _storage;
    if (storage == null) return;

    final saved = await storage.read(StorageKeys.themeMode);
    if (saved is String) {
      final parsed = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (parsed != null && parsed != _themeMode) {
        _themeMode = parsed;
        notifyListeners();
      }
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _storage?.write(StorageKeys.themeMode, mode.name);
  }
}
