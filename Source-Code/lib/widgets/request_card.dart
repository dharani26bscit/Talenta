import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../utils/date_formatter.dart';
import 'status_badge.dart';

/// Premium Material 3 skill card displaying image placeholder, skill name,
/// mentor name, category, and rating.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final SkillRequest request;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder banner with category badge & rating pill
            Container(
              height: 112,
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary.withValues(alpha: 0.88),
                    colors.secondary.withValues(alpha: 0.88),
                    colors.tertiary.withValues(alpha: 0.90),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      request.category.icon,
                      size: 44,
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(request.category.icon, size: 14, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(
                              request.category.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded, size: 15, color: Color(0xFFFBBF24)),
                                const SizedBox(width: 4),
                                Text(
                                  request.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (onToggleFavorite != null) ...[
                            const SizedBox(width: 6),
                            Material(
                              color: Colors.black.withValues(alpha: 0.28),
                              shape: const CircleBorder(),
                              child: InkWell(
                                key: ValueKey('favorite_btn_${request.id}'),
                                customBorder: const CircleBorder(),
                                onTap: onToggleFavorite,
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: isFavorite ? const Color(0xFFF43F5E) : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      KindBadge(kind: request.kind),
                      const SizedBox(width: 6),
                      UrgencyBadge(urgency: request.urgency),
                      const Spacer(),
                      StatusBadge(status: request.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Skill name
                  Text(
                    request.title,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  // Mentor name
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 16, color: colors.primary),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Mentor: ${request.mentorName}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    request.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.45)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _MetaChip(icon: Icons.schedule_rounded, label: request.preferredSchedule),
                      _MetaChip(icon: Icons.place_outlined, label: request.locationOrMode),
                      _MetaChip(
                        icon: Icons.access_time_rounded,
                        label: DateFormatter.relative(request.updatedAt),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
