import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../utils/date_formatter.dart';

/// Filter options for the Notifications screen.
enum NotificationFilter {
  all('All'),
  requests('Requests'),
  acceptances('Acceptances'),
  completed('Completed');

  const NotificationFilter(this.label);

  final String label;
}

/// Notifications screen for skill requests, acceptances, and completed exchanges.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationFilter _filter = NotificationFilter.all;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final allUpdates = widget.provider.allUpdates;
        final unread = widget.provider.unreadUpdateCount;

        final filtered = allUpdates.where((entry) {
          switch (_filter) {
            case NotificationFilter.all:
              return true;
            case NotificationFilter.requests:
              return entry.statusSnapshot == RequestStatus.pending ||
                  entry.statusSnapshot == null;
            case NotificationFilter.acceptances:
              return entry.statusSnapshot == RequestStatus.accepted;
            case NotificationFilter.completed:
              return entry.statusSnapshot == RequestStatus.completed;
          }
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (unread > 0)
                TextButton.icon(
                  key: const ValueKey('mark_all_notifications_read'),
                  onPressed: widget.provider.markAllUpdatesRead,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: const Text('Mark read'),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: NotificationFilter.values.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter.label),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 42,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No notifications here',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Updates on skill requests, acceptances, and completed exchanges will appear here.',
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        if (_filter != NotificationFilter.all) ...[
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => setState(() => _filter = NotificationFilter.all),
                            child: const Text('Show All'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              else
                ...filtered.map((entry) {
                  final parentRequest = widget.provider.allRequests
                      .where((r) => r.id == entry.requestId)
                      .firstOrNull;
                  final (IconData icon, Color tint, String tag) = switch (entry.statusSnapshot) {
                    RequestStatus.accepted => (
                        Icons.thumb_up_alt_outlined,
                        colors.tertiary,
                        'Accepted',
                      ),
                    RequestStatus.completed => (
                        Icons.check_circle_outline,
                        colors.secondary,
                        'Completed Exchange',
                      ),
                    RequestStatus.rejected => (
                        Icons.cancel_outlined,
                        colors.error,
                        'Declined',
                      ),
                    _ => (
                        Icons.handshake_outlined,
                        colors.primary,
                        'Skill Request',
                      ),
                  };

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: parentRequest == null
                          ? null
                          : () => AppRoutes.openRequestDetail(
                                context,
                                widget.provider,
                                parentRequest,
                              ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: tint.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(icon, size: 20, color: tint),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (!entry.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          margin: const EdgeInsets.only(right: 6),
                                          decoration: BoxDecoration(
                                            color: colors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: tint.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          tag,
                                          style: TextStyle(
                                            color: tint,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        DateFormatter.relative(entry.timestamp),
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    entry.requestTitle,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    entry.message,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'By ${entry.authorName}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
