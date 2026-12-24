import '../../domain/entities/highlight_item.dart';

/// Offline-first data source returning curated community feed content.
class LocalHomeDataSource {
  Future<List<HighlightItem>> fetchHighlights() async {
    return const [
      HighlightItem(
        id: 'h1',
        title: 'How our mobile team cut startup time by 40%',
        subtitle:
            'Moving to lazy dependency graphs and lighter widget trees made cold starts noticeably smoother across mid-range Android devices.',
        tag: 'Engineering',
        authorName: 'Maya Patel',
        authorRole: 'Staff Flutter Dev',
        authorInitials: 'MP',
        timeAgo: '2h ago',
        likes: 128,
        comments: 24,
        isVerified: true,
      ),
      HighlightItem(
        id: 'h2',
        title: 'Design tokens that actually scale with teams',
        subtitle:
            'A practical walkthrough of pairing semantic color roles with consistent corner radii and clear type hierarchies.',
        tag: 'Design Systems',
        authorName: 'Daniel Kim',
        authorRole: 'Lead Product Designer',
        authorInitials: 'DK',
        timeAgo: '5h ago',
        likes: 94,
        comments: 18,
        isVerified: true,
        isLiked: true,
      ),
      HighlightItem(
        id: 'h3',
        title: 'Weekly AMA: Breaking into senior IC leadership',
        subtitle:
            'Drop your questions about mentoring, technical writing, and influencing roadmap decisions without becoming a people manager.',
        tag: 'Career',
        authorName: 'Sofia Rossi',
        authorRole: 'Principal Architect',
        authorInitials: 'SR',
        timeAgo: '1d ago',
        likes: 162,
        comments: 41,
      ),
    ];
  }

  Future<List<CommunityMember>> fetchActiveMembers() async {
    return const [
      CommunityMember(
        id: 'm1',
        name: 'Maya',
        initials: 'MP',
        role: 'Flutter',
        isVerified: true,
      ),
      CommunityMember(
        id: 'm2',
        name: 'Daniel',
        initials: 'DK',
        role: 'Design',
        isVerified: true,
      ),
      CommunityMember(
        id: 'm3',
        name: 'Sofia',
        initials: 'SR',
        role: 'Arch',
      ),
      CommunityMember(
        id: 'm4',
        name: 'Liam',
        initials: 'LC',
        role: 'Product',
        isVerified: true,
      ),
      CommunityMember(
        id: 'm5',
        name: 'Nadia',
        initials: 'NA',
        role: 'Mobile',
      ),
    ];
  }

  Future<HomeOverview> fetchOverview() async {
    return const HomeOverview(
      activeMembers: 1280,
      savedItems: 2,
      weeklyPosts: 86,
    );
  }
}
