import '../entities/app_notification.dart';

/// Contract for loading notifications and persisting read/unread state offline.
abstract interface class NotificationsRepository {
  Future<List<AppNotification>> getNotifications();
  Future<void> setReadIds(Set<String> readIds);
}
