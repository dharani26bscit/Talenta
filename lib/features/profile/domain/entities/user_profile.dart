/// Represents the current member profile with JSON serialization for local
/// offline persistence.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.role,
    required this.email,
    required this.bio,
    required this.appVersion,
    required this.postsCount,
    required this.followersCount,
    required this.followingCount,
    required this.skills,
    this.isVerified = true,
    this.notificationsEnabled = true,
  });

  final String name;
  final String role;
  final String email;
  final String bio;
  final String appVersion;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final List<String> skills;
  final bool isVerified;
  final bool notificationsEnabled;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? role,
    String? email,
    String? bio,
    String? appVersion,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    List<String>? skills,
    bool? isVerified,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      appVersion: appVersion ?? this.appVersion,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      skills: skills ?? this.skills,
      isVerified: isVerified ?? this.isVerified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'role': role,
    'email': email,
    'bio': bio,
    'notificationsEnabled': notificationsEnabled,
  };

  UserProfile applyOverrides(Object? raw) {
    if (raw is! Map) return this;
    return copyWith(
      name: raw['name'] is String && (raw['name'] as String).trim().isNotEmpty
          ? raw['name'] as String
          : name,
      role: raw['role'] is String && (raw['role'] as String).trim().isNotEmpty
          ? raw['role'] as String
          : role,
      email: raw['email'] is String ? raw['email'] as String : email,
      bio: raw['bio'] is String ? raw['bio'] as String : bio,
      notificationsEnabled: raw['notificationsEnabled'] is bool
          ? raw['notificationsEnabled'] as bool
          : notificationsEnabled,
    );
  }
}
