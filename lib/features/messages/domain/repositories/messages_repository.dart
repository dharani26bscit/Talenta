import '../entities/chat_message.dart';

/// Contract for loading and persisting local demo chat conversations.
abstract interface class MessagesRepository {
  Future<List<ChatConversation>> getConversations();
  Future<void> saveConversations(List<ChatConversation> conversations);
}
