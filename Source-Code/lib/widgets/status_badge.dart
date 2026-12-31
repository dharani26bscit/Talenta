import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';

/// Compact status pill for a skill-sharing request.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (Color bg, Color fg, IconData icon) = switch (status) {
      RequestStatus.pending => (colors.primaryContainer, colors.onPrimaryContainer, Icons.hourglass_top_rounded),
      RequestStatus.accepted => (colors.tertiaryContainer, colors.onTertiaryContainer, Icons.thumb_up_alt_outlined),
      RequestStatus.rejected => (colors.errorContainer, colors.onErrorContainer, Icons.cancel_outlined),
      RequestStatus.completed => (colors.secondaryContainer, colors.onSecondaryContainer, Icons.check_circle_outline),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Compact pill distinguishing Seeking Help vs Offering Skill.
class KindBadge extends StatelessWidget {
  const KindBadge({super.key, required this.kind});

  final RequestKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isOffering = kind == RequestKind.offering;
    final bg = isOffering ? colors.tertiary.withValues(alpha: 0.12) : colors.primary.withValues(alpha: 0.10);
    final fg = isOffering ? colors.tertiary : colors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        kind.label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Compact urgency pill shown when a request is urgent or due this week.
class UrgencyBadge extends StatelessWidget {
  const UrgencyBadge({super.key, required this.urgency});

  final RequestUrgency urgency;

  @override
  Widget build(BuildContext context) {
    if (urgency == RequestUrgency.normal) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    final isUrgent = urgency == RequestUrgency.urgent;
    final bg = isUrgent ? colors.errorContainer : colors.surfaceContainerHighest;
    final fg = isUrgent ? colors.onErrorContainer : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isUrgent) ...[
            Icon(Icons.priority_high_rounded, size: 12, color: fg),
            const SizedBox(width: 2),
          ],
          Text(
            urgency.label,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
