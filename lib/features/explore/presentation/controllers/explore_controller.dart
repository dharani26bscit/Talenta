import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/local_search_matcher.dart';
import '../../domain/entities/talent_item.dart';
import '../../domain/repositories/explore_repository.dart';

/// Skill proficiency filters supported on the Explorer screen.
enum SkillLevelFilter { all, beginner, intermediate, advanced }

extension SkillLevelFilterLabel on SkillLevelFilter {
  String get label => switch (this) {
    SkillLevelFilter.all => 'All Levels',
    SkillLevelFilter.beginner => 'Beginner',
    SkillLevelFilter.intermediate => 'Intermediate',
    SkillLevelFilter.advanced => 'Advanced',
  };
}

/// Manages instant local search, category & skill-level filters, and favorites.
class ExploreController extends ChangeNotifier {
  ExploreController(this._repository);

  final ExploreRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<TalentItem> _allItems = const [];
  String _selectedCategory = AppStrings.exploreAllCategory;
  SkillLevelFilter _selectedLevel = SkillLevelFilter.all;
  String _searchQuery = '';
  String? _errorMessage;

  ViewStatus get status => _status;
  String get selectedCategory => _selectedCategory;
  SkillLevelFilter get selectedLevel => _selectedLevel;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  int get totalCount => _allItems.length;

  TalentItem? findByTitle(String title) {
    final normalized = title.trim().toLowerCase();
    return _allItems
        .where((item) => item.title.trim().toLowerCase() == normalized)
        .firstOrNull;
  }

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != AppStrings.exploreAllCategory ||
      _selectedLevel != SkillLevelFilter.all;

  int get activeFilterCount {
    var count = 0;
    if (_searchQuery.trim().isNotEmpty) count++;
    if (_selectedCategory != AppStrings.exploreAllCategory) count++;
    if (_selectedLevel != SkillLevelFilter.all) count++;
    return count;
  }

  int get bookmarkedCount =>
      _allItems.where((item) => item.isBookmarked).length;

  List<TalentItem> get favoriteItems =>
      _allItems.where((item) => item.isBookmarked).toList(growable: false);

  bool isBookmarkedByTitle(String title) =>
      findByTitle(title)?.isBookmarked ?? false;

  List<String> get categories {
    final unique = <String>{for (final item in _allItems) item.category};
    return [AppStrings.exploreAllCategory, ...unique];
  }

  List<TalentItem> get filteredItems {
    return _allItems.where((item) {
      final matchesCategory =
          _selectedCategory == AppStrings.exploreAllCategory ||
          item.category == _selectedCategory;
      if (!matchesCategory) return false;

      final matchesLevel =
          _selectedLevel == SkillLevelFilter.all ||
          item.skillLevel.toLowerCase() == _selectedLevel.label.toLowerCase();
      if (!matchesLevel) return false;

      return LocalSearchMatcher.matches(_searchQuery, [
        item.title,
        item.category,
        item.author,
        item.description,
        item.skillLevel,
        item.availability,
      ]);
    }).toList(growable: false);
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _allItems = await _repository.getItems();
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void selectLevel(SkillLevelFilter level) {
    final nextLevel = _selectedLevel == level ? SkillLevelFilter.all : level;
    if (_selectedLevel == nextLevel) return;
    _selectedLevel = nextLevel;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedCategory = AppStrings.exploreAllCategory;
    _selectedLevel = SkillLevelFilter.all;
    notifyListeners();
  }

  void toggleBookmark(String itemId) {
    final index = _allItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    final updated = List<TalentItem>.of(_allItems);
    final current = updated[index];
    updated[index] = current.copyWith(isBookmarked: !current.isBookmarked);
    _allItems = updated;
    notifyListeners();
    final favoriteIds = _allItems
        .where((item) => item.isBookmarked)
        .map((item) => item.id)
        .toSet();
    _repository.setFavoriteIds(favoriteIds);
  }
}
