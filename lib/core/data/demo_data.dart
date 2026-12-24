import '../../features/explore/domain/entities/talent_item.dart';
import '../../features/home/domain/entities/highlight_item.dart';
import '../../features/requests/domain/entities/community_request.dart';
import '../models/demo_user.dart';
import '../models/skill_category.dart';

/// Raw discussion seed record linked to [DemoData.users] and [DemoData.categories].
class _DiscussionSeed {
  const _DiscussionSeed({
    required this.id,
    required this.authorId,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.likes,
    required this.comments,
    this.isLiked = false,
  });

  final String id;
  final String authorId;
  final String categoryId;
  final String title;
  final String subtitle;
  final String timeAgo;
  final int likes;
  final int comments;
  final bool isLiked;
}

/// Raw Explorer circle seed record linked to [DemoData.users] and [DemoData.categories].
class _CircleSeed {
  const _CircleSeed({
    required this.id,
    required this.hostId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.memberCount,
    this.isBookmarked = false,
  });

  final String id;
  final String hostId;
  final String categoryId;
  final String title;
  final String description;
  final int memberCount;
  final bool isBookmarked;
}

/// Raw request seed record linked to [DemoData.users] and [DemoData.skills].
class _RequestSeed {
  const _RequestSeed({
    required this.id,
    required this.senderId,
    required this.skillId,
    required this.type,
    required this.message,
    required this.timeAgo,
    this.status = RequestStatus.pending,
  });

  final String id;
  final String senderId;
  final String skillId;
  final RequestType type;
  final String message;
  final String timeAgo;
  final RequestStatus status;
}

/// Single offline source of truth for Talenta's users, skills, categories,
/// discussions, circles, and requests.
///
/// Uses pure Dart models with zero backend or Firebase dependencies.
abstract final class DemoData {
  static const String appVersion = '1.0.0';
  static const String currentUserId = 'u_alex';

