/// Represents the current user profile displayed in the Profile tab.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.role,
    required this.email,
    required this.appVersion,
    this.notificationsEnabled = true,
  });

  final String name;
  final String role;
  final String email;
  final String appVersion;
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
    String? appVersion,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      appVersion: appVersion ?? this.appVersion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
