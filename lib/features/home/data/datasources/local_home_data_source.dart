import '../../../../core/data/demo_data.dart';
import '../../../../core/models/skill_category.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/highlight_item.dart';

/// Offline-first data source combining [DemoData] with persisted discussion likes.
class LocalHomeDataSource {
  LocalHomeDataSource({this.storage});

  final LocalStorageService? storage;

  Future<List<HighlightItem>> fetchHighlights() async {
    final baseItems = DemoData.buildHighlights();
    final savedLikes = await _readLikedIds();
    if (savedLikes == null) return baseItems;

    return baseItems
        .map((item) {
          final isLiked = savedLikes.contains(item.id);
          if (isLiked == item.isLiked) return item;
          final delta = isLiked ? 1 : -1;
          return item.copyWith(isLiked: isLiked, likes: item.likes + delta);
        })
        .toList(growable: false);
  }

  Future<List<CommunityMember>> fetchActiveMembers() async =>
      DemoData.buildActiveMembers();

  Future<List<SkillCategory>> fetchCategories() async => DemoData.categories;

  Future<List<FeaturedSkill>> fetchFeaturedSkills() async {
    return DemoData.skills
        .take(6)
        .map(
          (skill) => FeaturedSkill(
            skill: skill,
            categoryName: DemoData.categoryById(skill.categoryId).name,
          ),
        )
        .toList(growable: false);
  }

  Future<List<RecommendedPerson>> fetchRecommendedPeople() async =>
      DemoData.mentors;

  Future<HomeOverview> fetchOverview() async => DemoData.buildOverview();

  Future<void> saveLikedIds(Set<String> likedIds) async {
    await storage?.write(
      StorageKeys.likedDiscussionIds,
      likedIds.toList(growable: false),
    );
  }

  Future<Set<String>?> _readLikedIds() async {
    final raw = await storage?.read(StorageKeys.likedDiscussionIds);
    if (raw is List) {
      return raw.whereType<String>().toSet();
    }
    return null;
  }
}
