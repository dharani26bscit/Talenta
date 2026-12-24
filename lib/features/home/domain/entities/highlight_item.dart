import '../../../../core/models/demo_user.dart';
import '../../../../core/models/skill_category.dart';

/// Represents a trending community discussion on the Home screen.
class HighlightItem {
  const HighlightItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.authorName,
    required this.authorRole,
    required this.authorInitials,
    required this.timeAgo,
    required this.likes,
    required this.comments,
    this.isVerified = false,
    this.isLiked = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final String authorName;
  final String authorRole;
  final String authorInitials;
  final String timeAgo;
  final int likes;
  final int comments;
  final bool isVerified;
  final bool isLiked;

  HighlightItem copyWith({bool? isLiked, int? likes}) {
    return HighlightItem(
      id: id,
      title: title,
      subtitle: subtitle,
      tag: tag,
      authorName: authorName,
      authorRole: authorRole,
      authorInitials: authorInitials,
      timeAgo: timeAgo,
      likes: likes ?? this.likes,
      comments: comments,
      isVerified: isVerified,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

/// Spotlight member shown in the active community row.
class CommunityMember {
  const CommunityMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.role,
    this.isVerified = false,
  });

  final String id;
  final String name;
  final String initials;
  final String role;
  final bool isVerified;
}

/// Summary metrics shown in the Community Pulse grid.
class HomeOverview {
  const HomeOverview({
    required this.activeMembers,
    required this.savedItems,
    required this.weeklyPosts,
  });

  final int activeMembers;
  final int savedItems;
  final int weeklyPosts;
}

/// Featured skill card projection combining [SkillItem] with its category name.
class FeaturedSkill {
  const FeaturedSkill({required this.skill, required this.categoryName});

  final SkillItem skill;
  final String categoryName;
}

/// Recommended person projection backed directly by [DemoUser].
typedef RecommendedPerson = DemoUser;
