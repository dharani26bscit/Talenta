import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/empty_state_view.dart';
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
      appBar: AppBar(title: const Text(AppStrings.requestsTitle)),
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
}
