/// Status of an incoming community request.
enum RequestStatus { pending, accepted, declined }

/// Type of community request sent by another member.
enum RequestType { mentorship, collaboration, connection }

/// Represents a skill request on the Requests tab with JSON serialization
/// for offline local persistence.
class CommunityRequest {
  const CommunityRequest({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.senderInitials,
    required this.type,
    required this.message,
    required this.timeAgo,
    this.isVerified = false,
    this.status = RequestStatus.pending,
  });

  final String id;
  final String senderName;
  final String senderRole;
  final String senderInitials;
  final RequestType type;
  final String message;
  final String timeAgo;
  final bool isVerified;
  final RequestStatus status;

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
    final status =
        RequestStatus.values.where((s) => s.name == statusName).firstOrNull;
    if (type == null || status == null) return null;

    return CommunityRequest(
      id: id,
      senderName: senderName,
      senderRole: senderRole,
      senderInitials: senderInitials,
      type: type,
      message: message,
      timeAgo: timeAgo,
      isVerified: raw['isVerified'] == true,
      status: status,
    );
  }
}
