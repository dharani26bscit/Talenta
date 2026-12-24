import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/community_request.dart';
import '../../domain/repositories/requests_repository.dart';

/// Filter options for the Requests screen.
enum RequestFilter { all, pending, accepted, declined }

/// Manages loading, filtering, accepting, and declining community requests.
class RequestsController extends ChangeNotifier {
  RequestsController(this._repository);

  final RequestsRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<CommunityRequest> _requests = const [];
  RequestFilter _filter = RequestFilter.all;
  String? _errorMessage;

  ViewStatus get status => _status;
  RequestFilter get filter => _filter;
  String? get errorMessage => _errorMessage;

  int get pendingCount =>
      _requests.where((item) => item.status == RequestStatus.pending).length;

  /// Returns true when a pending request already exists for this skill and
  /// provider pair (prevents accidental duplicate local requests).
  bool hasPendingRequest({
    required String skillName,
    required String providerName,
  }) {
    final skillKey = skillName.trim().toLowerCase();
    final providerKey = providerName.trim().toLowerCase();
    return _requests.any(
      (item) =>
          item.status == RequestStatus.pending &&
          item.skillName.trim().toLowerCase() == skillKey &&
          item.providerName.trim().toLowerCase() == providerKey,
    );
  }

  List<CommunityRequest> get filteredRequests {
    return switch (_filter) {
      RequestFilter.all => _requests,
      RequestFilter.pending =>
        _requests
            .where((item) => item.status == RequestStatus.pending)
            .toList(growable: false),
      RequestFilter.accepted =>
        _requests
            .where((item) => item.status == RequestStatus.accepted)
            .toList(growable: false),
      RequestFilter.declined =>
        _requests
            .where((item) => item.status == RequestStatus.declined)
            .toList(growable: false),
    };
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _repository.getRequests();
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  void selectFilter(RequestFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  Future<void> acceptRequest(String requestId) =>
      _updateStatus(requestId, RequestStatus.accepted);

  Future<void> declineRequest(String requestId) =>
      _updateStatus(requestId, RequestStatus.declined);

  Future<void> createRequest({
    required String skillName,
    required RequestType type,
    required String message,
    required String senderName,
    required String senderRole,
    String? providerName,
  }) async {
    final resolvedProvider = (providerName ?? senderName).trim();
    if (hasPendingRequest(
      skillName: skillName,
      providerName: resolvedProvider,
    )) {
      return;
    }

    final parts = senderName.trim().split(RegExp(r'\s+'));
    final initials = parts.isEmpty
        ? '?'
        : parts.length == 1
        ? parts.first[0].toUpperCase()
        : (parts.first[0] + parts.last[0]).toUpperCase();

    final request = CommunityRequest(
      id: 'req_${DateTime.now().microsecondsSinceEpoch}',
      senderName: senderName.trim(),
      senderRole: senderRole.trim(),
      senderInitials: initials,
      skillName: skillName.trim(),
      providerName: resolvedProvider,
      type: type,
      message: message.trim(),
      timeAgo: 'Just now',
    );

    await _repository.addRequest(request);
    _requests = [request, ..._requests];
    notifyListeners();
  }

  Future<void> _updateStatus(String requestId, RequestStatus newStatus) async {
    final index = _requests.indexWhere((item) => item.id == requestId);
    if (index == -1 || _requests[index].status == newStatus) return;

    await _repository.updateStatus(requestId, newStatus);
    final updated = List<CommunityRequest>.of(_requests);
    updated[index] = updated[index].copyWith(status: newStatus);
    _requests = updated;
    notifyListeners();
  }
}
