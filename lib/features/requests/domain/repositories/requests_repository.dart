import '../entities/community_request.dart';

/// Contract for loading, creating, and updating skill requests offline.
abstract interface class RequestsRepository {
  Future<List<CommunityRequest>> getRequests();
  Future<void> updateStatus(String requestId, RequestStatus status);
  Future<void> addRequest(CommunityRequest request);
}
