import '../entities/highlight_item.dart';

/// Contract for loading community feed data.
abstract interface class HomeRepository {
  Future<List<HighlightItem>> getHighlights();
  Future<List<CommunityMember>> getActiveMembers();
  Future<HomeOverview> getOverview();
}
