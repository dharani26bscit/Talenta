import '../entities/highlight_item.dart';

/// Contract for loading and persisting community feed data offline.
abstract interface class HomeRepository {
  Future<List<HighlightItem>> getHighlights();
  Future<List<CommunityMember>> getActiveMembers();
  Future<HomeOverview> getOverview();
  Future<void> setLikedIds(Set<String> likedIds);
}