  /// Realistic community members shared across Home, Explorer, Requests, and Profile.
  static const List<DemoUser> users = [
    DemoUser(
      id: 'u_alex',
      name: 'Alex Morgan',
      role: 'Senior Mobile Engineer',
      company: 'Northstar Labs',
      location: 'Austin, TX',
      email: 'alex.morgan@talenta.app',
      bio:
          'Building clean Flutter apps, sharing architecture notes, and mentoring emerging mobile developers.',
      skills: ['Flutter', 'Design Systems', 'Clean Architecture', 'Mentorship'],
      followersCount: 648,
      followingCount: 112,
      postsCount: 24,
      sessionsCompleted: 32,
      rating: 4.9,
      availability: 'Weekdays · 6–8 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_maya',
      name: 'Maya Patel',
      role: 'Staff Flutter Developer',
      company: 'Cloudbeam',
      location: 'Bengaluru, IN',
      email: 'maya.patel@talenta.app',
      bio:
          'Focused on mobile performance, modular Dart packages, and pragmatic engineering leadership.',
      skills: ['Flutter', 'Clean Architecture', 'Performance Tuning'],
      followersCount: 1420,
      followingCount: 194,
      postsCount: 58,
      sessionsCompleted: 74,
      rating: 4.9,
      availability: 'Tue & Thu · 7 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_daniel',
      name: 'Daniel Kim',
      role: 'Lead Product Designer',
      company: 'Lattice Studio',
      location: 'Seoul, KR',
      email: 'daniel.kim@talenta.app',
      bio:
          'Crafting approachable Material 3 systems, crisp typography scales, and inclusive interaction patterns.',
      skills: ['Design Systems', 'UI Architecture', 'Prototyping'],
      followersCount: 980,
      followingCount: 156,
      postsCount: 41,
      sessionsCompleted: 49,
      rating: 4.8,
      availability: 'Wed · 5–7 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_sofia',
      name: 'Sofia Rossi',
      role: 'Principal Architect',
      company: 'Veridian Tech',
      location: 'Milan, IT',
      email: 'sofia.rossi@talenta.app',
      bio:
          'Helping teams evolve codebases safely through clear boundaries, state modeling, and mentoring.',
      skills: ['Clean Architecture', 'State Management', 'Technical Writing'],
      followersCount: 1135,
      followingCount: 88,
      postsCount: 36,
      sessionsCompleted: 61,
      rating: 4.9,
      availability: 'Mon & Fri · 4 PM',
      isMentor: true,
    ),
    DemoUser(
      id: 'u_liam',
      name: 'Liam Chen',
      role: 'Director of Product',
      company: 'Kestrel AI',
      location: 'Toronto, CA',
      email: 'liam.chen@talenta.app',
      bio:
          'Guiding cross-functional teams from discovery experiments to measurable customer outcomes.',
      skills: ['Product Strategy', 'Career Growth', 'User Research'],
      followersCount: 1640,
      followingCount: 245,
      postsCount: 63,
      sessionsCompleted: 89,
      rating: 5.0,
      availability: 'Sat · 10 AM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_nadia',
      name: 'Nadia Ali',
      role: 'Senior Product Manager',
      company: 'Finpulse',
      location: 'London, UK',
      email: 'nadia.ali@talenta.app',
      bio:
          'Passionate about onboarding UX, feedback loops, and helping engineers sharpen product thinking.',
      skills: ['Product Critique', 'User Research', 'Roadmapping'],
      followersCount: 720,
      followingCount: 138,
      postsCount: 29,
      sessionsCompleted: 27,
      rating: 4.8,
      availability: 'Thu · 6 PM',
      isMentor: true,
    ),
    DemoUser(
      id: 'u_jordan',
      name: 'Jordan Park',
      role: 'Mobile QA Lead',
      company: 'Orbit Pay',
      location: 'Seattle, WA',
      email: 'jordan.park@talenta.app',
      bio:
          'Championing dependable widget tests, fast CI feedback, and calm Android release trains.',
      skills: ['Widget Testing', 'CI/CD Pipelines', 'Release Craft'],
      followersCount: 410,
      followingCount: 102,
      postsCount: 18,
      sessionsCompleted: 19,
      rating: 4.7,
      availability: 'Fri · 3–5 PM',
    ),
    DemoUser(
      id: 'u_elena',
      name: 'Elena Brooks',
      role: 'Junior Flutter Developer',
      company: 'Brightloop',
      location: 'Denver, CO',
      email: 'elena.brooks@talenta.app',
      bio:
          'Shipping my first commercial Android app with Flutter and eager to learn clean architecture habits.',
      skills: ['Flutter', 'Dart', 'State Management'],
      followersCount: 142,
      followingCount: 210,
      postsCount: 6,
      sessionsCompleted: 4,
      rating: 4.9,
      availability: 'Flexible',
    ),
    DemoUser(
      id: 'u_marcus',
      name: 'Marcus Vance',
      role: 'Product Designer',
      company: 'Craftwork',
      location: 'New York, NY',
      email: 'marcus.vance@talenta.app',
      bio:
          'Building open-source Material 3 component kits and documenting accessible color contrast workflows.',
      skills: ['Design Systems', 'Accessibility', 'Figma Tokens'],
      followersCount: 830,
      followingCount: 175,
      postsCount: 33,
      sessionsCompleted: 22,
      rating: 4.8,
      availability: 'Weekdays · 5 PM',
      isVerified: true,
    ),
    DemoUser(
      id: 'u_priya',
      name: 'Priya Nair',
      role: 'Android Tech Lead',
      company: 'Stride Health',
      location: 'San Jose, CA',
      email: 'priya.nair@talenta.app',
      bio:
          'Leading cross-platform mobile initiatives across Flutter and Kotlin with a focus on offline resilience.',
      skills: ['Flutter', 'Kotlin', 'Offline-First Sync'],
      followersCount: 1090,
      followingCount: 144,
      postsCount: 44,
      sessionsCompleted: 53,
      rating: 4.9,
      availability: 'Wed · 7 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_noah',
      name: 'Noah Alvarez',
      role: 'Design Systems Engineer',
      company: 'Waveform',
      location: 'Madrid, ES',
      email: 'noah.alvarez@talenta.app',
      bio:
          'Bridging Figma variables and Flutter ThemeData so light and dark modes stay effortlessly aligned.',
      skills: ['Design Systems', 'Flutter', 'Theming'],
      followersCount: 560,
      followingCount: 121,
      postsCount: 21,
      sessionsCompleted: 16,
      rating: 4.8,
      availability: 'Tue · 4 PM',
    ),
  ];

