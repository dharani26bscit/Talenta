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

  test('loads requests and counts pending items', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.filteredRequests, isNotEmpty);
    expect(controller.pendingCount, 3);
  });

  test('accepts and declines requests updating pending count', () async {
    await controller.load();
    final initialPending = controller.pendingCount;

    final pendingItems = controller.filteredRequests
        .where((r) => r.status == RequestStatus.pending)
        .toList();

    await controller.acceptRequest(pendingItems[0].id);
    expect(controller.pendingCount, initialPending - 1);

    await controller.declineRequest(pendingItems[1].id);
    expect(controller.pendingCount, initialPending - 2);

    controller.selectFilter(RequestFilter.accepted);
    expect(
      controller.filteredRequests.any((r) => r.id == pendingItems[0].id),
      isTrue,
    );

    controller.selectFilter(RequestFilter.declined);
    expect(
      controller.filteredRequests.any((r) => r.id == pendingItems[1].id),
      isTrue,
    );
  });
}
