import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/demo_data.dart';
import '../../../../core/models/demo_user.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../messages/presentation/controllers/messages_controller.dart';
import '../../../messages/presentation/pages/user_profile_page.dart';
import '../../domain/entities/community_request.dart';
import '../controllers/requests_controller.dart';
import '../widgets/request_card.dart';

/// Requests tab managing Pending, Accepted, Rejected, and Completed requests
/// with live counts and offline local persistence.
class RequestsPage extends StatelessWidget {
  const RequestsPage({
    super.key,
    required this.controller,
    this.messagesController,
  });

  final RequestsController controller;
  final MessagesController? messagesController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.requestsTitle),
        actions: [
          IconButton(
            onPressed: () => _showNewRequestSheet(context),
            tooltip: 'New skill request',
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.status == ViewStatus.error) {
            return Center(
              child: Text(
                controller.errorMessage ?? 'Unable to load requests.',
              ),
            );
          }

          final items = controller.filteredRequests;
          final pending = controller.pendingCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  pending == 1
                      ? '1 pending request waiting for your reply'
                      : '$pending pending requests waiting for your reply',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: RequestFilter.values.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final filter = RequestFilter.values[index];
                    final count = controller.countForFilter(filter);
                    final isSelected = controller.filter == filter;
                    final accent = _accentForFilter(filter);

                    return FilterChip(
                      label: Text(
                        '${filter.label} ($count)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? accent
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      selected: isSelected,
                      showCheckmark: false,
                      selectedColor: accent.withValues(alpha: 0.13),
                      side: BorderSide(
                        color: isSelected ? accent : theme.colorScheme.outline,
                        width: isSelected ? 1.4 : 1,
                      ),
                      onSelected: (_) => controller.selectFilter(filter),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Expanded(
                child: items.isEmpty
                    ? _buildEmptyState(controller)
                    : ListView.separated(
                        key: const PageStorageKey('requests_list_scroll'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.lg,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 4),
                        itemBuilder: (context, index) {
                          final request = items[index];
                          return RequestCard(
                            request: request,
                            onOpenProfile: messagesController == null
                                ? null
                                : () {
                                    final user = DemoData.users
                                        .where(
                                          (u) => u.name == request.senderName,
                                        )
                                        .firstOrNull;
                                    if (user == null) return;
                                    Navigator.of(context).push(
                                      buildAppRoute<void>(
                                        context,
                                        UserProfilePage(
                                          user: user,
                                          messagesController:
                                              messagesController!,
                                          requestsController: controller,
                                        ),
                                      ),
                                    );
                                  },
                            onAccept: () => _runTransition(
                              context,
                              () => controller.acceptRequest(request.id),
                              'Request from ${request.senderName} accepted',
                            ),
                            onReject: () => _runTransition(
                              context,
                              () => controller.rejectRequest(request.id),
                              'Request from ${request.senderName} rejected',
                            ),
                            onComplete: () => _runTransition(
                              context,
                              () => controller.completeRequest(request.id),
                              'Marked ${request.skillName.isNotEmpty ? request.skillName : 'session'} as completed',
                            ),
                            onReopen: () => _runTransition(
                              context,
                              () => controller.reopenRequest(request.id),
                              'Moved request back to pending',
                            ),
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

  Widget _buildEmptyState(RequestsController controller) {
    final (icon, title, subtitle) = switch (controller.filter) {
      RequestFilter.all => (
        Icons.inbox_outlined,
        'No skill requests yet',
        'Explore skills to send your first skill sharing request.',
      ),
      RequestFilter.pending => (
        Icons.mark_email_read_outlined,
        'No pending requests',
        'You are all caught up on requests waiting for a response.',
      ),
      RequestFilter.accepted => (
        Icons.handshake_outlined,
        'No accepted requests',
        'Accept a pending request to start your next skill sharing session.',
      ),
      RequestFilter.rejected => (
        Icons.cancel_outlined,
        'No rejected requests',
        'Rejected requests appear here in case you want to reopen them.',
      ),
      RequestFilter.completed => (
        Icons.verified_outlined,
        'No completed sessions yet',
        'Mark an accepted request as completed to track finished sessions.',
      ),
    };

    return EmptyStateView(
      icon: icon,
      title: title,
      subtitle: subtitle,
      actionLabel: controller.filter != RequestFilter.all
          ? 'View all requests'
          : null,
      onAction: controller.filter != RequestFilter.all
          ? () => controller.selectFilter(RequestFilter.all)
          : null,
    );
  }

  void _runTransition(
    BuildContext context,
    Future<void> Function() action,
    String feedback,
  ) {
    action();
    AppFeedback.show(context, feedback);
  }

  Color _accentForFilter(RequestFilter filter) => switch (filter) {
    RequestFilter.all => AppColors.primaryIndigo,
    RequestFilter.pending => AppColors.warning,
    RequestFilter.accepted => AppColors.primaryBlue,
    RequestFilter.rejected => AppColors.error,
    RequestFilter.completed => AppColors.success,
  };

  Future<void> _showNewRequestSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NewSkillRequestSheet(
        controller: controller,
        onSaved: (skillName, providerName) {
          AppFeedback.show(
            context,
            'Skill request saved for $skillName with $providerName',
            isSuccess: true,
          );
        },
      ),
    );
  }
}

class _NewSkillRequestSheet extends StatefulWidget {
  const _NewSkillRequestSheet({
    required this.controller,
    required this.onSaved,
  });

  final RequestsController controller;
  final void Function(String skillName, String providerName) onSaved;

  @override
  State<_NewSkillRequestSheet> createState() => _NewSkillRequestSheetState();
}

class _NewSkillRequestSheetState extends State<_NewSkillRequestSheet> {
  final TextEditingController _messageController = TextEditingController();
  late final List<DemoUser> _providers;
  late var _selectedSkill = DemoData.skills.first;
  late DemoUser _selectedProvider;
  RequestType _selectedType = RequestType.mentorship;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _providers = DemoData.users
        .where((u) => u.id != DemoData.currentUserId)
        .toList(growable: false);
    _selectedProvider = _providers.first;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _errorText = 'Please enter a short message');
      return;
    }
    if (widget.controller.hasPendingRequest(
      skillName: _selectedSkill.name,
      providerName: _selectedProvider.name,
    )) {
      setState(
        () => _errorText =
            'A pending request already exists for this skill and provider',
      );
      return;
    }
    widget.controller.createRequest(
      skillName: _selectedSkill.name,
      providerName: _selectedProvider.name,
      type: _selectedType,
      message: message,
      senderName: _selectedProvider.name,
      senderRole: _selectedProvider.role,
    );
    Navigator.of(context).pop();
    widget.onSaved(_selectedSkill.name, _selectedProvider.name);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New Skill Request',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _selectedSkill.id,
              decoration: const InputDecoration(labelText: 'Skill'),
              items: [
                for (final skill in DemoData.skills)
                  DropdownMenuItem(value: skill.id, child: Text(skill.name)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedSkill = DemoData.skillById(value));
              },
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            DropdownButtonFormField<String>(
              initialValue: _selectedProvider.id,
              decoration: const InputDecoration(labelText: 'Provider'),
              items: [
                for (final user in _providers)
                  DropdownMenuItem(value: user.id, child: Text(user.name)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedProvider = DemoData.userById(value));
              },
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            SegmentedButton<RequestType>(
              segments: const [
                ButtonSegment(
                  value: RequestType.mentorship,
                  label: Text('Mentor'),
                ),
                ButtonSegment(
                  value: RequestType.collaboration,
                  label: Text('Collab'),
                ),
                ButtonSegment(
                  value: RequestType.connection,
                  label: Text('Connect'),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (selection) {
                setState(() => _selectedType = selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            TextField(
              controller: _messageController,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Message',
                hintText: 'Share what you would like to work on...',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _submit,
              child: const Text('Save request'),
            ),
          ],
        ),
      ),
    );
  }
}
