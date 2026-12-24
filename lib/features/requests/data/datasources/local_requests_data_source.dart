import '../../../../core/data/demo_data.dart';
import '../../domain/entities/community_request.dart';

/// Offline-first in-memory requests source backed by [DemoData].
class LocalRequestsDataSource {
  final List<CommunityRequest> _requests = List<CommunityRequest>.of(
    DemoData.buildRequests(),
  );

  Future<List<CommunityRequest>> fetchRequests() async =>
      List<CommunityRequest>.unmodifiable(_requests);

  Future<void> saveStatus(String requestId, RequestStatus status) async {
    final index = _requests.indexWhere((item) => item.id == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(status: status);
  }
}
