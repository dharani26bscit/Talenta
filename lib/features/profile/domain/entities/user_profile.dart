/// Represents the current member profile displayed in the Profile tab.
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
}
