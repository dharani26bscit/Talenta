import '../../../../core/models/skill_category.dart';
import '../../domain/entities/highlight_item.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/local_home_data_source.dart';

/// Default [HomeRepository] backed by [LocalHomeDataSource].
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final LocalHomeDataSource _dataSource;

  @override
  Future<List<HighlightItem>> getHighlights() => _dataSource.fetchHighlights();

  @override
  Future<List<CommunityMember>> getActiveMembers() =>
      _dataSource.fetchActiveMembers();

  @override
  Future<List<SkillCategory>> getCategories() => _dataSource.fetchCategories();

  @override
  Future<List<FeaturedSkill>> getFeaturedSkills() =>
      _dataSource.fetchFeaturedSkills();

  @override
  Future<List<RecommendedPerson>> getRecommendedPeople() =>
      _dataSource.fetchRecommendedPeople();

  @override
  Future<HomeOverview> getOverview() => _dataSource.fetchOverview();

  @override
  Future<void> setLikedIds(Set<String> likedIds) =>
      _dataSource.saveLikedIds(likedIds);
}
