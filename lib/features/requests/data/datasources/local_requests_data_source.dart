import '../../domain/entities/community_request.dart';

/// Offline-first in-memory data source for incoming community requests.
class LocalRequestsDataSource {
  final List<CommunityRequest> _requests = [
    const CommunityRequest(
      id: 'r1',
      senderName: 'Elena Brooks',
      senderRole: 'Junior Flutter Developer',
      senderInitials: 'EB',
      type: RequestType.mentorship,
      message:
          'Hi Alex! I enjoyed your post on clean architecture and would love feedback on my first production app structure.',
      timeAgo: '15m ago',
    ),
    const CommunityRequest(
      id: 'r2',
      senderName: 'Marcus Vance',
      senderRole: 'Product Designer',
      senderInitials: 'MV',
      type: RequestType.collaboration,
      message:
          'Working on an open-source Material 3 community kit. Interested in co-authoring the Flutter package?',
      timeAgo: '2h ago',
      isVerified: true,
    ),
    const CommunityRequest(
      id: 'r3',
      senderName: 'Priya Nair',
      senderRole: 'Android Tech Lead',
      senderInitials: 'PN',
      type: RequestType.connection,
      message:
          'Great insights in the Engineering circle this week. Let us stay connected for upcoming mobile talks.',
      timeAgo: '5h ago',
      isVerified: true,
    ),
    const CommunityRequest(
      id: 'r4',
      senderName: 'Noah Alvarez',
      senderRole: 'Design Systems Engineer',
      senderInitials: 'NA',
      type: RequestType.collaboration,
      message:
          'Happy to share our token pipeline notes if you are still exploring light and dark theming patterns.',
      timeAgo: '1d ago',
      status: RequestStatus.accepted,
    ),
  ];

  Future<List<CommunityRequest>> fetchRequests() async =>
      List<CommunityRequest>.unmodifiable(_requests);

  Future<void> saveStatus(String requestId, RequestStatus status) async {
    final index = _requests.indexWhere((item) => item.id == requestId);
    if (index == -1) return;
    _requests[index] = _requests[index].copyWith(status: status);
  }
}
