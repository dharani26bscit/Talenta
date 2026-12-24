import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/data/demo_data.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/messages_controller.dart';
import 'user_profile_page.dart';

/// Clean local demo 1-on-1 chat screen with message history, simulated demo
/// replies, and AppBar profile navigation (no overlapping popups).
class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.conversationId,
    required this.messagesController,
    this.requestsController,
    this.onRequestSkill,
  });

  final String conversationId;
  final MessagesController messagesController;
  final RequestsController? requestsController;
  final VoidCallback? onRequestSkill;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.messagesController.markConversationRead(widget.conversationId);
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    widget.messagesController.sendMessage(
      conversationId: widget.conversationId,
      text: text,
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.messagesController,
      builder: (context, _) {
        final conv = widget.messagesController.conversationById(
          widget.conversationId,
        );
        if (conv == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chat')),
            body: const EmptyStateView(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Conversation unavailable',
              subtitle: 'Return to Messages to pick another member.',
            ),
          );
        }

        final isTyping = widget.messagesController.isTyping(conv.id);
        if (conv.messages.length != _lastMessageCount) {
          _lastMessageCount = conv.messages.length;
          _scrollToBottom();
        }

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: InkWell(
              onTap: () => _openParticipantProfile(context, conv),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    AppAvatar(
                      initials: conv.participantInitials,
                      radius: 18,
                      isVerified: conv.isVerified,
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            conv.participantName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            isTyping ? 'Typing...' : conv.participantRole,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isTyping
                                  ? AppColors.primaryBlue
                                  : colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _openParticipantProfile(context, conv),
                tooltip: 'View profile',
                icon: const Icon(Icons.person_outline_rounded),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: conv.messages.isEmpty
                    ? EmptyStateView(
                        icon: Icons.waving_hand_outlined,
                        title: 'Say hi to ${conv.participantName.split(' ').first}',
                        subtitle:
                            'Start a local demo chat about ${conv.skillTopic}. Messages are saved on your device.',
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.sm,
                          AppSpacing.md,
                          AppSpacing.md,
                        ),
                        itemCount: conv.messages.length + (isTyping ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          if (index >= conv.messages.length) {
                            return _TypingBubble(
                              name: conv.participantName.split(' ').first,
                            );
                          }
                          return _MessageBubble(message: conv.messages[index]);
                        },
                      ),
              ),
              // Clean bottom composer (no overlapping popups or floating bars).
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm + 2,
                    AppSpacing.sm + 4,
                    AppSpacing.sm + 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(top: BorderSide(color: theme.dividerColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Write a demo message...',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        onPressed: _send,
                        tooltip: 'Send message',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(46, 46),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openParticipantProfile(BuildContext context, ChatConversation conv) {
    final user = DemoData.users
        .where((u) => u.id == conv.participantId)
        .firstOrNull;
    if (user == null) return;

    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        UserProfilePage(
          user: user,
          messagesController: widget.messagesController,
          requestsController: widget.requestsController,
          onRequestSkill: widget.onRequestSkill,
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isMe = message.isFromMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 3,
          ),
          decoration: BoxDecoration(
            gradient: isMe ? AppColors.brandGradient : null,
            color: isMe
                ? null
                : (isDark
                      ? AppColors.darkSurfaceMuted
                      : AppColors.lightSurfaceMuted),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppSpacing.radiusLg),
              topRight: const Radius.circular(AppSpacing.radiusLg),
              bottomLeft: Radius.circular(isMe ? AppSpacing.radiusLg : 4),
              bottomRight: Radius.circular(isMe ? 4 : AppSpacing.radiusLg),
            ),
            border: isMe
                ? null
                : Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.7),
                  ),
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isMe ? Colors.white : theme.colorScheme.onSurface,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.formattedTime,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.8)
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Text(
          '$name is typing...',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
