import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/data/demo_data.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/features/messages/data/datasources/local_messages_data_source.dart';
import 'package:talenta/features/messages/data/repositories/messages_repository_impl.dart';
import 'package:talenta/features/messages/presentation/controllers/messages_controller.dart';

void main() {
  test('loads seeded demo conversations and tracks unread count', () async {
    final controller = MessagesController(
      MessagesRepositoryImpl(LocalMessagesDataSource()),
      autoReplyDelay: Duration.zero,
    );
    addTearDown(controller.dispose);

    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.filteredConversations, isNotEmpty);
    expect(controller.totalUnreadCount, 2);
  });

  test('sends message, receives demo reply, and persists chat history', () async {
    final storage = InMemoryLocalStorage();
    final first = MessagesController(
      MessagesRepositoryImpl(LocalMessagesDataSource(storage: storage)),
      autoReplyDelay: const Duration(milliseconds: 20),
    );
    await first.load();

    final liam = DemoData.userById('u_liam');
    final conv = first.openOrCreateConversation(liam, skillTopic: 'Photography');
    await first.sendMessage(
      conversationId: conv.id,
      text: 'Hi Liam, when are you available?',
    );

    // Wait for simulated local demo reply.
    await Future<void>.delayed(const Duration(milliseconds: 60));

    final reloadedController = MessagesController(
      MessagesRepositoryImpl(LocalMessagesDataSource(storage: storage)),
      autoReplyDelay: Duration.zero,
    );
    await reloadedController.load();

    final savedConv = reloadedController.conversationById(conv.id);
    expect(savedConv, isNotNull);
    expect(savedConv!.messages.length, 2);
    expect(savedConv.messages.first.isFromMe, isTrue);
    expect(savedConv.messages.first.text, 'Hi Liam, when are you available?');
    expect(savedConv.messages.last.isFromMe, isFalse);

    first.dispose();
    reloadedController.dispose();
  });
}
