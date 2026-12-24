import '../../domain/entities/talent_item.dart';

/// Offline-first seed data for community circles and resources in Discover.
class LocalExploreDataSource {
  Future<List<TalentItem>> fetchItems() async {
    return const [
      TalentItem(
        id: 't1',
        title: 'Flutter Architecture Circle',
        category: 'Engineering',
        description:
            'Share clean layering patterns, state tradeoffs, and production code reviews with mobile engineers.',
        author: 'Maya Patel',
        authorInitials: 'MP',
        memberCount: 412,
        isVerified: true,
        isBookmarked: true,
      ),
      TalentItem(
        id: 't2',
        title: 'Material 3 Design Systems',
        category: 'Design',
        description:
            'Explore modern typography, spacing tokens, and accessible blue-purple palettes built for real products.',
        author: 'Daniel Kim',
        authorInitials: 'DK',
        memberCount: 328,
        isVerified: true,
      ),
      TalentItem(
        id: 't3',
        title: 'State Management Playbook',
        category: 'Engineering',
        description:
            'Practical guides on keeping rebuilds lean with ChangeNotifier, ValueNotifier, and immutable models.',
        author: 'Sofia Rossi',
        authorInitials: 'SR',
        memberCount: 274,
        isBookmarked: true,
      ),
      TalentItem(
        id: 't4',
        title: 'Career Growth & Mentorship',
        category: 'Career',
        description:
            'Weekly peer feedback, portfolio reviews, and candid advice on stepping into senior leadership roles.',
        author: 'Liam Chen',
        authorInitials: 'LC',
        memberCount: 519,
        isVerified: true,
      ),
      TalentItem(
        id: 't5',
        title: 'Product Critique Lounge',
        category: 'Product',
        description:
            'Bring onboarding flows, retention experiments, and early prototypes for thoughtful community feedback.',
        author: 'Nadia Ali',
        authorInitials: 'NA',
        memberCount: 196,
      ),
      TalentItem(
        id: 't6',
        title: 'Testing & Release Craft',
        category: 'Engineering',
        description:
            'Reliable widget tests, CI pipelines, and rollout habits that keep Android releases calm and fast.',
        author: 'Jordan Park',
        authorInitials: 'JP',
        memberCount: 185,
      ),
    ];
  }
}
