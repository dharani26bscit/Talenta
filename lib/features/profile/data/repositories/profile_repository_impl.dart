import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/local_profile_data_source.dart';

/// Default [ProfileRepository] backed by [LocalProfileDataSource].
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dataSource);

  final LocalProfileDataSource _dataSource;

  @override
  Future<UserProfile> getProfile() => _dataSource.fetchProfile();

  @override
  Future<void> setNotificationsEnabled(bool enabled) =>
      _dataSource.saveNotificationsEnabled(enabled);

  @override
  Future<void> updateProfile({
    required String name,
    required String role,
    required String bio,
    List<String>? skillsOffered,
    List<String>? skillsLearning,
  }) => _dataSource.saveProfileEdits(
    name: name,
    role: role,
    bio: bio,
    skillsOffered: skillsOffered,
    skillsLearning: skillsLearning,
  );
}
