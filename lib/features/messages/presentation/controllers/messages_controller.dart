import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/data/demo_data.dart';
import '../../../../core/models/demo_user.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/local_search_matcher.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/messages_repository.dart';

/// Manages local demo conversations, instant message sending, simulated demo
/// replies, and offline persistence.
class MessagesController extends ChangeNotifier {
  MessagesController(
    this._repository, {
    this.autoReplyDelay = const Duration(milliseconds: 550),
  });

  final MessagesRepository _repository;
  final Duration autoReplyDelay;

  final List<Timer> _pendingReplies = [];
  final Set<String> _typingConversationIds = {};

  ViewStatus _status = ViewStatus.initial;
  List<ChatConversation> _conversations = const [];
  String _searchQuery = '';
  String? _errorMessage;

  ViewStatus get status => _status;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  int get totalUnreadCount =>
      _conversations.fold(0, (sum, conv) => sum + conv.unreadCount);

  bool isTyping(String conversationId) =>
      _typingConversationIds.contains(conversationId);

  List<ChatConversation> get sortedConversations {
    final copy = List<ChatConversation>.of(_conversations)
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    return copy;
  }

  List<ChatConversation> get filteredConversations {
    return sortedConversations
        .where((conv) {
          return LocalSearchMatcher.matches(_searchQuery, [
            conv.participantName,
            conv.participantRole,
            conv.skillTopic,
            if (conv.lastMessage != null) conv.lastMessage!.text,
          ]);
        })
        .toList(growable: false);
  }

  ChatConversation? conversationById(String id) =>
      _conversations.where((c) => c.id == id).firstOrNull;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _conversations = await _repository.getConversations();
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Returns an existing conversation with [user] or creates a new local one.
  ChatConversation openOrCreateConversation(DemoUser user, {String? skillTopic}) {
    final existing = _conversations
        .where((c) => c.participantId == user.id)
        .firstOrNull;
    if (existing != null) {
      markConversationRead(existing.id);
      return existing;
    }

    final created = ChatConversation(
      id: 'conv_${user.id}',
      participantId: user.id,
      participantName: user.name,
      participantRole: user.role,
      participantInitials: user.initials,
      skillTopic: skillTopic ?? (user.skills.isNotEmpty ? user.skills.first : 'Skill Sharing'),
      isVerified: user.isVerified,
      messages: const [],
    );

    _conversations = [created, ..._conversations];
    notifyListeners();
    _repository.saveConversations(_conversations);
    return created;
  }

  Future<void> markConversationRead(String conversationId) async {
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index == -1 || _conversations[index].unreadCount == 0) return;

    final updated = List<ChatConversation>.of(_conversations);
    updated[index] = updated[index].copyWith(unreadCount: 0);
    _conversations = updated;
    notifyListeners();
    await _repository.saveConversations(_conversations);
  }

  /// Sends a message immediately, persists locally, and schedules a realistic
  /// demo reply from the other participant.
  Future<void> sendMessage({
    required String conversationId,
    required String text,
    bool simulateReply = true,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index == -1) return;

    final conv = _conversations[index];
    final outgoing = ChatMessage(
      id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: DemoData.currentUserId,
      text: trimmed,
      sentAtIso: DateTime.now().toIso8601String(),
      isFromMe: true,
    );

    final updated = List<ChatConversation>.of(_conversations);
    updated[index] = conv.copyWith(
      messages: [...conv.messages, outgoing],
      unreadCount: 0,
    );
    _conversations = updated;
    notifyListeners();
    await _repository.saveConversations(_conversations);

    if (simulateReply) {
      _scheduleDemoReply(conversationId, trimmed);
    }
  }

  void _scheduleDemoReply(String conversationId, String sentText) {
    _typingConversationIds.add(conversationId);
    notifyListeners();

    final timer = Timer(autoReplyDelay, () {
      _typingConversationIds.remove(conversationId);
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index == -1) {
        notifyListeners();
        return;
      }

      final conv = _conversations[index];
      final replyText = _buildDemoReply(conv, sentText);
      final reply = ChatMessage(
        id: 'reply_${DateTime.now().microsecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: conv.participantId,
        text: replyText,
        sentAtIso: DateTime.now().toIso8601String(),
        isFromMe: false,
      );

      final updated = List<ChatConversation>.of(_conversations);
      updated[index] = conv.copyWith(messages: [...conv.messages, reply]);
      _conversations = updated;
      notifyListeners();
      _repository.saveConversations(_conversations);
    });
    _pendingReplies.add(timer);
  }

  String _buildDemoReply(ChatConversation conv, String sentText) {
    final lower = sentText.toLowerCase();
    final firstName = conv.participantName.split(' ').first;
    final topic = conv.skillTopic;

    if (lower.contains('available') ||
        lower.contains('time') ||
        lower.contains('schedule') ||
        lower.contains('when')) {
      final user = DemoData.users
          .where((u) => u.id == conv.participantId)
          .firstOrNull;
      final slot = user?.availability ?? 'later this week';
      return 'I am usually free $slot. Does that work for a quick $topic chat?';
    }
    if (lower.contains('thank')) {
      return 'Anytime! Happy to share more $topic tips whenever you need.';
    }
    if (lower.contains('hi') || lower.contains('hello') || lower.contains('hey')) {
      return 'Hey! Thanks for reaching out. What would you like to explore in $topic?';
    }
    return 'Sounds great! Let us dive into that during our next $topic session. — $firstName';
  }

  @override
  void dispose() {
    for (final timer in _pendingReplies) {
      timer.cancel();
    }
    _pendingReplies.clear();
    super.dispose();
  }
}
