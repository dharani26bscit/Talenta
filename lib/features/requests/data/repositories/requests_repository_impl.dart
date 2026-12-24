import '../../domain/entities/community_request.dart';
import '../../domain/repositories/requests_repository.dart';
import '../datasources/local_requests_data_source.dart';

/// Default [RequestsRepository] backed by [LocalRequestsDataSource].
class RequestsRepositoryImpl implements RequestsRepository {
  const RequestsRepositoryImpl(this._dataSource);

  final LocalRequestsDataSource _dataSource;

  @override
  Future<List<CommunityRequest>> getRequests() => _dataSource.fetchRequests();

  @override
  Future<void> updateStatus(String requestId, RequestStatus status) =>
      _dataSource.saveStatus(requestId, status);

  @override
  Future<void> addRequest(CommunityRequest request) =>
      _dataSource.insertRequest(request);
}
