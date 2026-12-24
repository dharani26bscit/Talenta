/// Represents a curated community topic, guide, or circle in Discover.
class TalentItem {
  const TalentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.author,
    required this.authorInitials,
    required this.memberCount,
    this.isVerified = false,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String author;
  final String authorInitials;
  final int memberCount;
  final bool isVerified;
  final bool isBookmarked;

  TalentItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? author,
    String? authorInitials,
    int? memberCount,
    bool? isVerified,
    bool? isBookmarked,
  }) {
    return TalentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      author: author ?? this.author,
      authorInitials: authorInitials ?? this.authorInitials,
      memberCount: memberCount ?? this.memberCount,
      isVerified: isVerified ?? this.isVerified,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