  /// Skill categories shared across Explorer, discussions, and member profiles.
  static const List<SkillCategory> categories = [
    SkillCategory(
      id: 'cat_eng',
      name: 'Engineering',
      description: 'Mobile architecture, Flutter, testing, and performance.',
      iconName: 'code',
      memberCount: 540,
    ),
    SkillCategory(
      id: 'cat_design',
      name: 'Design',
      description: 'Material 3 systems, typography, tokens, and UX polish.',
      iconName: 'palette',
      memberCount: 328,
    ),
    SkillCategory(
      id: 'cat_career',
      name: 'Career',
      description: 'Mentorship, portfolios, interviews, and IC leadership.',
      iconName: 'trending_up',
      memberCount: 519,
    ),
    SkillCategory(
      id: 'cat_product',
      name: 'Product',
      description: 'Critiques, onboarding flows, discovery, and strategy.',
      iconName: 'lightbulb',
      memberCount: 246,
    ),
    SkillCategory(
      id: 'cat_data',
      name: 'Data & AI',
      description: 'Applied ML features, analytics, and evaluation workflows.',
      iconName: 'auto_awesome',
      memberCount: 194,
    ),
  ];

  /// Individual skills mapped to [categories].
  static const List<SkillItem> skills = [
    SkillItem(
      id: 'sk_flutter_arch',
      categoryId: 'cat_eng',
      name: 'Flutter Clean Architecture',
      levelLabel: 'Intermediate',
      learnerCount: 412,
    ),
    SkillItem(
      id: 'sk_state_mgmt',
      categoryId: 'cat_eng',
      name: 'State Management',
      levelLabel: 'All Levels',
      learnerCount: 368,
    ),
    SkillItem(
      id: 'sk_testing',
      categoryId: 'cat_eng',
      name: 'Widget & Unit Testing',
      levelLabel: 'Intermediate',
      learnerCount: 205,
    ),
    SkillItem(
      id: 'sk_offline',
      categoryId: 'cat_eng',
      name: 'Offline-First Apps',
      levelLabel: 'Advanced',
      learnerCount: 179,
    ),
    SkillItem(
      id: 'sk_design_sys',
      categoryId: 'cat_design',
      name: 'Material 3 Design Systems',
      levelLabel: 'All Levels',
      learnerCount: 328,
    ),
    SkillItem(
      id: 'sk_typography',
      categoryId: 'cat_design',
      name: 'Typography & Hierarchy',
      levelLabel: 'Beginner',
      learnerCount: 240,
    ),
    SkillItem(
      id: 'sk_accessibility',
      categoryId: 'cat_design',
      name: 'Mobile Accessibility',
      levelLabel: 'Intermediate',
      learnerCount: 192,
    ),
    SkillItem(
      id: 'sk_mentorship',
      categoryId: 'cat_career',
      name: 'Career Growth & Mentorship',
      levelLabel: 'All Levels',
      learnerCount: 519,
    ),
    SkillItem(
      id: 'sk_ic_lead',
      categoryId: 'cat_career',
      name: 'Senior IC Leadership',
      levelLabel: 'Advanced',
      learnerCount: 264,
    ),
    SkillItem(
      id: 'sk_prod_critique',
      categoryId: 'cat_product',
      name: 'Product Critique',
      levelLabel: 'All Levels',
      learnerCount: 196,
    ),
    SkillItem(
      id: 'sk_user_research',
      categoryId: 'cat_product',
      name: 'User Research',
      levelLabel: 'Beginner',
      learnerCount: 174,
    ),
    SkillItem(
      id: 'sk_ai_ux',
      categoryId: 'cat_data',
      name: 'Applied AI UX',
      levelLabel: 'Intermediate',
      learnerCount: 188,
    ),
  ];

