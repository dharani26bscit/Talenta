/// Keys used by offline local storage for Talenta user state.
abstract final class StorageKeys {
  static const String themeMode = 'theme_mode';
  static const String likedDiscussionIds = 'liked_discussion_ids';
  static const String favoriteCircleIds = 'favorite_circle_ids';
  static const String skillRequests = 'skill_requests';
  static const String userProfile = 'user_profile';
  static const String readNotificationIds = 'read_notification_ids';
  static const String demoAuthSignedIn = 'demo_auth_signed_in';
  static const String chatConversations = 'chat_conversations';
}

/// Minimal key-value JSON storage contract for offline-first persistence.
///
/// Backed by an app-private JSON file on Android (no storage or internet
/// permissions required) and an in-memory map in tests.
abstract interface class LocalStorageService {
  Future<Object?> read(String key);
  Future<void> write(String key, Object? value);
  Future<void> remove(String key);
  Future<void> clear();
}
