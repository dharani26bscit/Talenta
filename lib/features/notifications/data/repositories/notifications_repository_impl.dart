import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/local_notifications_data_source.dart';

/// Default [NotificationsRepository] backed by [LocalNotificationsDataSource].
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._dataSource);

  final LocalNotificationsDataSource _dataSource;

  @override
  Future<List<AppNotification>> getNotifications() =>
      _dataSource.fetchNotifications();

  @override
  Future<void> setReadIds(Set<String> readIds) =>
      _dataSource.saveReadIds(readIds);
}
