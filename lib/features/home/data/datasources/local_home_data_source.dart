import '../../../../core/data/demo_data.dart';
import '../../domain/entities/highlight_item.dart';

/// Offline-first data source backed by the shared [DemoData] dataset.
class LocalHomeDataSource {
  Future<List<HighlightItem>> fetchHighlights() async =>
      DemoData.buildHighlights();

  Future<List<CommunityMember>> fetchActiveMembers() async =>
      DemoData.buildActiveMembers();

  Future<HomeOverview> fetchOverview() async => DemoData.buildOverview();
}
