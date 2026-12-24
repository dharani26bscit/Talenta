import 'local_storage_service.dart';

/// Fast in-memory [LocalStorageService] used in unit and widget tests.
class InMemoryLocalStorage implements LocalStorageService {
  InMemoryLocalStorage([Map<String, Object?>? seed])
    : _store = seed != null ? Map<String, Object?>.from(seed) : {};

  final Map<String, Object?> _store;

  @override
  Future<Object?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, Object? value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
