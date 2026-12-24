import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/features/notifications/data/datasources/local_notifications_data_source.dart';
import 'package:talenta/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:talenta/features/notifications/presentation/controllers/notifications_controller.dart';

void main() {
  test('loads request updates and community messages with unread count', () async {
    final controller = NotificationsController(
      NotificationsRepositoryImpl(LocalNotificationsDataSource()),
    );
    addTearDown(controller.dispose);

    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.unreadCount, 4);
    expect(controller.countForFilter(NotificationFilter.requests), 4);
    expect(controller.countForFilter(NotificationFilter.community), 4);
    expect(controller.countForFilter(NotificationFilter.all), 8);
  });

  test('toggles read/unread and marks all read persistently', () async {
    final storage = InMemoryLocalStorage();
    final first = NotificationsController(
      NotificationsRepositoryImpl(
        LocalNotificationsDataSource(storage: storage),
      ),
    );
    await first.load();

    final firstUnread = first.filteredNotifications.firstWhere((n) => !n.isRead);
    await first.markAsRead(firstUnread.id);
    expect(first.unreadCount, 3);

    await first.toggleRead(firstUnread.id);
    expect(first.unreadCount, 4);

    await first.markAllAsRead();
    expect(first.unreadCount, 0);

    // Reload from same storage and verify read state persisted.
    final second = NotificationsController(
      NotificationsRepositoryImpl(
        LocalNotificationsDataSource(storage: storage),
      ),
    );
    await second.load();
    expect(second.unreadCount, 0);

    first.dispose();
    second.dispose();
  });
}
