import 'package:material_ui/material_ui.dart';

import '../../../../core/models/skill_category.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/local_search_matcher.dart';
import '../../domain/entities/highlight_item.dart';
import '../../domain/repositories/home_repository.dart';

/// Manages state, category selection, instant local search, and likes on Home.
class HomeController extends ChangeNotifier {
  HomeController(this._repository);

  final HomeRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<HighlightItem> _highlights = const [];
  List<CommunityMember> _activeMembers = const [];
  List<SkillCategory> _categories = const [];
  List<FeaturedSkill> _featuredSkills = const [];
  List<RecommendedPerson> _recommendedPeople = const [];
  HomeOverview _overview = const HomeOverview(
    activeMembers: 0,
    savedItems: 0,
    weeklyPosts: 0,
  );
  String? _selectedCategoryId;
  String _searchQuery = '';
  String? _errorMessage;

  ViewStatus get status => _status;
  List<HighlightItem> get highlights => _highlights;
  List<CommunityMember> get activeMembers => _activeMembers;
  List<SkillCategory> get categories => _categories;
  List<FeaturedSkill> get featuredSkills => _featuredSkills;
  List<RecommendedPerson> get recommendedPeople => _recommendedPeople;
  HomeOverview get overview => _overview;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  SkillCategory? get selectedCategory {
    final id = _selectedCategoryId;
    if (id == null) return null;
    return _categories.where((c) => c.id == id).firstOrNull;
  }

  List<SkillCategory> get filteredCategories {
    return _categories
        .where(
          (cat) => LocalSearchMatcher.matches(_searchQuery, [
            cat.name,
            cat.description,
          ]),
        )
        .toList(growable: false);
  }

  List<FeaturedSkill> get filteredFeaturedSkills {
    final activeCat = selectedCategory?.name.toLowerCase();

    return _featuredSkills
        .where((item) {
          if (activeCat != null &&
              item.categoryName.toLowerCase() != activeCat) {
            return false;
          }
          return LocalSearchMatcher.matches(_searchQuery, [
            item.skill.name,
            item.categoryName,
            item.skill.levelLabel,
          ]);
        })
        .toList(growable: false);
  }

  List<RecommendedPerson> get filteredRecommendedPeople {
    final activeCat = selectedCategory?.name.toLowerCase();

    return _recommendedPeople
        .where((person) {
          if (activeCat != null &&
              !person.skills.any((s) => s.toLowerCase() == activeCat)) {
            return false;
          }
          return LocalSearchMatcher.matches(_searchQuery, [
            person.name,
            person.role,
            person.company,
            ...person.skills,
          ]);
        })
        .toList(growable: false);
  }

  List<HighlightItem> get filteredHighlights {
    final activeCat = selectedCategory?.name.toLowerCase();
    return _highlights
        .where((item) {
          if (activeCat != null && item.tag.toLowerCase() != activeCat) {
            return false;
          }
          return LocalSearchMatcher.matches(_searchQuery, [
            item.title,
            item.tag,
            item.authorName,
          ]);
        })
        .toList(growable: false);
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getHighlights(),
        _repository.getActiveMembers(),
        _repository.getCategories(),
        _repository.getFeaturedSkills(),
        _repository.getRecommendedPeople(),
        _repository.getOverview(),
      ]);
      _highlights = results[0] as List<HighlightItem>;
      _activeMembers = results[1] as List<CommunityMember>;
      _categories = results[2] as List<SkillCategory>;
      _featuredSkills = results[3] as List<FeaturedSkill>;
      _recommendedPeople = results[4] as List<RecommendedPerson>;
      _overview = results[5] as HomeOverview;
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  /// Selects a category by [categoryId], or clears selection if tapped again.
  void selectCategory(String? categoryId) {
    final nextId = _selectedCategoryId == categoryId ? null : categoryId;
    if (_selectedCategoryId == nextId) return;
    _selectedCategoryId = nextId;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearchAndFilters() {
    if (_searchQuery.isEmpty && _selectedCategoryId == null) return;
    _searchQuery = '';
    _selectedCategoryId = null;
    notifyListeners();
  }

  void toggleLike(String highlightId) {
    final index = _highlights.indexWhere((item) => item.id == highlightId);
    if (index == -1) return;

    final updated = List<HighlightItem>.of(_highlights);
    final current = updated[index];
    final nextLiked = !current.isLiked;
    updated[index] = current.copyWith(
      isLiked: nextLiked,
      likes: current.likes + (nextLiked ? 1 : -1),
    );
    _highlights = updated;
    notifyListeners();
    final likedIds = _highlights
        .where((item) => item.isLiked)
        .map((item) => item.id)
        .toSet();
    _repository.setLikedIds(likedIds);
  }
}
