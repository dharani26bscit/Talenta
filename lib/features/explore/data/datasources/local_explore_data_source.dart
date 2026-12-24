import '../../../../core/data/demo_data.dart';
import '../../domain/entities/talent_item.dart';

/// Offline-first Explorer data source backed by the shared [DemoData] dataset.
class LocalExploreDataSource {
  Future<List<TalentItem>> fetchItems() async => DemoData.buildExploreItems();
}
