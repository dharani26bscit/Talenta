import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/category_style.dart';
import '../../domain/entities/highlight_item.dart';

/// Horizontal carousel of featured community skills with favorite bookmarking.
class FeaturedSkillsSection extends StatelessWidget {
  const FeaturedSkillsSection({
    super.key,
    required this.skills,
    required this.onSkillTap,
    this.isBookmarked,
    this.onToggleBookmark,
  });

  final List<FeaturedSkill> skills;
  final ValueChanged<FeaturedSkill> onSkillTap;
  final bool Function(FeaturedSkill skill)? isBookmarked;
  final ValueChanged<FeaturedSkill>? onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;

    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: skills.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 4),
        itemBuilder: (context, index) {
          final item = skills[index];
          final skill = item.skill;
          final style = CategoryStyle.resolve(item.categoryName);
          final saved = isBookmarked?.call(item) ?? false;

          return SizedBox(
            width: 256,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSkillTap(item),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 5,
                      width: double.infinity,
                      color: style.accent,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm + 2,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: style.backgroundFor(brightness),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          style.icon,
                                          size: 13,
                                          color: style.accent,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            item.categoryName,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: style.accent,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (onToggleBookmark != null)
                                  IconButton(
                                    onPressed: () => onToggleBookmark!(item),
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(2),
                                    tooltip: saved
                                        ? 'Remove favorite'
                                        : 'Save favorite',
                                    icon: Icon(
                                      saved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_outline_rounded,
                                      size: 20,
                                      color: saved
                                          ? colorScheme.secondary
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm + 2),
                            Text(
                              skill.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                height: 1.25,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(
                                  Icons.people_outline_rounded,
                                  size: 15,
                                  color: style.accent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${skill.learnerCount} learners',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    skill.levelLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.end,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
