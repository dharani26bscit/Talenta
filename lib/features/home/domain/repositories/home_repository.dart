import '../../../../core/models/skill_category.dart';
import '../entities/highlight_item.dart';

/// Contract for loading and persisting community Home screen data offline.
abstract interface class HomeRepository {
  Future<List<HighlightItem>> getHighlights();
  Future<List<CommunityMember>> getActiveMembers();
  Future<List<SkillCategory>> getCategories();
  Future<List<FeaturedSkill>> getFeaturedSkills();
  Future<List<RecommendedPerson>> getRecommendedPeople();
  Future<HomeOverview> getOverview();
  Future<void> setLikedIds(Set<String> likedIds);
}
