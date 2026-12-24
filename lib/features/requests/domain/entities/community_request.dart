/// Status of an incoming community request.
enum RequestStatus { pending, accepted, declined }

/// Type of community request sent by another member.
enum RequestType { mentorship, collaboration, connection }

/// Represents an incoming community request on the Requests tab.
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
}
