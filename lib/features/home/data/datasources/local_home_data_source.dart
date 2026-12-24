import '../../domain/entities/highlight_item.dart';

/// Offline-first data source returning starter Home content.
class LocalHomeDataSource {
  Future<List<HighlightItem>> fetchHighlights() async {
    return const [
      HighlightItem(
        id: 'h1',
        title: 'Clean Feature Architecture',
        subtitle:
            'Each feature separates domain, data, and presentation layers.',
        tag: 'Architecture',
        iconName: 'layers',
      ),
      HighlightItem(
        id: 'h2',
        title: 'Material 3 Design System',
        subtitle:
            'Light and dark palettes driven by centralized spacing and color tokens.',
        tag: 'UI Kit',
        iconName: 'palette',
      ),
      HighlightItem(
        id: 'h3',
        title: 'Zero Extra Dependencies',
        subtitle:
            'Built with ChangeNotifier and ValueNotifier for instant offline use.',
        tag: 'State',
        iconName: 'bolt',
      ),
    ];
  }

  Future<HomeOverview> fetchOverview() async {
    return const HomeOverview(
      activeModules: 3,
      savedItems: 2,
      completionRate: 100,
    );
  }
}
