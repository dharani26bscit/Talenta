import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/features/requests/data/datasources/local_requests_data_source.dart';
import 'package:talenta/features/requests/data/repositories/requests_repository_impl.dart';
import 'package:talenta/features/requests/domain/entities/community_request.dart';
import 'package:talenta/features/requests/presentation/controllers/requests_controller.dart';

void main() {
  late RequestsController controller;

  setUp(() {
    controller = RequestsController(
      RequestsRepositoryImpl(LocalRequestsDataSource()),
    );
  });

  tearDown(() => controller.dispose());

  test('loads all 4 statuses and computes live filter counts', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.pendingCount, 3);
    expect(controller.acceptedCount, 1);
    expect(controller.rejectedCount, 1);
    expect(controller.completedCount, 1);
    expect(controller.countForFilter(RequestFilter.all), 6);
  });

  test('transitions pending -> accepted -> completed and rejected -> pending', () async {
    await controller.load();

    final pendingItems = controller.filteredRequests
        .where((r) => r.status == RequestStatus.pending)
        .toList();

    // Accept then complete the first pending request.
    await controller.acceptRequest(pendingItems[0].id);
    expect(controller.acceptedCount, 2);
    await controller.completeRequest(pendingItems[0].id);
    expect(controller.completedCount, 2);
    expect(controller.acceptedCount, 1);

    // Reject then reopen the second pending request.
    await controller.rejectRequest(pendingItems[1].id);
    expect(controller.rejectedCount, 2);
    await controller.reopenRequest(pendingItems[1].id);
    expect(controller.rejectedCount, 1);

    controller.selectFilter(RequestFilter.completed);
    expect(
      controller.filteredRequests.any((r) => r.id == pendingItems[0].id),
      isTrue,
    );
  });

  test('migrates legacy declined JSON status to rejected', () {
    final parsed = CommunityRequest.fromJson({
      'id': 'legacy_1',
      'senderName': 'Jordan Park',
      'senderRole': 'Mobile QA Lead',
      'senderInitials': 'JP',
      'type': 'mentorship',
      'message': 'Legacy request',
      'timeAgo': '2d ago',
      'status': 'declined',
    });

    expect(parsed, isNotNull);
    expect(parsed!.status, RequestStatus.rejected);
  });

  test('saves skill and provider and avoids duplicate pending requests', () async {
    await controller.load();
    final initialCount = controller.filteredRequests.length;

    await controller.createRequest(
      skillName: 'Bridal Floral Mehendi',
      providerName: 'Ananya Verma',
      type: RequestType.mentorship,
      message: 'Would love to learn mandala symmetry.',
      senderName: 'Ananya Verma',
      senderRole: 'Bridal Mehendi Artist',
    );
    expect(controller.filteredRequests.length, initialCount + 1);
    expect(controller.filteredRequests.first.skillName, 'Bridal Floral Mehendi');
    expect(controller.filteredRequests.first.providerName, 'Ananya Verma');

    // Repeating the same pending request does not add a duplicate.
    await controller.createRequest(
      skillName: 'Bridal Floral Mehendi',
      providerName: 'Ananya Verma',
      type: RequestType.mentorship,
      message: 'Duplicate attempt.',
      senderName: 'Ananya Verma',
      senderRole: 'Bridal Mehendi Artist',
    );
    expect(controller.filteredRequests.length, initialCount + 1);
  });
}
