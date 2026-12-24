import '../../domain/entities/user_profile.dart';

/// Offline-first in-memory profile data source.
class LocalProfileDataSource {
  UserProfile _profile = const UserProfile(
    name: 'Alex Morgan',
    role: 'Mobile Engineer',
    email: 'alex.morgan@talenta.app',
    appVersion: '1.0.0',
  );

  Future<UserProfile> fetchProfile() async => _profile;

  Future<void> saveNotificationsEnabled(bool enabled) async {
    _profile = _profile.copyWith(notificationsEnabled: enabled);
  }
}
