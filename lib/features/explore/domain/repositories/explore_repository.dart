import '../entities/talent_item.dart';

/// Contract for browsing and persisting favorite Explorer circles offline.
abstract interface class ExploreRepository {
  Future<List<TalentItem>> getItems();
  Future<void> setFavoriteIds(Set<String> favoriteIds);
}
