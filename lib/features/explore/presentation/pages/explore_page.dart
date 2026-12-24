import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_style.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../domain/entities/talent_item.dart';
import '../controllers/explore_controller.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/talent_item_card.dart';

/// Explore tab showcasing realistic skill cards with provider profiles,
/// categories, skill levels, availability, search, and offline requests.
class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.controller,
    this.onRequestSkill,
  });

  final ExploreController controller;
  final ValueChanged<TalentItem>? onRequestSkill;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.exploreTitle)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          if (widget.controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.controller.status == ViewStatus.error) {
            return Center(
              child: Text(
                widget.controller.errorMessage ?? 'Unable to load skills.',
              ),
            );
          }

          final items = widget.controller.filteredItems;
          final query = widget.controller.searchQuery.trim();
          final resultSummary = query.isNotEmpty
              ? '${items.length} ${items.length == 1 ? 'result' : 'results'} for "$query"'
              : '${items.length} ${items.length == 1 ? 'skill' : 'skills'} available from verified mentors';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(resultSummary, style: theme.textTheme.bodyMedium),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm + 4,
                  AppSpacing.md,
                  AppSpacing.sm + 4,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: widget.controller.updateSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search skills, categories, or providers...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    suffixIcon: widget.controller.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.controller.updateSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'Clear search',
                          )
                        : null,
                  ),
                ),
              ),
              CategoryFilterBar(
                categories: widget.controller.categories,
                selectedCategory: widget.controller.selectedCategory,
                onSelected: widget.controller.selectCategory,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Expanded(
                child: items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: query.isNotEmpty
                            ? 'No results for "$query"'
                            : AppStrings.exploreEmptyTitle,
                        subtitle:
                            'Try searching by skill name, category, or provider name.',
                        actionLabel: widget.controller.hasActiveFilters
                            ? 'Reset search'
                            : null,
                        onAction: widget.controller.hasActiveFilters
                            ? () {
                                _searchController.clear();
                                widget.controller.clearFilters();
                              }
                            : null,
                      )
                    : ListView.separated(
                        key: const PageStorageKey('explorer_list_scroll'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.lg,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 4),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return TalentItemCard(
                            item: item,
                            onToggleBookmark: () =>
                                widget.controller.toggleBookmark(item.id),
                            onTap: () => _showSkillDetailsSheet(context, item),
                            onRequest: () => _handleRequest(context, item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleRequest(BuildContext context, TalentItem item) {
    widget.onRequestSkill?.call(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Skill request saved for ${item.title}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showSkillDetailsSheet(
    BuildContext context,
    TalentItem item,
  ) async {
    final style = CategoryStyle.resolve(item.category);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md + 4,
            AppSpacing.xs,
            AppSpacing.md + 4,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: style.backgroundFor(theme.brightness),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(style.icon, size: 14, color: style.accent),
                        const SizedBox(width: 5),
                        Text(
                          item.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: style.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    item.skillLevel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Text(item.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(item.description, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  AppAvatar(
                    initials: item.authorInitials,
                    radius: 26,
                    showGradientRing: true,
                    isVerified: item.isVerified,
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.author,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '${item.authorRole} · ${item.authorCompany}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.authorLocation} · ${item.authorSessions} sessions',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Text(item.authorBio, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 17,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Available: ${item.availability}',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _handleRequest(context, item);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Send Skill Request'),
              ),
            ],
          ),
        );
      },
    );
  }
}
