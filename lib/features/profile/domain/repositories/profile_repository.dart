import '../entities/user_profile.dart';

/// Contract for reading and persisting local profile changes offline.
abstract interface class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<void> setNotificationsEnabled(bool enabled);
  Future<void> updateProfile({
    required String name,
    required String role,
    required String bio,
    List<String>? skillsOffered,
    List<String>? skillsLearning,
  });
}
