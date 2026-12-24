import '../entities/highlight_item.dart';

/// Contract for loading Home screen data.
abstract interface class HomeRepository {
  Future<List<HighlightItem>> getHighlights();
  Future<HomeOverview> getOverview();
}
