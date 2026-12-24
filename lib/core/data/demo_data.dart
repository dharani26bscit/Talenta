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

/// Raw Explorer skill offering linked to [DemoData.skills] and [DemoData.users].
class _CircleSeed {
  const _CircleSeed({
    required this.id,
    required this.hostId,
    required this.categoryId,
    required this.title,
    required this.skillLevel,
    required this.description,
    required this.memberCount,
    this.isBookmarked = false,
  });

  final String id;
  final String hostId;
  final String categoryId;
  final String title;
  final String skillLevel;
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

  /// Realistic community members across all 7 skill categories.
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
      skills: ['Coding', 'Design', 'Communication', 'Music'],
      skillsLearning: ['Photography', 'Mehendi', 'Everyday Cooking'],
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
          'Focused on mobile performance, modular Dart packages, and pragmatic coding mentorship.',
      skills: ['Coding', 'Flutter', 'Clean Architecture'],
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
          'Crafting approachable Material 3 systems, crisp typography scales, and inclusive UI design.',
      skills: ['Design', 'Design Systems', 'Typography'],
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
      id: 'u_ananya',
      name: 'Ananya Verma',
      role: 'Bridal Mehendi Artist',
      company: 'Henna Atelier',
      location: 'Jaipur, IN',
      email: 'ananya.verma@talenta.app',
      bio:
          'Teaching intricate bridal henna motifs, natural cone preparation, and clean symmetry techniques.',
      skills: ['Mehendi', 'Bridal Patterns', 'Design'],
      followersCount: 1290,
      followingCount: 132,
      postsCount: 47,
      sessionsCompleted: 66,
      rating: 5.0,
      availability: 'Sat & Sun · 11 AM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_sofia',
      name: 'Sofia Rossi',
      role: 'Chef & Culinary Mentor',
      company: 'Cucina Studio',
      location: 'Milan, IT',
      email: 'sofia.rossi@talenta.app',
      bio:
          'Sharing approachable home-cooking fundamentals, spice pairing, and quick weeknight meal prep.',
      skills: ['Cooking', 'Baking', 'Plating'],
      followersCount: 1135,
      followingCount: 88,
      postsCount: 36,
      sessionsCompleted: 61,
      rating: 4.9,
      availability: 'Mon & Fri · 4 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_liam',
      name: 'Liam Chen',
      role: 'Portrait Photographer',
      company: 'Framecraft',
      location: 'Toronto, CA',
      email: 'liam.chen@talenta.app',
      bio:
          'Helping creators master natural lighting, mobile portrait framing, and color grading.',
      skills: ['Photography', 'Lighting', 'Editing'],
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
      role: 'Public Speaking Coach',
      company: 'VoiceLab',
      location: 'London, UK',
      email: 'nadia.ali@talenta.app',
      bio:
          'Coaching confident storytelling, presentation pacing, and crisp everyday communication.',
      skills: ['Communication', 'Storytelling', 'Public Speaking'],
      followersCount: 720,
      followingCount: 138,
      postsCount: 29,
      sessionsCompleted: 27,
      rating: 4.8,
      availability: 'Thu · 6 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_arjun',
      name: 'Arjun Menon',
      role: 'Vocalist & Guitar Mentor',
      company: 'NoteCraft',
      location: 'Kochi, IN',
      email: 'arjun.menon@talenta.app',
      bio:
          'Breaking down acoustic chord progressions, ear training, and beginner vocal warmups.',
      skills: ['Music', 'Guitar', 'Vocals'],
      followersCount: 910,
      followingCount: 164,
      postsCount: 38,
      sessionsCompleted: 52,
      rating: 4.9,
      availability: 'Tue & Sun · 6 PM',
      isVerified: true,
      isMentor: true,
    ),
    DemoUser(
      id: 'u_elena',
      name: 'Elena Brooks',
      role: 'Junior Flutter Developer',
      company: 'Brightloop',
      location: 'Denver, CO',
      email: 'elena.brooks@talenta.app',
      bio:
          'Shipping my first commercial Android app with Flutter and learning clean architecture habits.',
      skills: ['Coding', 'Flutter', 'Dart'],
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
          'Building open-source Material 3 component kits and accessible color contrast workflows.',
      skills: ['Design', 'Design Systems', 'Photography'],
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
          'Leading cross-platform mobile initiatives across Flutter and Kotlin with offline resilience.',
      skills: ['Coding', 'Communication', 'Mehendi'],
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
          'Bridging Figma variables and Flutter ThemeData so light and dark modes stay aligned.',
      skills: ['Design', 'Coding', 'Music'],
      followersCount: 560,
      followingCount: 121,
      postsCount: 21,
      sessionsCompleted: 16,
      rating: 4.8,
      availability: 'Tue · 4 PM',
    ),
    DemoUser(
      id: 'u_jordan',
      name: 'Jordan Park',
      role: 'Mobile QA Lead',
      company: 'Orbit Pay',
      location: 'Seattle, WA',
      email: 'jordan.park@talenta.app',
      bio:
          'Championing dependable widget tests, fast CI feedback, and calm Android releases.',
      skills: ['Coding', 'Photography', 'Cooking'],
      followersCount: 410,
      followingCount: 102,
      postsCount: 18,
      sessionsCompleted: 19,
      rating: 4.7,
      availability: 'Fri · 3–5 PM',
    ),
  ];

  /// The 7 core skill categories requested for Talenta.
  static const List<SkillCategory> categories = [
    SkillCategory(
      id: 'cat_coding',
      name: 'Coding',
      description: 'Flutter, Dart, clean architecture, and testing craft.',
      iconName: 'code',
      memberCount: 540,
    ),
    SkillCategory(
      id: 'cat_design',
      name: 'Design',
      description: 'Material 3 systems, typography, color, and UI craft.',
      iconName: 'palette',
      memberCount: 382,
    ),
    SkillCategory(
      id: 'cat_cooking',
      name: 'Cooking',
      description: 'Home recipes, baking basics, flavor pairing, and plating.',
      iconName: 'restaurant',
      memberCount: 294,
    ),
    SkillCategory(
      id: 'cat_photography',
      name: 'Photography',
      description: 'Framing, natural lighting, portraits, and color grading.',
      iconName: 'camera',
      memberCount: 318,
    ),
    SkillCategory(
      id: 'cat_mehendi',
      name: 'Mehendi',
      description: 'Floral motifs, bridal henna, cone flow, and symmetry.',
      iconName: 'spa',
      memberCount: 276,
    ),
    SkillCategory(
      id: 'cat_communication',
      name: 'Communication',
      description: 'Public speaking, storytelling, pitching, and clarity.',
      iconName: 'voice',
      memberCount: 415,
    ),
    SkillCategory(
      id: 'cat_music',
      name: 'Music',
      description: 'Guitar chords, vocals, rhythm, and ear training.',
      iconName: 'music',
      memberCount: 334,
    ),
  ];

  /// Individual skills mapped across all 7 [categories].
  static const List<SkillItem> skills = [
    SkillItem(
      id: 'sk_flutter_arch',
      categoryId: 'cat_coding',
      name: 'Flutter Clean Architecture',
      levelLabel: 'Intermediate',
      learnerCount: 412,
    ),
    SkillItem(
      id: 'sk_testing',
      categoryId: 'cat_coding',
      name: 'Widget & Unit Testing',
      levelLabel: 'Intermediate',
      learnerCount: 205,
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
      id: 'sk_home_cooking',
      categoryId: 'cat_cooking',
      name: 'Everyday Spice Pairing',
      levelLabel: 'Beginner',
      learnerCount: 264,
    ),
    SkillItem(
      id: 'sk_mobile_photo',
      categoryId: 'cat_photography',
      name: 'Natural Light Portraits',
      levelLabel: 'All Levels',
      learnerCount: 291,
    ),
    SkillItem(
      id: 'sk_bridal_mehendi',
      categoryId: 'cat_mehendi',
      name: 'Bridal Floral Mehendi',
      levelLabel: 'Intermediate',
      learnerCount: 248,
    ),
    SkillItem(
      id: 'sk_public_speaking',
      categoryId: 'cat_communication',
      name: 'Confident Storytelling',
      levelLabel: 'All Levels',
      learnerCount: 372,
    ),
    SkillItem(
      id: 'sk_acoustic_guitar',
      categoryId: 'cat_music',
      name: 'Acoustic Guitar Basics',
      levelLabel: 'Beginner',
      learnerCount: 306,
    ),
    SkillItem(
      id: 'sk_vocal_warmup',
      categoryId: 'cat_music',
      name: 'Vocal Control & Rhythm',
      levelLabel: 'Intermediate',
      learnerCount: 198,
    ),
    SkillItem(
      id: 'sk_perf_tuning',
      categoryId: 'cat_coding',
      name: 'Flutter Performance Tuning',
      levelLabel: 'Advanced',
      learnerCount: 184,
    ),
    SkillItem(
      id: 'sk_color_grading',
      categoryId: 'cat_photography',
      name: 'Editorial Color Grading',
      levelLabel: 'Advanced',
      learnerCount: 162,
    ),
  ];

  static const List<_DiscussionSeed> _discussions = [
    _DiscussionSeed(
      id: 'h1',
      authorId: 'u_maya',
      categoryId: 'cat_coding',
      title: 'How our mobile team cut startup time by 40%',
      subtitle:
          'Moving to lazy dependency graphs and lighter widget trees made cold starts noticeably smoother on Android devices.',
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
      authorId: 'u_ananya',
      categoryId: 'cat_mehendi',
      title: 'Tips for ultra-clean mandala symmetry on hands',
      subtitle:
          'Start with light anchor dots around the center ring before committing to dense lotus shading and fine borders.',
      timeAgo: '8h ago',
      likes: 146,
      comments: 31,
    ),
    _DiscussionSeed(
      id: 'h4',
      authorId: 'u_sofia',
      categoryId: 'cat_cooking',
      title: 'Three quick sauces that transform weeknight bowls',
      subtitle:
          'Balancing acidity, toasted garlic, and fresh herbs takes less than five minutes and elevates everyday meals.',
      timeAgo: '1d ago',
      likes: 112,
      comments: 19,
    ),
  ];

  static const List<_CircleSeed> _circles = [
    _CircleSeed(
      id: 't1',
      hostId: 'u_maya',
      categoryId: 'cat_coding',
      title: 'Flutter Clean Architecture',
      skillLevel: 'Intermediate',
      description:
          'Hands-on guidance on modular layering, state tradeoffs, and maintainable mobile codebases.',
      memberCount: 412,
      isBookmarked: true,
    ),
    _CircleSeed(
      id: 't2',
      hostId: 'u_daniel',
      categoryId: 'cat_design',
      title: 'Material 3 Design Systems',
      skillLevel: 'All Levels',
      description:
          'Learn modern typography scales, spacing tokens, and accessible blue-purple palettes.',
      memberCount: 328,
      isBookmarked: true,
    ),
    _CircleSeed(
      id: 't3',
      hostId: 'u_sofia',
      categoryId: 'cat_cooking',
      title: 'Everyday Spice Pairing',
      skillLevel: 'Beginner',
      description:
          'Build flavor confidence with balanced weeknight sauces, knife basics, and fresh plating.',
      memberCount: 294,
    ),
    _CircleSeed(
      id: 't4',
      hostId: 'u_liam',
      categoryId: 'cat_photography',
      title: 'Natural Light Portraits',
      skillLevel: 'All Levels',
      description:
          'Master mobile framing, golden-hour portraits, and clean color grading without heavy gear.',
      memberCount: 318,
    ),
    _CircleSeed(
      id: 't5',
      hostId: 'u_ananya',
      categoryId: 'cat_mehendi',
      title: 'Bridal Floral Mehendi',
      skillLevel: 'Intermediate',
      description:
          'Practice Arabic vines, mandala symmetry, natural henna paste flow, and fine borders.',
      memberCount: 276,
    ),
    _CircleSeed(
      id: 't6',
      hostId: 'u_nadia',
      categoryId: 'cat_communication',
      title: 'Confident Storytelling',
      skillLevel: 'All Levels',
      description:
          'Sharpen presentations, interview answers, and concise speaking with constructive feedback.',
      memberCount: 415,
    ),
    _CircleSeed(
      id: 't7',
      hostId: 'u_arjun',
      categoryId: 'cat_music',
      title: 'Acoustic Guitar Basics',
      skillLevel: 'Beginner',
      description:
          'Learn chord progressions, smooth strumming grooves, ear training, and vocal warmups.',
      memberCount: 334,
    ),
    _CircleSeed(
      id: 't8',
      hostId: 'u_jordan',
      categoryId: 'cat_coding',
      title: 'Widget & Unit Testing',
      skillLevel: 'Intermediate',
      description:
          'Write calm, reliable Flutter tests and fast release checks for production Android apps.',
      memberCount: 205,
    ),
    _CircleSeed(
      id: 't9',
      hostId: 'u_noah',
      categoryId: 'cat_design',
      title: 'Typography & Hierarchy',
      skillLevel: 'Beginner',
      description:
          'Structure readable screens with disciplined spacing, contrast, and responsive font ramps.',
      memberCount: 240,
    ),
    _CircleSeed(
      id: 't10',
      hostId: 'u_priya',
      categoryId: 'cat_coding',
      title: 'Flutter Performance Tuning',
      skillLevel: 'Advanced',
      description:
          'Profile frame budgets, trim unnecessary rebuilds, and optimize startup on mid-range Android devices.',
      memberCount: 184,
    ),
    _CircleSeed(
      id: 't11',
      hostId: 'u_liam',
      categoryId: 'cat_photography',
      title: 'Editorial Color Grading',
      skillLevel: 'Advanced',
      description:
          'Craft cohesive film-inspired color palettes, skin-tone balance, and moody portrait retouching.',
      memberCount: 162,
    ),
    _CircleSeed(
      id: 't12',
      hostId: 'u_nadia',
      categoryId: 'cat_communication',
      title: 'Executive Pitch Coaching',
      skillLevel: 'Advanced',
      description:
          'Lead high-stakes demos, board updates, and sharp Q&A sessions with calm authority.',
      memberCount: 148,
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
      skillId: 'sk_public_speaking',
      type: RequestType.connection,
      message:
          'Loved your talk notes in the Communication circle. Let us connect before next month’s community meetup.',
      timeAgo: '5h ago',
    ),
    _RequestSeed(
      id: 'r4',
      senderId: 'u_noah',
      skillId: 'sk_acoustic_guitar',
      type: RequestType.collaboration,
      message:
          'Putting together a casual acoustic jam checklist for the Music circle — happy to share the chord sheets!',
      timeAgo: '1d ago',
      status: RequestStatus.accepted,
    ),
    _RequestSeed(
      id: 'r5',
      senderId: 'u_jordan',
      skillId: 'sk_mobile_photo',
      type: RequestType.mentorship,
      message:
          'Would you have 20 minutes next week to review my evening street photography shots?',
      timeAgo: '3d ago',
      status: RequestStatus.rejected,
    ),
    _RequestSeed(
      id: 'r6',
      senderId: 'u_sofia',
      skillId: 'sk_home_cooking',
      type: RequestType.mentorship,
      message:
          'Thanks for the spice pairing walkthrough! Those three quick sauces worked brilliantly.',
      timeAgo: '1w ago',
      status: RequestStatus.completed,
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
            skillLevel: seed.skillLevel,
            availability: host.availability,
            author: host.name,
            authorRole: host.role,
            authorCompany: host.company,
            authorLocation: host.location,
            authorBio: host.bio,
            authorInitials: host.initials,
            authorRating: host.rating,
            authorSessions: host.sessionsCompleted,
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
            senderRole: sender.role,
            senderInitials: sender.initials,
            skillName: skill.name,
            providerName: sender.name,
            isProvider: sender.isMentor,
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
