import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../utils/date_formatter.dart';
import 'status_badge.dart';

/// Premium Material 3 card displaying a community skill-sharing request or offer.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  final SkillRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.primary.withValues(alpha: 0.16),
                          colors.tertiary.withValues(alpha: 0.16),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(request.category.icon, size: 20, color: colors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.category.label,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          request.requesterName,
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  UrgencyBadge(urgency: request.urgency),
                  if (request.urgency != RequestUrgency.normal) const SizedBox(width: 6),
                  StatusBadge(status: request.status),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  KindBadge(kind: request.kind),
                  if (request.helperName != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Helper: ${request.helperName}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                request.title,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                request.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.45)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _MetaChip(icon: Icons.schedule_rounded, label: request.preferredSchedule),
                  _MetaChip(icon: Icons.place_outlined, label: request.locationOrMode),
                  _MetaChip(
                    icon: Icons.forum_outlined,
                    label: '${request.updates.length} ${request.updates.length == 1 ? 'update' : 'updates'}',
                  ),
                  _MetaChip(
                    icon: Icons.access_time_rounded,
                    label: DateFormatter.relative(request.updatedAt),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
