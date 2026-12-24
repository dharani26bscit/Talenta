import '../../domain/entities/talent_item.dart';
import '../../domain/repositories/explore_repository.dart';
import '../datasources/local_explore_data_source.dart';

/// Default [ExploreRepository] backed by [LocalExploreDataSource].
class ExploreRepositoryImpl implements ExploreRepository {
  const ExploreRepositoryImpl(this._dataSource);

  final LocalExploreDataSource _dataSource;

  @override
  Future<List<TalentItem>> getItems() => _dataSource.fetchItems();

  @override
  Future<void> setFavoriteIds(Set<String> favoriteIds) =>
      _dataSource.saveFavoriteIds(favoriteIds);
}
