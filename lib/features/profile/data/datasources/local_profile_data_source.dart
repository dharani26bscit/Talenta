import '../../domain/entities/user_profile.dart';

/// Offline-first in-memory profile data source.
class LocalProfileDataSource {
  UserProfile _profile = const UserProfile(
    name: 'Alex Morgan',
    role: 'Senior Mobile Engineer',
    email: 'alex.morgan@talenta.app',
    bio:
        'Building clean Flutter apps, sharing architecture notes, and mentoring emerging mobile developers.',
    appVersion: '1.0.0',
    postsCount: 24,
    followersCount: 648,
    followingCount: 112,
    skills: ['Flutter', 'Design Systems', 'Clean Architecture', 'Mentorship'],
  );

  Future<UserProfile> fetchProfile() async => _profile;

  Future<void> saveNotificationsEnabled(bool enabled) async {
    _profile = _profile.copyWith(notificationsEnabled: enabled);
  }
}
