import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/data/demo_data.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/messages_controller.dart';
import '../widgets/conversation_tile.dart';
import 'chat_page.dart';

/// Messages inbox displaying local demo conversations, search, unread counts,
/// and a clean picker to start a chat with any community member.
class MessagesPage extends StatefulWidget {
  const MessagesPage({
    super.key,
    required this.controller,
    this.requestsController,
  });

  final MessagesController controller;
  final RequestsController? requestsController;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            onPressed: () => _openNewChatPicker(context),
            tooltip: 'New message',
            icon: const Icon(Icons.edit_square),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          if (widget.controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.controller.status == ViewStatus.error) {
            return Center(
              child: Text(
                widget.controller.errorMessage ?? 'Unable to load messages.',
              ),
            );
          }

          final conversations = widget.controller.filteredConversations;
          final unread = widget.controller.totalUnreadCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  unread == 0
                      ? 'All conversations caught up'
                      : '$unread unread ${unread == 1 ? 'message' : 'messages'} · local demo chat',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm + 4,
                  AppSpacing.md,
                  AppSpacing.sm + 4,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: widget.controller.updateSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search members or messages...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    suffixIcon: widget.controller.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.controller.updateSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'Clear search',
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: conversations.isEmpty
                    ? EmptyStateView(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: widget.controller.searchQuery.trim().isNotEmpty
                            ? 'No matching conversations'
                            : 'No messages yet',
                        subtitle:
                            'Start a local demo chat with any community mentor or learner.',
                        actionLabel:
                            widget.controller.searchQuery.trim().isNotEmpty
                            ? 'Clear search'
                            : 'Start chat',
                        onAction: () {
                          if (widget.controller.searchQuery.trim().isNotEmpty) {
                            _searchController.clear();
                            widget.controller.updateSearchQuery('');
                          } else {
                            _openNewChatPicker(context);
                          }
                        },
                      )
                    : ListView.separated(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.lg,
                        ),
                        itemCount: conversations.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 2),
                        itemBuilder: (context, index) {
                          final conv = conversations[index];
                          return ConversationTile(
                            conversation: conv,
                            onTap: () => _openChat(context, conv),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openChat(BuildContext context, ChatConversation conv) {
    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        ChatPage(
          conversationId: conv.id,
          messagesController: widget.controller,
          requestsController: widget.requestsController,
        ),
      ),
    );
  }

  void _openNewChatPicker(BuildContext context) {
    final members = DemoData.users
        .where((u) => u.id != DemoData.currentUserId)
        .toList(growable: false);

    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        Builder(
          builder: (routeContext) {
            return Scaffold(
              appBar: AppBar(title: const Text('New Message')),
              body: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: members.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final user = members[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: AppAvatar(
                        initials: user.initials,
                        radius: 20,
                        isVerified: user.isVerified,
                      ),
                      title: Text(user.name),
                      subtitle: Text('${user.role} · ${user.skills.first}'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        final conv = widget.controller.openOrCreateConversation(
                          user,
                        );
                        Navigator.of(routeContext).pushReplacement(
                          buildAppRoute<void>(
                            routeContext,
                            ChatPage(
                              conversationId: conv.id,
                              messagesController: widget.controller,
                              requestsController: widget.requestsController,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
