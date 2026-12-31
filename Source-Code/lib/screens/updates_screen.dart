import 'package:material_ui/material_ui.dart';

import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../utils/date_formatter.dart';
import '../widgets/status_badge.dart';

/// Chronological feed of structured updates across all skill-sharing threads.
class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final updates = provider.allUpdates;
        final unread = provider.unreadUpdateCount;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Updates',
                          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          unread > 0
                              ? '$unread unread status updates across threads'
                              : 'All community updates caught up',
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (unread > 0)
                    FilledButton.tonalIcon(
                      onPressed: provider.markAllUpdatesRead,
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: const Text('Mark read'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (updates.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No updates yet. Post or respond to a skill request to start a thread.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...updates.map((entry) {
                  final parentRequest = provider.allRequests.where((r) => r.id == entry.requestId).firstOrNull;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: parentRequest == null
                          ? null
                          : () => AppRoutes.openRequestDetail(context, provider, parentRequest),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (!entry.isRead)
                                  Container(
                                    width: 9,
                                    height: 9,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    entry.requestTitle,
                                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormatter.relative(entry.timestamp),
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(entry.message, style: textTheme.bodyMedium),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.person_outline, size: 15, color: colors.primary),
                                const SizedBox(width: 5),
                                Text(
                                  entry.authorName,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                if (entry.statusSnapshot != null) StatusBadge(status: entry.statusSnapshot!),
                              ],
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