  static const List<_DiscussionSeed> _discussions = [
    _DiscussionSeed(
      id: 'h1',
      authorId: 'u_maya',
      categoryId: 'cat_eng',
      title: 'How our mobile team cut startup time by 40%',
      subtitle:
          'Moving to lazy dependency graphs and lighter widget trees made cold starts noticeably smoother across mid-range Android devices.',
      timeAgo: '2h ago',
      likes: 128,
      comments: 24,
    ),
    _DiscussionSeed(
      id: 'h2',
      authorId: 'u_daniel',
      categoryId: 'cat_design',
      title: 'Design tokens that actually scale with teams',
      subtitle:
          'A practical walkthrough of pairing semantic color roles with consistent corner radii and clear type hierarchies.',
      timeAgo: '5h ago',
      likes: 94,
      comments: 18,
      isLiked: true,
    ),
    _DiscussionSeed(
      id: 'h3',
      authorId: 'u_sofia',
      categoryId: 'cat_career',
      title: 'Weekly AMA: Breaking into senior IC leadership',
      subtitle:
          'Drop your questions about mentoring, technical writing, and influencing roadmap decisions without becoming a people manager.',
      timeAgo: '1d ago',
      likes: 162,
      comments: 41,
    ),
  ];

  static const List<_CircleSeed> _circles = [
    _CircleSeed(
      id: 't1',
      hostId: 'u_maya',
      categoryId: 'cat_eng',
      title: 'Flutter Architecture Circle',
      description:
          'Share clean layering patterns, state tradeoffs, and production code reviews with mobile engineers.',
      memberCount: 412,
      isBookmarked: true,
    ),
    _CircleSeed(
      id: 't2',
      hostId: 'u_daniel',
      categoryId: 'cat_design',
      title: 'Material 3 Design Systems',
      description:
          'Explore modern typography, spacing tokens, and accessible blue-purple palettes built for real products.',
      memberCount: 328,
      isBookmarked: true,
    ),
    _CircleSeed(
      id: 't3',
      hostId: 'u_sofia',
      categoryId: 'cat_eng',
      title: 'State Management Playbook',
      description:
          'Practical guides on keeping rebuilds lean with ChangeNotifier, ValueNotifier, and immutable models.',
      memberCount: 274,
    ),
    _CircleSeed(
      id: 't4',
      hostId: 'u_liam',
      categoryId: 'cat_career',
      title: 'Career Growth & Mentorship',
      description:
          'Weekly peer feedback, portfolio reviews, and candid advice on stepping into senior leadership roles.',
      memberCount: 519,
    ),
    _CircleSeed(
      id: 't5',
      hostId: 'u_nadia',
      categoryId: 'cat_product',
      title: 'Product Critique Lounge',
      description:
          'Bring onboarding flows, retention experiments, and early prototypes for thoughtful community feedback.',
      memberCount: 196,
    ),
    _CircleSeed(
      id: 't6',
      hostId: 'u_jordan',
      categoryId: 'cat_eng',
      title: 'Testing & Release Craft',
      description:
          'Reliable widget tests, CI pipelines, and rollout habits that keep Android releases calm and fast.',
      memberCount: 185,
    ),
  ];

