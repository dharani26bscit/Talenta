/// Represents a featured highlight displayed on the Home screen.
class HighlightItem {
  const HighlightItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.iconName,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final String iconName;
}

/// Summary metrics shown in the Home quick overview grid.
class HomeOverview {
  const HomeOverview({
    required this.activeModules,
    required this.savedItems,
    required this.completionRate,
  });

  final int activeModules;
  final int savedItems;
  final int completionRate;
}
