import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/models/skill_category.dart';

/// Horizontal row of rounded skill category cards backed by [DemoData].
class SkillCategoriesSection extends StatelessWidget {
  const SkillCategoriesSection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<SkillCategory> categories;
  final ValueChanged<SkillCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 2),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isPurple = index.isOdd;
          final badgeBg = isPurple
              ? colorScheme.secondaryContainer
              : colorScheme.primaryContainer;
          final badgeFg = isPurple
              ? colorScheme.secondary
              : colorScheme.primary;

          return SizedBox(
            width: 136,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onCategoryTap(category),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md - 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm + 1),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Icon(
                          _resolveIcon(category.iconName),
                          color: badgeFg,
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        category.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${category.memberCount} members',
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _resolveIcon(String name) => switch (name) {
    'code' => Icons.code_rounded,
    'palette' => Icons.palette_outlined,
    'trending_up' => Icons.trending_up_rounded,
    'lightbulb' => Icons.lightbulb_outline_rounded,
    'auto_awesome' => Icons.auto_awesome_outlined,
    _ => Icons.category_outlined,
  };
}
