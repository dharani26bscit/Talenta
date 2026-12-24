import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../domain/entities/talent_item.dart';
import '../../domain/repositories/explore_repository.dart';

/// Manages filtering, searching, and bookmark state for the Explore screen.
class ExploreController extends ChangeNotifier {
  ExploreController(this._repository);

  final ExploreRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<TalentItem> _allItems = const [];
  String _selectedCategory = AppStrings.exploreAllCategory;
  String _searchQuery = '';
  String? _errorMessage;

  ViewStatus get status => _status;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  int get bookmarkedCount =>
      _allItems.where((item) => item.isBookmarked).length;

  List<String> get categories {
    final unique = <String>{for (final item in _allItems) item.category};
    return [AppStrings.exploreAllCategory, ...unique];
  }

  List<TalentItem> get filteredItems {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _allItems.where((item) {
      final matchesCategory =
          _selectedCategory == AppStrings.exploreAllCategory ||
          item.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (normalizedQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery) ||
          item.description.toLowerCase().contains(normalizedQuery) ||
          item.author.toLowerCase().contains(normalizedQuery) ||
          item.skillLevel.toLowerCase().contains(normalizedQuery) ||
          item.availability.toLowerCase().contains(normalizedQuery);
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

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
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
