import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../controllers/explore_controller.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/talent_item_card.dart';

/// Community discovery tab with search, category pills, and rounded cards.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.controller});

  final ExploreController controller;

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
                widget.controller.errorMessage ?? 'Unable to load items.',
              ),
            );
          }

          final items = widget.controller.filteredItems;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  AppStrings.exploreSubtitle,
                  style: theme.textTheme.bodyMedium,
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
                    hintText: AppStrings.exploreSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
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
                    ? const EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: AppStrings.exploreEmptyTitle,
                        subtitle: AppStrings.exploreEmptySubtitle,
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
}
