import 'package:material_ui/material_ui.dart';

import '../../../../core/storage/local_storage_service.dart';

/// Local-only demo authentication controller.
///
/// Uses zero network calls or external auth providers; persists the demo
/// session flag in [LocalStorageService] so logout and re-entry survive restarts.
class AuthController extends ChangeNotifier {
  AuthController({this._storage, bool initialSignedIn = false})
    : _isAuthenticated = initialSignedIn;

  final LocalStorageService? _storage;
  bool _isAuthenticated;
  bool _isLoaded = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final storage = _storage;
    if (storage != null) {
      final saved = await storage.read(StorageKeys.demoAuthSignedIn);
      if (saved is bool) {
        _isAuthenticated = saved;
      }
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> continueAsDemoUser() async {
    if (_isAuthenticated) return;
    _isAuthenticated = true;
    notifyListeners();
    await _storage?.write(StorageKeys.demoAuthSignedIn, true);
  }

  Future<void> logout() async {
    if (!_isAuthenticated) return;
    _isAuthenticated = false;
    notifyListeners();
    await _storage?.write(StorageKeys.demoAuthSignedIn, false);
  }
}
