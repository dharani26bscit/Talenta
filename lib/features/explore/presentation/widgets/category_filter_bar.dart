import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/category_style.dart';

/// Horizontal scrollable row of icon-paired category filter chips.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isAll = category == AppStrings.exploreAllCategory;
          final isSelected = category == selectedCategory;
          final style = isAll ? null : CategoryStyle.resolve(category);
          final accent = style?.accent ?? theme.colorScheme.secondary;
          final bg = isSelected
              ? (style?.backgroundFor(brightness) ??
                    theme.colorScheme.secondaryContainer)
              : theme.colorScheme.surface;

          return FilterChip(
            avatar: isAll
                ? Icon(
                    Icons.grid_view_rounded,
                    size: 16,
                    color: isSelected
                        ? accent
                        : theme.colorScheme.onSurfaceVariant,
                  )
                : Icon(style!.icon, size: 16, color: accent),
            label: Text(
              category,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? accent : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            selected: isSelected,
            showCheckmark: false,
            backgroundColor: bg,
            selectedColor: bg,
            side: BorderSide(
              color: isSelected ? accent : theme.colorScheme.outline,
              width: isSelected ? 1.4 : 1,
            ),
            onSelected: (_) => onSelected(category),
          );
        },
      ),
    );
  }
}
