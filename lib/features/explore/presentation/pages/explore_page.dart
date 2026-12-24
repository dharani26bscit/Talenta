import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../messages/presentation/controllers/messages_controller.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../domain/entities/talent_item.dart';
import '../controllers/explore_controller.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/level_filter_bar.dart';
import '../widgets/talent_item_card.dart';
import 'favorites_page.dart';
import 'skill_details_page.dart';

/// Explore tab showcasing realistic skill cards with provider profiles,
/// categories, skill levels, availability, search, and offline requests.
class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.controller,
    this.requestsController,
    this.messagesController,
    this.onRequestSkill,
    this.onViewRequests,
  });

  final ExploreController controller;
  final RequestsController? requestsController;
  final MessagesController? messagesController;
  final ValueChanged<TalentItem>? onRequestSkill;
  final VoidCallback? onViewRequests;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    widget.controller.addListener(_syncSearchText);
  }

  void _syncSearchText() {
    if (!mounted) return;
    final desired = widget.controller.searchQuery;
    if (_searchController.text != desired) {
      _searchController.value = TextEditingValue(
        text: desired,
        selection: TextSelection.collapsed(offset: desired.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchText);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.exploreTitle),
        actions: [
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final savedCount = widget.controller.bookmarkedCount;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.controller.hasActiveFilters)
                    TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        widget.controller.clearFilters();
                      },
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 17),
                      label: const Text('Clear filters'),
                    ),
                  IconButton(
                    onPressed: () => _openFavorites(context),
                    tooltip: 'Saved favorites',
                    icon: savedCount > 0
                        ? Badge(
                            label: Text('$savedCount'),
                            child: const Icon(Icons.bookmark_rounded),
                          )
                        : const Icon(Icons.bookmark_outline_rounded),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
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
          final total = widget.controller.totalCount;
          final hasFilters = widget.controller.hasActiveFilters;
          final resultSummary = query.isNotEmpty
              ? '${items.length} of $total skills for "$query"'
              : hasFilters
              ? 'Showing ${items.length} of $total skills'
              : '$total skills available from verified mentors';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        resultSummary,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasFilters)
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          widget.controller.clearFilters();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('View all skills'),
                      ),
                  ],
                ),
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
              const SizedBox(height: AppSpacing.sm),
              LevelFilterBar(
                selectedLevel: widget.controller.selectedLevel,
                onSelected: widget.controller.selectLevel,
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Expanded(
                child: items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: query.isNotEmpty
                            ? 'No results for "$query"'
                            : AppStrings.exploreEmptyTitle,
                        subtitle:
                            'Try another category, skill level, or clear your filters to view all skills.',
                        actionLabel: hasFilters ? 'Clear filters' : null,
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                widget.controller.clearFilters();
                              }
                            : null,
                      )
                    : ListView.separated(
                        key: const PageStorageKey('explorer_list_scroll'),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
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
                            onTap: () => _openSkillDetails(context, item),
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
    AppFeedback.show(
      context,
      'Skill request saved for ${item.title}',
      isSuccess: true,
    );
  }

  void _openSkillDetails(BuildContext context, TalentItem item) {
    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        SkillDetailsPage(
          item: item,
          exploreController: widget.controller,
          requestsController: widget.requestsController,
          messagesController: widget.messagesController,
          onRequestSkill: widget.onRequestSkill,
          onViewRequests: widget.onViewRequests,
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        FavoritesPage(
          exploreController: widget.controller,
          requestsController: widget.requestsController,
          messagesController: widget.messagesController,
          onRequestSkill: widget.onRequestSkill,
          onViewRequests: widget.onViewRequests,
        ),
      ),
    );
  }
}
