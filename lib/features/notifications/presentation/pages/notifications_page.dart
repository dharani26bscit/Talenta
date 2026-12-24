import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../controllers/notifications_controller.dart';
import '../widgets/notification_tile.dart';

/// Notifications screen displaying request updates and community messages
/// with working read/unread states persisted locally.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, required this.controller});

  final NotificationsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              if (controller.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton.icon(
                onPressed: controller.markAllAsRead,
                icon: const Icon(Icons.done_all_rounded, size: 17),
                label: const Text('Mark all read'),
              );
            },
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
                controller.errorMessage ?? 'Unable to load notifications.',
              ),
            );
          }

          final items = controller.filteredNotifications;
          final unread = controller.unreadCount;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  unread == 0
                      ? 'All caught up — no unread notifications'
                      : unread == 1
                      ? '1 unread notification'
                      : '$unread unread notifications',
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
                  itemCount: NotificationFilter.values.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final filter = NotificationFilter.values[index];
                    final count = controller.countForFilter(filter);
                    final isSelected = controller.filter == filter;
                    final accent = switch (filter) {
                      NotificationFilter.community => AppColors.secondaryPurple,
                      NotificationFilter.unread => AppColors.primaryBlue,
                      _ => AppColors.primaryIndigo,
                    };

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
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.lg,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 2),
                        itemBuilder: (context, index) {
                          final notification = items[index];
                          return NotificationTile(
                            notification: notification,
                            onTap: () => controller.markAsRead(notification.id),
                            onToggleRead: () =>
                                controller.toggleRead(notification.id),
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

  Widget _buildEmptyState(NotificationsController controller) {
    final (icon, title, subtitle) = switch (controller.filter) {
      NotificationFilter.unread => (
        Icons.mark_email_read_outlined,
        'No unread notifications',
        'You have read all recent request updates and community messages.',
      ),
      NotificationFilter.requests => (
        Icons.inbox_outlined,
        'No request updates yet',
        'Updates for pending, accepted, or completed requests show up here.',
      ),
      NotificationFilter.community => (
        Icons.forum_outlined,
        'No community messages yet',
        'New circle tips, comments, and meetup announcements show up here.',
      ),
      NotificationFilter.all => (
        Icons.notifications_none_rounded,
        'No notifications yet',
        'Check back later for skill requests and community updates.',
      ),
    };

    return EmptyStateView(
      icon: icon,
      title: title,
      subtitle: subtitle,
      actionLabel: controller.filter != NotificationFilter.all
          ? 'View all notifications'
          : null,
      onAction: controller.filter != NotificationFilter.all
          ? () => controller.selectFilter(NotificationFilter.all)
          : null,
    );
  }
}
