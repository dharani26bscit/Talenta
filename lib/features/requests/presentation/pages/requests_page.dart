import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/demo_data.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../domain/entities/community_request.dart';
import '../controllers/requests_controller.dart';
import '../widgets/request_card.dart';

/// Requests tab for reviewing mentorship, collaboration, and connection invites.
class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key, required this.controller});

  final RequestsController controller;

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
                height: 40,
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
                    return FilterChip(
                      label: Text(_filterLabel(filter)),
                      selected: controller.filter == filter,
                      showCheckmark: false,
                      onSelected: (_) => controller.selectFilter(filter),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Expanded(
                child: items.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.mark_email_read_outlined,
                        title: AppStrings.requestsEmptyTitle,
                        subtitle: AppStrings.requestsEmptySubtitle,
                      )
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
                            onAccept: () =>
                                controller.acceptRequest(request.id),
                            onDecline: () =>
                                controller.declineRequest(request.id),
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

  String _filterLabel(RequestFilter filter) => switch (filter) {
    RequestFilter.all => 'All',
    RequestFilter.pending => 'Pending',
    RequestFilter.accepted => 'Accepted',
    RequestFilter.declined => 'Declined',
  };

  Future<void> _showNewRequestSheet(BuildContext context) async {
    final messageController = TextEditingController();
    var selectedSkill = DemoData.skills.first;
    var selectedType = RequestType.mentorship;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'New Skill Request',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSkill.id,
                    decoration: const InputDecoration(labelText: 'Skill'),
                    items: [
                      for (final skill in DemoData.skills)
                        DropdownMenuItem(
                          value: skill.id,
                          child: Text(skill.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setSheetState(() {
                        selectedSkill = DemoData.skillById(value);
                      });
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
                    selected: {selectedType},
                    onSelectionChanged: (selection) {
                      setSheetState(() {
                        selectedType = selection.first;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  TextField(
                    controller: messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      hintText: 'Share what you would like to work on...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () {
                      final message = messageController.text.trim();
                      if (message.isEmpty) return;
                      final currentUser = DemoData.currentUser;
                      controller.createRequest(
                        skillName: selectedSkill.name,
                        type: selectedType,
                        message: message,
                        senderName: currentUser.name,
                        senderRole: currentUser.role,
                      );
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Save request'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    messageController.dispose();
  }
}
