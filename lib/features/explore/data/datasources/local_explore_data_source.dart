import '../../../../core/data/demo_data.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/talent_item.dart';

/// Offline-first Explorer data source combining [DemoData] with saved favorites.
class LocalExploreDataSource {
  LocalExploreDataSource({this.storage});

  final LocalStorageService? storage;

  Future<List<TalentItem>> fetchItems() async {
    final baseItems = DemoData.buildExploreItems();
    final savedFavorites = await _readFavoriteIds();
    if (savedFavorites == null) return baseItems;

    return baseItems
        .map(
          (item) => item.copyWith(isBookmarked: savedFavorites.contains(item.id)),
        )
        .toList(growable: false);
  }

  Future<void> saveFavoriteIds(Set<String> favoriteIds) async {
    await storage?.write(
      StorageKeys.favoriteCircleIds,
      favoriteIds.toList(growable: false),
    );
  }

  Future<Set<String>?> _readFavoriteIds() async {
    final raw = await storage?.read(StorageKeys.favoriteCircleIds);
    if (raw is List) {
      return raw.whereType<String>().toSet();
    }
    return null;
  }
}
