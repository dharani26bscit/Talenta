import '../entities/talent_item.dart';

/// Contract for browsing and bookmarking Explore catalog items.
abstract interface class ExploreRepository {
  Future<List<TalentItem>> getItems();
}
