import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/messages_repository.dart';
import '../datasources/local_messages_data_source.dart';

/// Default [MessagesRepository] backed by [LocalMessagesDataSource].
class MessagesRepositoryImpl implements MessagesRepository {
  const MessagesRepositoryImpl(this._dataSource);

  final LocalMessagesDataSource _dataSource;

  @override
  Future<List<ChatConversation>> getConversations() =>
      _dataSource.fetchConversations();

  @override
  Future<void> saveConversations(List<ChatConversation> conversations) =>
      _dataSource.persistConversations(conversations);
}
