import '../entities/community_request.dart';

/// Contract for loading and updating community requests.
abstract interface class RequestsRepository {
  Future<List<CommunityRequest>> getRequests();
  Future<void> updateStatus(String requestId, RequestStatus status);
}
