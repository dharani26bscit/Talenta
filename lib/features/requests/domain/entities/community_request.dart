/// Lifecycle statuses for Talenta's local skill request management system.
enum RequestStatus { pending, accepted, rejected, completed }

/// Type of community request sent by or to a member.
enum RequestType { mentorship, collaboration, connection }

extension RequestStatusLabel on RequestStatus {
  String get label => switch (this) {
    RequestStatus.pending => 'Pending',
    RequestStatus.accepted => 'Accepted',
    RequestStatus.rejected => 'Rejected',
    RequestStatus.completed => 'Completed',
  };
}

/// Represents a skill sharing request with explicit [skillName] and
/// [providerName] fields persisted offline as JSON.
class CommunityRequest {
  const CommunityRequest({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.senderInitials,
    required this.type,
    required this.message,
    required this.timeAgo,
    this.skillName = '',
    this.providerName = '',
    this.isProvider = true,
    this.isVerified = false,
    this.status = RequestStatus.pending,
  });

  final String id;
  final String senderName;
  final String senderRole;
  final String senderInitials;
  final String skillName;
  final String providerName;
  final bool isProvider;
  final RequestType type;
  final String message;
  final String timeAgo;
  final bool isVerified;
  final RequestStatus status;

  String get partyRoleLabel => isProvider ? 'Provider' : 'Learner';

  String get typeLabel => switch (type) {
    RequestType.mentorship => 'Mentorship',
    RequestType.collaboration => 'Collaboration',
    RequestType.connection => 'Connection',
  };

  CommunityRequest copyWith({RequestStatus? status}) {
    return CommunityRequest(
      id: id,
      senderName: senderName,
      senderRole: senderRole,
      senderInitials: senderInitials,
      skillName: skillName,
      providerName: providerName,
      isProvider: isProvider,
      type: type,
      message: message,
      timeAgo: timeAgo,
      isVerified: isVerified,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'senderName': senderName,
    'senderRole': senderRole,
    'senderInitials': senderInitials,
    'skillName': skillName,
    'providerName': providerName,
    'isProvider': isProvider,
    'type': type.name,
    'message': message,
    'timeAgo': timeAgo,
    'isVerified': isVerified,
    'status': status.name,
  };

  static CommunityRequest? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final senderName = raw['senderName'];
    final senderRole = raw['senderRole'];
    final senderInitials = raw['senderInitials'];
    final typeName = raw['type'];
    final message = raw['message'];
    final timeAgo = raw['timeAgo'];
    final statusName = raw['status'];
    if (id is! String ||
        senderName is! String ||
        senderRole is! String ||
        senderInitials is! String ||
        typeName is! String ||
        message is! String ||
        timeAgo is! String ||
        statusName is! String) {
      return null;
    }

    final type = RequestType.values.where((t) => t.name == typeName).firstOrNull;
    // Gracefully migrate legacy 'declined' records into RequestStatus.rejected.
    final normalizedStatus = statusName == 'declined' ? 'rejected' : statusName;
    final status = RequestStatus.values
        .where((s) => s.name == normalizedStatus)
        .firstOrNull;
    if (type == null || status == null) return null;

    return CommunityRequest(
      id: id,
      senderName: senderName,
      senderRole: senderRole,
      senderInitials: senderInitials,
      skillName: raw['skillName'] is String ? raw['skillName'] as String : '',
      providerName: raw['providerName'] is String
          ? raw['providerName'] as String
          : senderName,
      isProvider: raw['isProvider'] is bool ? raw['isProvider'] as bool : true,
      type: type,
      message: message,
      timeAgo: timeAgo,
      isVerified: raw['isVerified'] == true,
      status: status,
    );
  }
}
