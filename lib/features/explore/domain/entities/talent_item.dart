/// Represents a catalog item displayed in the Explore tab.
class TalentItem {
  const TalentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.author,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String author;
  final bool isBookmarked;

  TalentItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? author,
    bool? isBookmarked,
  }) {
    return TalentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      author: author ?? this.author,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
