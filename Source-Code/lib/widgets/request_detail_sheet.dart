import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../utils/date_formatter.dart';
import 'status_badge.dart';

/// Detail & live status update sheet for a single skill-sharing request.
class RequestDetailSheet extends StatefulWidget {
  const RequestDetailSheet({
    super.key,
    required this.provider,
    required this.requestId,
  });

  final TalentaProvider provider;
  final String requestId;

  @override
  State<RequestDetailSheet> createState() => _RequestDetailSheetState();
}

class _RequestDetailSheetState extends State<RequestDetailSheet> {
  final _updateController = TextEditingController();

  @override
  void dispose() {
    _updateController.dispose();
    super.dispose();
  }

  Future<void> _sendUpdate() async {
    final text = _updateController.text.trim();
    if (text.isEmpty) return;
    await widget.provider.postUpdate(requestId: widget.requestId, message: text);
    _updateController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final request = widget.provider.allRequests.firstWhere(
          (r) => r.id == widget.requestId,
          orElse: () => widget.provider.allRequests.first,
        );
        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(status: request.status),
                    KindBadge(kind: request.kind),
                    UrgencyBadge(urgency: request.urgency),
                    Text(
                      request.category.label,
                      style: textTheme.labelLarge?.copyWith(color: colors.primary, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  request.title,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  request.description,
                  style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(icon: Icons.person_outline, label: 'Posted by', value: request.requesterName),
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.handshake_outlined,
                        label: 'Coordinator / Helper',
                        value: request.helperName ?? 'Waiting for a volunteer',
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(icon: Icons.schedule, label: 'Schedule', value: request.preferredSchedule),
                      const SizedBox(height: 8),
                      _InfoRow(icon: Icons.place_outlined, label: 'Mode / Place', value: request.locationOrMode),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (request.status == RequestStatus.pending)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => widget.provider.claimRequest(
                            request.id,
                            helperName: widget.provider.currentUserName,
                          ),
                          icon: const Icon(Icons.thumb_up_alt_outlined),
                          label: const Text('Accept'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => widget.provider.rejectRequest(
                            request.id,
                            authorName: widget.provider.currentUserName,
                          ),
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Reject'),
                        ),
                      ),
                    ],
                  )
                else if (request.status == RequestStatus.accepted)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () => widget.provider.markCompleted(
                        request.id,
                        authorName: widget.provider.currentUserName,
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Mark Session Completed'),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Updates & Responses (${request.updates.length})',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    itemCount: request.updates.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = request.updates[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLowest,
                          border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.authorName,
                                    style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text(
                                  DateFormatter.relative(entry.timestamp),
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(entry.message, style: textTheme.bodyMedium),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _updateController,
                        decoration: const InputDecoration(
                          hintText: 'Post a status update or time confirmation...',
                          isDense: true,
                        ),
                        onSubmitted: (_) => _sendUpdate(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sendUpdate,
                      icon: const Icon(Icons.send_rounded),
                      tooltip: 'Post update',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
