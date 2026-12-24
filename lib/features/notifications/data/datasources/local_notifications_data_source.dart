import '../../../../core/data/demo_data.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/app_notification.dart';

/// Offline-first notifications data source backed by [DemoData.users] and
/// persisted read-state IDs via [LocalStorageService].
class LocalNotificationsDataSource {
  LocalNotificationsDataSource({this.storage});

  final LocalStorageService? storage;

  List<AppNotification> _seedNotifications() {
    final elena = DemoData.userById('u_elena');
    final marcus = DemoData.userById('u_marcus');
    final maya = DemoData.userById('u_maya');
    final ananya = DemoData.userById('u_ananya');
    final sofia = DemoData.userById('u_sofia');
    final priya = DemoData.userById('u_priya');
    final arjun = DemoData.userById('u_arjun');
    final daniel = DemoData.userById('u_daniel');

    return [
      AppNotification(
        id: 'n1',
        type: NotificationType.requestUpdate,
        title: 'New mentorship request',
        message:
            '${elena.name} requested guidance on Flutter Clean Architecture.',
        senderName: elena.name,
        senderInitials: elena.initials,
        timeAgo: '15m ago',
        isVerified: elena.isVerified,
      ),
      AppNotification(
        id: 'n2',
        type: NotificationType.communityMessage,
        title: 'New tip in Coding circle',
        message:
            '${maya.name} shared notes on reducing cold-start time by 40% in Android apps.',
        senderName: maya.name,
        senderInitials: maya.initials,
        timeAgo: '1h ago',
        isVerified: maya.isVerified,
      ),
      AppNotification(
        id: 'n3',
        type: NotificationType.requestUpdate,
        title: 'Collaboration request received',
        message:
            '${marcus.name} invited you to co-author a Material 3 Design Systems kit.',
        senderName: marcus.name,
        senderInitials: marcus.initials,
        timeAgo: '2h ago',
        isVerified: marcus.isVerified,
      ),
      AppNotification(
        id: 'n4',
        type: NotificationType.communityMessage,
        title: 'Featured Mehendi walkthrough',
        message:
            '${ananya.name} posted mandala symmetry anchor steps in the Mehendi circle.',
        senderName: ananya.name,
        senderInitials: ananya.initials,
        timeAgo: '5h ago',
        isVerified: ananya.isVerified,
      ),
      AppNotification(
        id: 'n5',
        type: NotificationType.requestUpdate,
        title: 'New connection request',
        message:
            '${priya.name} would like to connect ahead of next month’s Communication meetup.',
        senderName: priya.name,
        senderInitials: priya.initials,
        timeAgo: '8h ago',
        isVerified: priya.isVerified,
        isRead: true,
      ),
      AppNotification(
        id: 'n6',
        type: NotificationType.communityMessage,
        title: 'Weekend acoustic jam sheets',
        message:
            '${arjun.name} uploaded beginner guitar chord sheets to the Music circle.',
        senderName: arjun.name,
        senderInitials: arjun.initials,
        timeAgo: '1d ago',
        isVerified: arjun.isVerified,
        isRead: true,
      ),
      AppNotification(
        id: 'n7',
        type: NotificationType.requestUpdate,
        title: 'Session marked completed',
        message:
            'Your Everyday Spice Pairing session with ${sofia.name} was marked completed.',
        senderName: sofia.name,
        senderInitials: sofia.initials,
        timeAgo: '2d ago',
        isVerified: sofia.isVerified,
        isRead: true,
      ),
      AppNotification(
        id: 'n8',
        type: NotificationType.communityMessage,
        title: 'Design feedback thread',
        message:
            '${daniel.name} replied to your comment on spacing and typography scales.',
        senderName: daniel.name,
        senderInitials: daniel.initials,
        timeAgo: '3d ago',
        isVerified: daniel.isVerified,
        isRead: true,
      ),
    ];
  }

  Future<List<AppNotification>> fetchNotifications() async {
    final base = _seedNotifications();
    final savedReadIds = await _readIds();
    if (savedReadIds == null) return base;

    return base
        .map((item) => item.copyWith(isRead: savedReadIds.contains(item.id)))
        .toList(growable: false);
  }

  Future<void> saveReadIds(Set<String> readIds) async {
    await storage?.write(
      StorageKeys.readNotificationIds,
      readIds.toList(growable: false),
    );
  }

  Future<Set<String>?> _readIds() async {
    final raw = await storage?.read(StorageKeys.readNotificationIds);
    if (raw is List) {
      return raw.whereType<String>().toSet();
    }
    return null;
  }
}
