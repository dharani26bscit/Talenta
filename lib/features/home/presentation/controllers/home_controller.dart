import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/highlight_item.dart';
import '../../domain/repositories/home_repository.dart';

/// Manages state for the Home screen.
class HomeController extends ChangeNotifier {
  HomeController(this._repository);

  final HomeRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<HighlightItem> _highlights = const [];
  HomeOverview _overview = const HomeOverview(
    activeModules: 0,
    savedItems: 0,
    completionRate: 0,
  );
  String? _errorMessage;

  ViewStatus get status => _status;
  List<HighlightItem> get highlights => _highlights;
  HomeOverview get overview => _overview;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getHighlights(),
        _repository.getOverview(),
      ]);
      _highlights = results[0] as List<HighlightItem>;
      _overview = results[1] as HomeOverview;
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }
}
