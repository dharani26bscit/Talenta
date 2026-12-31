import 'skill_request.dart';

/// A single local demo chat message between a learner and mentor.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isFromMe,
  });

  final String id;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isFromMe;

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'isFromMe': isFromMe,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      senderName: json['senderName'] as String? ?? 'Member',
      text: json['text'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      isFromMe: json['isFromMe'] as bool? ?? false,
    );
  }
}

/// A conversation thread for a connected learner-mentor skill session.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.requestId,
    required this.skillTitle,
    required this.peerName,
    required this.peerRole,
    required this.category,
    required this.messages,
  });

  final String id;
  final String requestId;
  final String skillTitle;
  final String peerName;
  final String peerRole;
  final SkillCategory category;
  final List<ChatMessage> messages;

  ChatMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;

  ChatThread copyWith({
    List<ChatMessage>? messages,
  }) {
    return ChatThread(
      id: id,
      requestId: requestId,
      skillTitle: skillTitle,
      peerName: peerName,
      peerRole: peerRole,
      category: category,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'skillTitle': skillTitle,
        'peerName': peerName,
        'peerRole': peerRole,
        'category': category.name,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    final rawMsgs = json['messages'] as List<dynamic>? ?? const [];
    return ChatThread(
      id: json['id'] as String? ?? '',
      requestId: json['requestId'] as String? ?? '',
      skillTitle: json['skillTitle'] as String? ?? '',
      peerName: json['peerName'] as String? ?? 'Mentor',
      peerRole: json['peerRole'] as String? ?? 'Community Member',
      category: SkillCategory.fromName(json['category'] as String?),
      messages: rawMsgs
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList(),
    );
  }
}
