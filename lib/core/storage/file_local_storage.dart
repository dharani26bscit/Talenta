import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'local_storage_service.dart';

/// Stores Talenta user preferences, favorites, profile edits, chat history,
/// notifications, auth state, and skill requests as an atomic JSON file inside
/// the app-private documents directory.
///
/// Uses zero Android runtime permissions.
class FileLocalStorage implements LocalStorageService {
  FileLocalStorage({
    this.fileName = 'talenta_local_state.json',
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationDocumentsDirectory;

  final String fileName;
  final Future<Directory> Function() _directoryProvider;

  Map<String, Object?>? _cache;
  File? _file;

  Future<File?> _resolveFile() async {
    if (_file != null) return _file;
    try {
      final directory = await _directoryProvider();
      _file = File('${directory.path}${Platform.pathSeparator}$fileName');
      return _file;
    } catch (_) {
      // Gracefully operate in memory if platform channels are unavailable.
      return null;
    }
  }

  Future<Map<String, Object?>> _ensureLoaded() async {
    if (_cache != null) return _cache!;

    final file = await _resolveFile();
    if (file == null || !await file.exists()) {
      _cache = <String, Object?>{};
      return _cache!;
    }

    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cache = Map<String, Object?>.from(decoded);
      } else {
        _cache = <String, Object?>{};
      }
    } catch (_) {
      // Recover safely from corrupted JSON without crashing the app.
      _cache = <String, Object?>{};
    }
    return _cache!;
  }

  Future<void> _flush() async {
    final file = await _resolveFile();
    final cache = _cache;
    if (file == null || cache == null) return;

    try {
      final tempFile = File('${file.path}.tmp');
      await tempFile.writeAsString(jsonEncode(cache), flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (_) {
      // Keep the updated in-memory cache so the app stays responsive offline.
    }
  }

  @override
  Future<Object?> read(String key) async {
    final store = await _ensureLoaded();
    return store[key];
  }

  @override
  Future<void> write(String key, Object? value) async {
    final store = await _ensureLoaded();
    store[key] = value;
    await _flush();
  }

  @override
  Future<void> remove(String key) async {
    final store = await _ensureLoaded();
    if (!store.containsKey(key)) return;
    store.remove(key);
    await _flush();
  }

  @override
  Future<void> clear() async {
    _cache = <String, Object?>{};
    final file = await _resolveFile();
    if (file != null && await file.exists()) {
      try {
        await file.delete();
      } catch (_) {
        // Ignore deletion errors during cleanup.
      }
    }
  }
}
