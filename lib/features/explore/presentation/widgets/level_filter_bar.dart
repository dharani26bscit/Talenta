import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../controllers/explore_controller.dart';

/// Horizontal row of skill-level filter chips: All, Beginner, Intermediate, Advanced.
class LevelFilterBar extends StatelessWidget {
  const LevelFilterBar({
    super.key,
    required this.selectedLevel,
    required this.onSelected,
  });

  final SkillLevelFilter selectedLevel;
  final ValueChanged<SkillLevelFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: SkillLevelFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final level = SkillLevelFilter.values[index];
          final isSelected = level == selectedLevel;
          final accent = _accentFor(level);
          final tint = isDark
              ? accent.withValues(alpha: 0.22)
              : accent.withValues(alpha: 0.11);

          return ChoiceChip(
            label: Text(
              level.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected ? accent : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            selected: isSelected,
            showCheckmark: false,
            backgroundColor: theme.colorScheme.surface,
            selectedColor: tint,
            visualDensity: VisualDensity.compact,
            side: BorderSide(
              color: isSelected ? accent : theme.colorScheme.outline,
              width: isSelected ? 1.4 : 1,
            ),
            onSelected: (_) => onSelected(level),
          );
        },
      ),
    );
  }

  Color _accentFor(SkillLevelFilter level) => switch (level) {
    SkillLevelFilter.all => AppColors.primaryIndigo,
    SkillLevelFilter.beginner => const Color(0xFF0D9488),
    SkillLevelFilter.intermediate => AppColors.primaryBlue,
    SkillLevelFilter.advanced => AppColors.secondaryPurple,
  };
}
