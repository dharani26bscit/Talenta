/// Represents a skill offering displayed on the Explore screen, backed by a
/// realistic community provider profile from [DemoData].
class TalentItem {
  const TalentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.skillLevel,
    required this.availability,
    required this.author,
    required this.authorRole,
    required this.authorCompany,
    required this.authorLocation,
    required this.authorBio,
    required this.authorInitials,
    required this.authorRating,
    required this.authorSessions,
    required this.memberCount,
    this.isVerified = false,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String skillLevel;
  final String availability;
  final String author;
  final String authorRole;
  final String authorCompany;
  final String authorLocation;
  final String authorBio;
  final String authorInitials;
  final double authorRating;
  final int authorSessions;
  final int memberCount;
  final bool isVerified;
  final bool isBookmarked;

  TalentItem copyWith({bool? isBookmarked}) {
    return TalentItem(
      id: id,
      title: title,
      category: category,
      description: description,
      skillLevel: skillLevel,
      availability: availability,
      author: author,
      authorRole: authorRole,
      authorCompany: authorCompany,
      authorLocation: authorLocation,
      authorBio: authorBio,
      authorInitials: authorInitials,
      authorRating: authorRating,
      authorSessions: authorSessions,
      memberCount: memberCount,
      isVerified: isVerified,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
