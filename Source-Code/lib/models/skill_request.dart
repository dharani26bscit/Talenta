import 'package:material_ui/material_ui.dart';

/// Categories for community skill-sharing requests and offers.
enum SkillCategory {
  technology('Technology', Icons.computer_rounded),
  art('Art', Icons.palette_outlined),
  music('Music', Icons.music_note_outlined),
  languages('Languages', Icons.translate),
  fitness('Fitness', Icons.fitness_center_rounded),
  business('Business', Icons.business_center_outlined);

  const SkillCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static SkillCategory fromName(String? value) {
    if (value == 'tech') return SkillCategory.technology;
    if (value == 'design') return SkillCategory.art;
    return SkillCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => SkillCategory.technology,
    );
  }
}

/// Whether a post is asking for help or offering to teach/share a skill.
enum RequestKind {
  seeking('Seeking Help'),
  offering('Offering Skill');

  const RequestKind(this.label);

  final String label;

  static RequestKind fromName(String? value) {
    return RequestKind.values.firstWhere(
      (k) => k.name == value,
      orElse: () => RequestKind.seeking,
    );
  }
}

/// Lifecycle status of a skill-sharing request.
enum RequestStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected'),
  completed('Completed');

  const RequestStatus(this.label);

  final String label;

  static RequestStatus fromName(String? value) {
    if (value == 'open') return RequestStatus.pending;
    if (value == 'inProgress') return RequestStatus.accepted;
    return RequestStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => RequestStatus.pending,
    );
  }
}

/// Priority/urgency level to help community members triage requests.
enum RequestUrgency {
  normal('Normal'),
  soon('This Week'),
  urgent('Urgent');

  const RequestUrgency(this.label);

  final String label;

  static RequestUrgency fromName(String? value) {
    return RequestUrgency.values.firstWhere(
      (u) => u.name == value,
      orElse: () => RequestUrgency.normal,
    );
  }
}

/// A single structured status update or response on a skill request.
class SkillUpdateEntry {
  const SkillUpdateEntry({
    required this.id,
    required this.requestId,
    required this.requestTitle,
    required this.authorName,
    required this.message,
    required this.timestamp,
    this.statusSnapshot,
    this.isRead = false,
  });

  final String id;
  final String requestId;
  final String requestTitle;
  final String authorName;
  final String message;
  final DateTime timestamp;
  final RequestStatus? statusSnapshot;
  final bool isRead;

  SkillUpdateEntry copyWith({
    String? id,
    String? requestId,
    String? requestTitle,
    String? authorName,
    String? message,
    DateTime? timestamp,
    RequestStatus? statusSnapshot,
    bool? isRead,
  }) {
    return SkillUpdateEntry(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      requestTitle: requestTitle ?? this.requestTitle,
      authorName: authorName ?? this.authorName,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      statusSnapshot: statusSnapshot ?? this.statusSnapshot,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'requestTitle': requestTitle,
        'authorName': authorName,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'statusSnapshot': statusSnapshot?.name,
        'isRead': isRead,
      };

  factory SkillUpdateEntry.fromJson(Map<String, dynamic> json) {
    return SkillUpdateEntry(
      id: json['id'] as String? ?? '',
      requestId: json['requestId'] as String? ?? '',
      requestTitle: json['requestTitle'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Member',
      message: json['message'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      statusSnapshot: json['statusSnapshot'] != null
          ? RequestStatus.fromName(json['statusSnapshot'] as String?)
          : null,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

/// A community skill-sharing request or offer with structured updates.
class SkillRequest {
  const SkillRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.kind,
    required this.status,
    required this.urgency,
    required this.requesterName,
    required this.locationOrMode,
    required this.preferredSchedule,
    required this.createdAt,
    required this.updatedAt,
    this.rating = 4.8,
    this.helperName,
    this.updates = const [],
  });

  final String id;
  final String title;
  final String description;
  final SkillCategory category;
  final RequestKind kind;
  final RequestStatus status;
  final RequestUrgency urgency;
  final String requesterName;
  final String locationOrMode;
  final String preferredSchedule;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double rating;
  final String? helperName;
  final List<SkillUpdateEntry> updates;

  String get mentorName => helperName ?? requesterName;

  /// True if the signed-in user sent/created this request.
  bool isSentBy(String userName) =>
      requesterName.trim().toLowerCase() == userName.trim().toLowerCase();

  /// Returns true when every search token matches the skill name, category,
  /// mentor name, or supporting details.
  bool matchesSearch(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return true;
    final tokens = trimmed.split(RegExp(r'\s+'));
    final haystack = [
      title,
      category.label,
      mentorName,
      requesterName,
      helperName ?? '',
      description,
      locationOrMode,
      kind.label,
    ].join(' ').toLowerCase();
    return tokens.every(haystack.contains);
  }

  SkillRequest copyWith({
    String? id,
    String? title,
    String? description,
    SkillCategory? category,
    RequestKind? kind,
    RequestStatus? status,
    RequestUrgency? urgency,
    String? requesterName,
    String? locationOrMode,
    String? preferredSchedule,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? rating,
    String? helperName,
    List<SkillUpdateEntry>? updates,
  }) {
    return SkillRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      urgency: urgency ?? this.urgency,
      requesterName: requesterName ?? this.requesterName,
      locationOrMode: locationOrMode ?? this.locationOrMode,
      preferredSchedule: preferredSchedule ?? this.preferredSchedule,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rating: rating ?? this.rating,
      helperName: helperName ?? this.helperName,
      updates: updates ?? this.updates,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'kind': kind.name,
        'status': status.name,
        'urgency': urgency.name,
        'requesterName': requesterName,
        'locationOrMode': locationOrMode,
        'preferredSchedule': preferredSchedule,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'rating': rating,
        'helperName': helperName,
        'updates': updates.map((u) => u.toJson()).toList(),
      };

  factory SkillRequest.fromJson(Map<String, dynamic> json) {
    final rawUpdates = json['updates'] as List<dynamic>? ?? const [];
    return SkillRequest(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: SkillCategory.fromName(json['category'] as String?),
      kind: RequestKind.fromName(json['kind'] as String?),
      status: RequestStatus.fromName(json['status'] as String?),
      urgency: RequestUrgency.fromName(json['urgency'] as String?),
      requesterName: json['requesterName'] as String? ?? 'Community Member',
      locationOrMode: json['locationOrMode'] as String? ?? 'Online',
      preferredSchedule: json['preferredSchedule'] as String? ?? 'Flexible',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      helperName: json['helperName'] as String?,
      updates: rawUpdates
          .whereType<Map<String, dynamic>>()
          .map(SkillUpdateEntry.fromJson)
          .toList(),
    );
  }
}

/// Summary profile for a community skill-sharing member.
class CommunityMember {
  const CommunityMember({
    required this.name,
    required this.role,
    required this.skills,
    required this.availability,
    required this.sessionsCompleted,
    required this.avgResponseMinutes,
  });

  final String name;
  final String role;
  final List<String> skills;
  final String availability;
  final int sessionsCompleted;
  final int avgResponseMinutes;
}
