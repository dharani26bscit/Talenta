import '../../domain/entities/talent_item.dart';

/// Offline-first seed catalog for the Explore screen.
class LocalExploreDataSource {
  Future<List<TalentItem>> fetchItems() async {
    return const [
      TalentItem(
        id: 't1',
        title: 'Repository Pattern Guide',
        category: 'Architecture',
        description:
            'Decouple UI state from data sources with clean interface contracts.',
        author: 'Talenta Core',
        isBookmarked: true,
      ),
      TalentItem(
        id: 't2',
        title: 'Material 3 Color Tokens',
        category: 'Design',
        description:
            'Build harmonious light and dark themes from a single seed color.',
        author: 'Talenta UI',
      ),
      TalentItem(
        id: 't3',
        title: 'ChangeNotifier Best Practices',
        category: 'State',
        description:
            'Keep rebuilds minimal with ListenableBuilder and immutable entities.',
        author: 'Talenta Core',
        isBookmarked: true,
      ),
      TalentItem(
        id: 't4',
        title: 'Widget & Unit Testing Setup',
        category: 'Testing',
        description:
            'Verify controller logic and screen interactions without external mocks.',
        author: 'Talenta QA',
      ),
      TalentItem(
        id: 't5',
        title: 'Accessible Navigation Shell',
        category: 'Design',
        description:
            'Adaptive bottom navigation preserving tab state using IndexedStack.',
        author: 'Talenta UI',
      ),
      TalentItem(
        id: 't6',
        title: 'Offline-First Data Layer',
        category: 'Architecture',
        description:
            'Swap local data sources for REST or SQLite without touching widgets.',
        author: 'Talenta Core',
      ),
    ];
  }
}
