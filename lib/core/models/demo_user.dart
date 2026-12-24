/// Represents a community member in Talenta's local demo dataset.
class DemoUser {
  const DemoUser({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    required this.location,
    required this.email,
    required this.bio,
    required this.skills,
    this.skillsLearning = const [],
    required this.followersCount,
    required this.followingCount,
    required this.postsCount,
    required this.sessionsCompleted,
    required this.rating,
    required this.availability,
    this.isVerified = false,
    this.isMentor = false,
    this.notificationsEnabled = true,
  });

  final String id;
  final String name;
  final String role;
  final String company;
  final String location;
  final String email;
  final String bio;
  final List<String> skills;
  final List<String> skillsLearning;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final int sessionsCompleted;
  final double rating;
  final String availability;
  final bool isVerified;
  final bool isMentor;
  final bool notificationsEnabled;

  String get firstName {
    final trimmed = name.trim();
    final spaceIndex = trimmed.indexOf(' ');
    return spaceIndex == -1 ? trimmed : trimmed.substring(0, spaceIndex);
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  DemoUser copyWith({bool? notificationsEnabled}) {
    return DemoUser(
      id: id,
      name: name,
      role: role,
      company: company,
      location: location,
      email: email,
      bio: bio,
      skills: skills,
      skillsLearning: skillsLearning,
      followersCount: followersCount,
      followingCount: followingCount,
      postsCount: postsCount,
      sessionsCompleted: sessionsCompleted,
      rating: rating,
      availability: availability,
      isVerified: isVerified,
      isMentor: isMentor,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
