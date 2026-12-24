import '../../../../core/data/demo_data.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/user_profile.dart';

/// Offline-first profile data source seeded from [DemoData.currentUser] and
/// persisted via [LocalStorageService].
class LocalProfileDataSource {
  LocalProfileDataSource({this.storage});

  final LocalStorageService? storage;
  UserProfile? _profile;

  static UserProfile _fromDemoUser() {
    final user = DemoData.currentUser;
    return UserProfile(
      name: user.name,
      role: user.role,
      location: user.location,
      email: user.email,
      bio: user.bio,
      appVersion: DemoData.appVersion,
      postsCount: user.postsCount,
      followersCount: user.followersCount,
      followingCount: user.followingCount,
      sessionsCompleted: user.sessionsCompleted,
      rating: user.rating,
      skillsOffered: user.skills,
      skillsLearning: user.skillsLearning,
      isVerified: user.isVerified,
      notificationsEnabled: user.notificationsEnabled,
    );
  }

  Future<UserProfile> _ensureLoaded() async {
    if (_profile != null) return _profile!;
    final base = _fromDemoUser();
    final saved = await storage?.read(StorageKeys.userProfile);
    _profile = base.applyOverrides(saved);
    return _profile!;
  }

  Future<void> _persist() async {
    final current = _profile;
    if (current == null) return;
    await storage?.write(StorageKeys.userProfile, current.toJson());
  }

  Future<UserProfile> fetchProfile() async => _ensureLoaded();

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final current = await _ensureLoaded();
    _profile = current.copyWith(notificationsEnabled: enabled);
    await _persist();
  }

  Future<void> saveProfileEdits({
    required String name,
    required String role,
    required String bio,
    List<String>? skillsOffered,
    List<String>? skillsLearning,
  }) async {
    final current = await _ensureLoaded();
    _profile = current.copyWith(
      name: name.trim(),
      role: role.trim(),
      bio: bio.trim(),
      skillsOffered: skillsOffered != null
          ? List<String>.unmodifiable(skillsOffered)
          : current.skillsOffered,
      skillsLearning: skillsLearning != null
          ? List<String>.unmodifiable(skillsLearning)
          : current.skillsLearning,
    );
    await _persist();
  }
}
