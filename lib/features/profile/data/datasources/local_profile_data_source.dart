import '../../../../core/data/demo_data.dart';
import '../../domain/entities/user_profile.dart';

/// Offline-first in-memory profile data source backed by [DemoData.currentUser].
class LocalProfileDataSource {
  UserProfile _profile = _fromDemoUser();

  static UserProfile _fromDemoUser() {
    final user = DemoData.currentUser;
    return UserProfile(
      name: user.name,
      role: user.role,
      email: user.email,
      bio: user.bio,
      appVersion: DemoData.appVersion,
      postsCount: user.postsCount,
      followersCount: user.followersCount,
      followingCount: user.followingCount,
      skills: user.skills,
      isVerified: user.isVerified,
      notificationsEnabled: user.notificationsEnabled,
    );
  }

  Future<UserProfile> fetchProfile() async => _profile;

  Future<void> saveNotificationsEnabled(bool enabled) async {
    _profile = _profile.copyWith(notificationsEnabled: enabled);
  }
}
