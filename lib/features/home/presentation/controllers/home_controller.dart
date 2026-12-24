import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/highlight_item.dart';
import '../../domain/repositories/home_repository.dart';

/// Manages state and interactions for the community Feed screen.
class HomeController extends ChangeNotifier {
  HomeController(this._repository);

  final HomeRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<HighlightItem> _highlights = const [];
  List<CommunityMember> _activeMembers = const [];
  HomeOverview _overview = const HomeOverview(
    activeMembers: 0,
    savedItems: 0,
    weeklyPosts: 0,
  );
  String? _errorMessage;

  ViewStatus get status => _status;
  List<HighlightItem> get highlights => _highlights;
  List<CommunityMember> get activeMembers => _activeMembers;
  HomeOverview get overview => _overview;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getHighlights(),
        _repository.getActiveMembers(),
        _repository.getOverview(),
      ]);
      _highlights = results[0] as List<HighlightItem>;
      _activeMembers = results[1] as List<CommunityMember>;
      _overview = results[2] as HomeOverview;
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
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