  static const List<_RequestSeed> _requests = [
    _RequestSeed(
      id: 'r1',
      senderId: 'u_elena',
      skillId: 'sk_flutter_arch',
      type: RequestType.mentorship,
      message:
          'Hi Alex! I enjoyed your post on clean architecture and would love feedback on my first production app structure.',
      timeAgo: '15m ago',
    ),
    _RequestSeed(
      id: 'r2',
      senderId: 'u_marcus',
      skillId: 'sk_design_sys',
      type: RequestType.collaboration,
      message:
          'Working on an open-source Material 3 community kit. Interested in co-authoring the Flutter package?',
      timeAgo: '2h ago',
    ),
    _RequestSeed(
      id: 'r3',
      senderId: 'u_priya',
      skillId: 'sk_offline',
      type: RequestType.connection,
      message:
          'Great insights in the Engineering circle this week. Let us stay connected for upcoming mobile talks.',
      timeAgo: '5h ago',
    ),
    _RequestSeed(
      id: 'r4',
      senderId: 'u_noah',
      skillId: 'sk_typography',
      type: RequestType.collaboration,
      message:
          'Happy to share our token pipeline notes if you are still exploring light and dark theming patterns.',
      timeAgo: '1d ago',
      status: RequestStatus.accepted,
    ),
    _RequestSeed(
      id: 'r5',
      senderId: 'u_jordan',
      skillId: 'sk_testing',
      type: RequestType.mentorship,
      message:
          'Would you have 20 minutes next week to review our golden test setup for dark mode cards?',
      timeAgo: '3d ago',
      status: RequestStatus.declined,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Typed lookups
  // ---------------------------------------------------------------------------

  static DemoUser get currentUser => userById(currentUserId);

  static DemoUser userById(String id) =>
      users.firstWhere((user) => user.id == id);

  static SkillCategory categoryById(String id) =>
      categories.firstWhere((category) => category.id == id);

  static SkillItem skillById(String id) =>
      skills.firstWhere((skill) => skill.id == id);

  static List<SkillItem> skillsForCategory(String categoryId) => skills
      .where((skill) => skill.categoryId == categoryId)
      .toList(growable: false);

  static List<DemoUser> get mentors => users
      .where((user) => user.isMentor && user.id != currentUserId)
      .toList(growable: false);

  // ---------------------------------------------------------------------------
  // Feature projections built from the exact same shared dataset
  // ---------------------------------------------------------------------------

  static List<HighlightItem> buildHighlights() {
    return _discussions
        .map((seed) {
          final author = userById(seed.authorId);
          final category = categoryById(seed.categoryId);
          return HighlightItem(
            id: seed.id,
            title: seed.title,
            subtitle: seed.subtitle,
            tag: category.name,
            authorName: author.name,
            authorRole: author.role,
            authorInitials: author.initials,
            timeAgo: seed.timeAgo,
            likes: seed.likes,
            comments: seed.comments,
            isVerified: author.isVerified,
            isLiked: seed.isLiked,
          );
        })
        .toList(growable: false);
  }

  static List<CommunityMember> buildActiveMembers() {
    return mentors
        .take(5)
        .map(
          (user) => CommunityMember(
            id: user.id,
            name: user.firstName,
            initials: user.initials,
            role: user.skills.first,
            isVerified: user.isVerified,
          ),
        )
        .toList(growable: false);
  }

  static HomeOverview buildOverview() {
    final totalMembers = categories.fold<int>(
      0,
      (sum, category) => sum + category.memberCount,
    );
    final bookmarked = _circles.where((circle) => circle.isBookmarked).length;
    final weeklyPosts = users.fold<int>(
      0,
      (sum, user) => sum + user.postsCount,
    );

    return HomeOverview(
      activeMembers: totalMembers,
      savedItems: bookmarked,
      weeklyPosts: weeklyPosts,
    );
  }

  static List<TalentItem> buildExploreItems() {
    return _circles
        .map((seed) {
          final host = userById(seed.hostId);
          final category = categoryById(seed.categoryId);
          return TalentItem(
            id: seed.id,
            title: seed.title,
            category: category.name,
            description: seed.description,
            author: host.name,
            authorInitials: host.initials,
            memberCount: seed.memberCount,
            isVerified: host.isVerified,
            isBookmarked: seed.isBookmarked,
          );
        })
        .toList(growable: false);
  }

  static List<CommunityRequest> buildRequests() {
    return _requests
        .map((seed) {
          final sender = userById(seed.senderId);
          final skill = skillById(seed.skillId);
          return CommunityRequest(
            id: seed.id,
            senderName: sender.name,
            senderRole: '${sender.role} · ${skill.name}',
            senderInitials: sender.initials,
            type: seed.type,
            message: seed.message,
            timeAgo: seed.timeAgo,
            isVerified: sender.isVerified,
            status: seed.status,
          );
        })
        .toList(growable: false);
  }
}
