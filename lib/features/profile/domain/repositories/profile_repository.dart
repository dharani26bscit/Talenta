import '../entities/user_profile.dart';

/// Contract for reading and updating local profile preferences.
abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<void> setNotificationsEnabled(bool enabled);
}
