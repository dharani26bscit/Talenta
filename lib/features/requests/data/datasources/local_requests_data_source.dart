import '../../../../core/data/demo_data.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/community_request.dart';

/// Offline-first requests data source seeded from [DemoData] and persisted
/// via [LocalStorageService].
class LocalRequestsDataSource {
  LocalRequestsDataSource({this.storage});

  final LocalStorageService? storage;
  List<CommunityRequest>? _cache;

  Future<List<CommunityRequest>> _ensureLoaded() async {
    if (_cache != null) return _cache!;

    final raw = await storage?.read(StorageKeys.skillRequests);
    if (raw is List) {
      final parsed = raw
          .map(CommunityRequest.fromJson)
          .whereType<CommunityRequest>()
          .toList();
      if (parsed.isNotEmpty) {
        _cache = parsed;
        return _cache!;
      }
    }

    _cache = List<CommunityRequest>.of(DemoData.buildRequests());
    return _cache!;
  }

  Future<void> _persist() async {
    final current = _cache;
    if (current == null) return;
    await storage?.write(
      StorageKeys.skillRequests,
      current.map((item) => item.toJson()).toList(growable: false),
    );
  }

  Future<List<CommunityRequest>> fetchRequests() async =>
      List<CommunityRequest>.unmodifiable(await _ensureLoaded());

  Future<void> saveStatus(String requestId, RequestStatus status) async {
    final list = await _ensureLoaded();
    final index = list.indexWhere((item) => item.id == requestId);
    if (index == -1) return;
    list[index] = list[index].copyWith(status: status);
    await _persist();
  }

  Future<void> insertRequest(CommunityRequest request) async {
    final list = await _ensureLoaded();
    list.insert(0, request);
    await _persist();
  }
}
