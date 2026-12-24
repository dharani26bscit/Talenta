/// A single message inside a local demo [ChatConversation].
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.sentAtIso,
    required this.isFromMe,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final String sentAtIso;
  final bool isFromMe;

  DateTime get sentAt => DateTime.tryParse(sentAtIso) ?? DateTime.now();

  String get formattedTime {
    final dt = sentAt;
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $suffix';
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'conversationId': conversationId,
    'senderId': senderId,
    'text': text,
    'sentAtIso': sentAtIso,
    'isFromMe': isFromMe,
  };

  static ChatMessage? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final conversationId = raw['conversationId'];
    final senderId = raw['senderId'];
    final text = raw['text'];
    final sentAtIso = raw['sentAtIso'];
    final isFromMe = raw['isFromMe'];
    if (id is! String ||
        conversationId is! String ||
        senderId is! String ||
        text is! String ||
        sentAtIso is! String ||
        isFromMe is! bool) {
      return null;
    }

    return ChatMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      sentAtIso: sentAtIso,
      isFromMe: isFromMe,
    );
  }
}

/// Local conversation thread between the current demo user and another member.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.participantRole,
    required this.participantInitials,
    required this.skillTopic,
    required this.messages,
    this.isVerified = false,
    this.unreadCount = 0,
  });

  final String id;
  final String participantId;
  final String participantName;
  final String participantRole;
  final String participantInitials;
  final String skillTopic;
  final List<ChatMessage> messages;
  final bool isVerified;
  final int unreadCount;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  DateTime get lastActivity =>
      lastMessage?.sentAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  ChatConversation copyWith({
    List<ChatMessage>? messages,
    int? unreadCount,
    String? skillTopic,
  }) {
    return ChatConversation(
      id: id,
      participantId: participantId,
      participantName: participantName,
      participantRole: participantRole,
      participantInitials: participantInitials,
      skillTopic: skillTopic ?? this.skillTopic,
      messages: messages ?? this.messages,
      isVerified: isVerified,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'participantId': participantId,
    'participantName': participantName,
    'participantRole': participantRole,
    'participantInitials': participantInitials,
    'skillTopic': skillTopic,
    'isVerified': isVerified,
    'unreadCount': unreadCount,
    'messages': messages.map((m) => m.toJson()).toList(growable: false),
  };

  static ChatConversation? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final participantId = raw['participantId'];
    final participantName = raw['participantName'];
    final participantRole = raw['participantRole'];
    final participantInitials = raw['participantInitials'];
    final skillTopic = raw['skillTopic'];
    final rawMessages = raw['messages'];
    if (id is! String ||
        participantId is! String ||
        participantName is! String ||
        participantRole is! String ||
        participantInitials is! String ||
        skillTopic is! String ||
        rawMessages is! List) {
      return null;
    }

    final parsedMessages = rawMessages
        .map(ChatMessage.fromJson)
        .whereType<ChatMessage>()
        .toList(growable: false);

    return ChatConversation(
      id: id,
      participantId: participantId,
      participantName: participantName,
      participantRole: participantRole,
      participantInitials: participantInitials,
      skillTopic: skillTopic,
      isVerified: raw['isVerified'] == true,
      unreadCount: raw['unreadCount'] is int ? raw['unreadCount'] as int : 0,
      messages: parsedMessages,
    );
  }
}
