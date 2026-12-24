import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';

/// Filter options for the Notifications screen.
enum NotificationFilter { all, unread, requests, community }

extension NotificationFilterLabel on NotificationFilter {
  String get label => switch (this) {
    NotificationFilter.all => 'All',
    NotificationFilter.unread => 'Unread',
    NotificationFilter.requests => 'Requests',
    NotificationFilter.community => 'Community',
  };
}

/// Manages demo notifications with immediate optimistic read/unread updates
/// persisted locally via [NotificationsRepository].
class NotificationsController extends ChangeNotifier {
  NotificationsController(this._repository);

  final NotificationsRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<AppNotification> _notifications = const [];
  NotificationFilter _filter = NotificationFilter.all;
  String? _errorMessage;

  ViewStatus get status => _status;
  NotificationFilter get filter => _filter;
  String? get errorMessage => _errorMessage;

  int get unreadCount => _notifications.where((item) => !item.isRead).length;

  int countForFilter(NotificationFilter target) => switch (target) {
    NotificationFilter.all => _notifications.length,
    NotificationFilter.unread => unreadCount,
    NotificationFilter.requests =>
      _notifications
          .where((n) => n.type == NotificationType.requestUpdate)
          .length,
    NotificationFilter.community =>
      _notifications
          .where((n) => n.type == NotificationType.communityMessage)
          .length,
  };

  List<AppNotification> get filteredNotifications => switch (_filter) {
    NotificationFilter.all => _notifications,
    NotificationFilter.unread =>
      _notifications.where((n) => !n.isRead).toList(growable: false),
    NotificationFilter.requests =>
      _notifications
          .where((n) => n.type == NotificationType.requestUpdate)
          .toList(growable: false),
    NotificationFilter.community =>
      _notifications
          .where((n) => n.type == NotificationType.communityMessage)
          .toList(growable: false),
  };

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications();
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  void selectFilter(NotificationFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    await _setReadState(index, true);
  }

  Future<void> toggleRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;
    await _setReadState(index, !_notifications[index].isRead);
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;

    final previous = _notifications;
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList(growable: false);
    notifyListeners();

    try {
      await _persistReadIds();
    } catch (_) {
      _notifications = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _setReadState(int index, bool isRead) async {
    final previous = _notifications;
    final updated = List<AppNotification>.of(_notifications);
    updated[index] = updated[index].copyWith(isRead: isRead);
    _notifications = updated;
    notifyListeners();

    try {
      await _persistReadIds();
    } catch (_) {
      _notifications = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _persistReadIds() {
    final readIds = _notifications
        .where((n) => n.isRead)
        .map((n) => n.id)
        .toSet();
    return _repository.setReadIds(readIds);
  }
}
