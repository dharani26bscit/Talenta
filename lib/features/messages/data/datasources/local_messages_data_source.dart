import '../../../../core/data/demo_data.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/chat_message.dart';

/// Offline-first demo chat data source backed by [DemoData.users] and
/// persisted via [LocalStorageService].
class LocalMessagesDataSource {
  LocalMessagesDataSource({this.storage});

  final LocalStorageService? storage;

  List<ChatConversation> _seedConversations() {
    final now = DateTime.now();
    String isoAgo({int hours = 0, int minutes = 0}) =>
        now.subtract(Duration(hours: hours, minutes: minutes)).toIso8601String();

    final maya = DemoData.userById('u_maya');
    final daniel = DemoData.userById('u_daniel');
    final ananya = DemoData.userById('u_ananya');
    final sofia = DemoData.userById('u_sofia');

    return [
      ChatConversation(
        id: 'conv_u_maya',
        participantId: maya.id,
        participantName: maya.name,
        participantRole: maya.role,
        participantInitials: maya.initials,
        skillTopic: 'Coding',
        isVerified: maya.isVerified,
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'm1',
            conversationId: 'conv_u_maya',
            senderId: DemoData.currentUserId,
            text:
                'Hi Maya! Loved your post about cutting Flutter startup time.',
            sentAtIso: isoAgo(hours: 2, minutes: 10),
            isFromMe: true,
          ),
          ChatMessage(
            id: 'm2',
            conversationId: 'conv_u_maya',
            senderId: maya.id,
            text:
                'Thanks Alex! Happy to walk through lazy dependency graphs anytime on Tue or Thu.',
            sentAtIso: isoAgo(minutes: 25),
            isFromMe: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conv_u_daniel',
        participantId: daniel.id,
        participantName: daniel.name,
        participantRole: daniel.role,
        participantInitials: daniel.initials,
        skillTopic: 'Design',
        isVerified: daniel.isVerified,
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'm3',
            conversationId: 'conv_u_daniel',
            senderId: daniel.id,
            text:
                'The new blue-purple card tokens look super clean! Want to swap notes on typography?',
            sentAtIso: isoAgo(hours: 3),
            isFromMe: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conv_u_ananya',
        participantId: ananya.id,
        participantName: ananya.name,
        participantRole: ananya.role,
        participantInitials: ananya.initials,
        skillTopic: 'Mehendi',
        isVerified: ananya.isVerified,
        messages: [
          ChatMessage(
            id: 'm4',
            conversationId: 'conv_u_ananya',
            senderId: DemoData.currentUserId,
            text: 'Could you share beginner tips for mandala symmetry?',
            sentAtIso: isoAgo(hours: 26),
            isFromMe: true,
          ),
          ChatMessage(
            id: 'm5',
            conversationId: 'conv_u_ananya',
            senderId: ananya.id,
            text:
                'Always start with light anchor dots around the center ring before drawing the petals!',
            sentAtIso: isoAgo(hours: 24),
            isFromMe: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conv_u_sofia',
        participantId: sofia.id,
        participantName: sofia.name,
        participantRole: sofia.role,
        participantInitials: sofia.initials,
        skillTopic: 'Cooking',
        isVerified: sofia.isVerified,
        messages: [
          ChatMessage(
            id: 'm6',
            conversationId: 'conv_u_sofia',
            senderId: sofia.id,
            text:
                'Glad the toasted garlic herb sauce worked well for your weeknight bowls!',
            sentAtIso: isoAgo(hours: 48),
            isFromMe: false,
          ),
        ],
      ),
    ];
  }

  Future<List<ChatConversation>> fetchConversations() async {
    final raw = await storage?.read(StorageKeys.chatConversations);
    if (raw is List) {
      final parsed = raw
          .map(ChatConversation.fromJson)
          .whereType<ChatConversation>()
          .toList(growable: false);
      if (parsed.isNotEmpty) return parsed;
    }
    return _seedConversations();
  }

  Future<void> persistConversations(
    List<ChatConversation> conversations,
  ) async {
    await storage?.write(
      StorageKeys.chatConversations,
      conversations.map((c) => c.toJson()).toList(growable: false),
    );
  }
}
