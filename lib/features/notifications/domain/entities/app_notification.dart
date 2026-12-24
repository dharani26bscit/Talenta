/// Category of a local notification in Talenta.
enum NotificationType { requestUpdate, communityMessage }

/// Represents a demo request update or community message notification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.senderName,
    required this.senderInitials,
    required this.timeAgo,
    this.isVerified = false,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final String senderName;
  final String senderInitials;
  final String timeAgo;
  final bool isVerified;
  final bool isRead;

  String get typeLabel => switch (type) {
    NotificationType.requestUpdate => 'Request Update',
    NotificationType.communityMessage => 'Community',
  };

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      senderName: senderName,
      senderInitials: senderInitials,
      timeAgo: timeAgo,
      isVerified: isVerified,
      isRead: isRead ?? this.isRead,
    );
  }
}
