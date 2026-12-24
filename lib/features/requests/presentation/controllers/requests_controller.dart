import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/community_request.dart';
import '../../domain/repositories/requests_repository.dart';

/// Filter options for Talenta's local request management screen.
enum RequestFilter { all, pending, accepted, rejected, completed }

extension RequestFilterLabel on RequestFilter {
  String get label => switch (this) {
    RequestFilter.all => 'All',
    RequestFilter.pending => 'Pending',
    RequestFilter.accepted => 'Accepted',
    RequestFilter.rejected => 'Rejected',
    RequestFilter.completed => 'Completed',
  };
}

/// Manages local skill requests and persists every status transition offline.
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

  int get totalCount => _requests.length;

  int get pendingCount => countForStatus(RequestStatus.pending);
  int get acceptedCount => countForStatus(RequestStatus.accepted);
  int get rejectedCount => countForStatus(RequestStatus.rejected);
  int get completedCount => countForStatus(RequestStatus.completed);

  int countForStatus(RequestStatus target) =>
      _requests.where((item) => item.status == target).length;

  int countForFilter(RequestFilter filter) => switch (filter) {
    RequestFilter.all => _requests.length,
    RequestFilter.pending => pendingCount,
    RequestFilter.accepted => acceptedCount,
    RequestFilter.rejected => rejectedCount,
    RequestFilter.completed => completedCount,
  };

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
      RequestFilter.rejected =>
        _requests
            .where((item) => item.status == RequestStatus.rejected)
            .toList(growable: false),
      RequestFilter.completed =>
        _requests
            .where((item) => item.status == RequestStatus.completed)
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

  Future<void> rejectRequest(String requestId) =>
      _updateStatus(requestId, RequestStatus.rejected);

  Future<void> completeRequest(String requestId) =>
      _updateStatus(requestId, RequestStatus.completed);

  Future<void> reopenRequest(String requestId) =>
      _updateStatus(requestId, RequestStatus.pending);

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

    final previous = _requests;
    final updated = List<CommunityRequest>.of(_requests);
    updated[index] = updated[index].copyWith(status: newStatus);

    // Update UI immediately, then persist to local storage.
    _requests = updated;
    notifyListeners();

    try {
      await _repository.updateStatus(requestId, newStatus);
    } catch (_) {
      // Roll back only if local persistence fails.
      _requests = previous;
      notifyListeners();
      rethrow;
    }
  }
}
