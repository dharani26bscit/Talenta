import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/models/skill_category.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../domain/entities/highlight_item.dart';
import '../controllers/home_controller.dart';
import '../widgets/featured_skills_section.dart';
import '../widgets/greeting_banner.dart';
import '../widgets/highlight_card.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/recommended_people_section.dart';
import '../widgets/skill_categories_section.dart';

/// Talenta Home screen featuring branding, welcome banner, search bar,
/// skill categories, featured skills, recommended people, and community feed.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.controller,
    required this.savedCount,
    this.unreadNotifications = 0,
    this.unreadMessages = 0,
    this.onOpenNotifications,
    this.onOpenMessages,
    this.onPersonSelected,
    this.onNavigateToExplore,
    this.onCategorySelected,
    this.onSkillSelected,
    this.isSkillBookmarked,
    this.onToggleSkillBookmark,
    this.onOpenFavorites,
    this.onConnectPerson,
  });

  final HomeController controller;
  final int savedCount;
  final int unreadNotifications;
  final int unreadMessages;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenMessages;
  final ValueChanged<RecommendedPerson>? onPersonSelected;
  final VoidCallback? onNavigateToExplore;
  final ValueChanged<SkillCategory>? onCategorySelected;
  final ValueChanged<FeaturedSkill>? onSkillSelected;
  final bool Function(FeaturedSkill skill)? isSkillBookmarked;
  final ValueChanged<FeaturedSkill>? onToggleSkillBookmark;
  final VoidCallback? onOpenFavorites;
  final ValueChanged<RecommendedPerson>? onConnectPerson;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.md,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.hub_outlined,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.appName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                Text(
                  AppStrings.appTagline,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onOpenMessages,
            tooltip: 'Messages',
            icon: widget.unreadMessages > 0
                ? Badge(
                    label: Text('${widget.unreadMessages}'),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: colorScheme.onSurface,
                    ),
                  )
                : Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: colorScheme.onSurface,
                  ),
          ),
          IconButton(
            onPressed: widget.onOpenNotifications,
            tooltip: 'Notifications',
            icon: widget.unreadNotifications > 0
                ? Badge(
                    label: Text('${widget.unreadNotifications}'),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: colorScheme.onSurface,
                    ),
                  )
                : Icon(
                    Icons.notifications_none_rounded,
                    color: colorScheme.onSurface,
                  ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final controller = widget.controller;

          if (controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.status == ViewStatus.error) {
            return Center(
              child: Text(
                controller.errorMessage ?? 'Unable to load community home.',
              ),
            );
          }

          final categories = controller.filteredCategories;
          final featuredSkills = controller.filteredFeaturedSkills;
          final recommendedPeople = controller.filteredRecommendedPeople;
          final discussions = controller.filteredHighlights;
          final selectedCategory = controller.selectedCategory;
          final isSearching = controller.searchQuery.trim().isNotEmpty;
          final isFiltered = isSearching || selectedCategory != null;
          final noSearchMatches =
              isSearching &&
              categories.isEmpty &&
              featuredSkills.isEmpty &&
              recommendedPeople.isEmpty;

          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              key: const PageStorageKey('home_feed_scroll'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              children: [
                GreetingBanner(onExploreTap: widget.onNavigateToExplore),
                const SizedBox(height: AppSpacing.md),
                HomeSearchBar(
                  controller: _searchController,
                  query: controller.searchQuery,
                  onChanged: controller.updateSearchQuery,
                  onClear: () {
                    _searchController.clear();
                    controller.updateSearchQuery('');
                  },
                ),
                if (noSearchMatches) ...[
                  const SizedBox(height: AppSpacing.lg),
                  EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No results for "${controller.searchQuery.trim()}"',
                    subtitle:
                        'Try searching by skill name, category, or provider name.',
                    actionLabel: 'Reset search',
                    onAction: () {
                      _searchController.clear();
                      controller.clearSearchAndFilters();
                    },
                  ),
                ],
                if (categories.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'Skill Categories',
                    actionLabel: selectedCategory != null
                        ? 'Clear'
                        : (widget.onNavigateToExplore != null
                              ? AppStrings.homeSeeAll
                              : null),
                    onAction: selectedCategory != null
                        ? () => controller.selectCategory(null)
                        : widget.onNavigateToExplore,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SkillCategoriesSection(
                    categories: categories,
                    selectedCategoryId: controller.selectedCategoryId,
                    onCategoryTap: (category) {
                      controller.selectCategory(category.id);
                    },
                  ),
                ],
                if (featuredSkills.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: selectedCategory != null
                        ? '${selectedCategory.name} Skills'
                        : 'Featured Skills',
                    actionLabel: widget.onNavigateToExplore != null
                        ? (selectedCategory != null
                              ? 'View in Explorer'
                              : AppStrings.homeSeeAll)
                        : null,
                    onAction: () {
                      if (selectedCategory != null &&
                          widget.onCategorySelected != null) {
                        widget.onCategorySelected!(selectedCategory);
                      } else {
                        widget.onNavigateToExplore?.call();
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FeaturedSkillsSection(
                    skills: featuredSkills,
                    isBookmarked: widget.isSkillBookmarked,
                    onToggleBookmark: widget.onToggleSkillBookmark,
                    onSkillTap: (skill) {
                      if (widget.onSkillSelected != null) {
                        widget.onSkillSelected!(skill);
                      } else if (selectedCategory != null &&
                          widget.onCategorySelected != null) {
                        widget.onCategorySelected!(selectedCategory);
                      } else {
                        widget.onNavigateToExplore?.call();
                      }
                    },
                  ),
                ],
                if (recommendedPeople.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: selectedCategory != null
                        ? '${selectedCategory.name} Mentors'
                        : 'Recommended People',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final person in recommendedPeople.take(
                    isFiltered ? recommendedPeople.length : 3,
                  )) ...[
                    RecommendedPersonCard(
                      person: person,
                      onTap: widget.onPersonSelected != null
                          ? () => widget.onPersonSelected!(person)
                          : null,
                      onConnect: () => _handleConnect(context, person),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                  ],
                ],
                if (!isSearching) ...[
                  if (selectedCategory == null) ...[
                    const SizedBox(height: AppSpacing.md),
                    const SectionHeader(title: AppStrings.homeOverviewTitle),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            label: 'Members',
                            value: _formatCount(
                              controller.overview.activeMembers,
                            ),
                            icon: Icons.groups_2_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StatTile(
                            label: 'Saved',
                            value: '${widget.savedCount}',
                            icon: Icons.bookmark_outline_rounded,
                            usePurpleAccent: true,
                            onTap: widget.onOpenFavorites,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StatTile(
                            label: 'Posts',
                            value: '${controller.overview.weeklyPosts}',
                            icon: Icons.forum_outlined,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (discussions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(
                      title: selectedCategory != null
                          ? '${selectedCategory.name} Discussions'
                          : AppStrings.homeHighlightsTitle,
                      actionLabel: widget.onNavigateToExplore != null
                          ? AppStrings.homeSeeAll
                          : null,
                      onAction: widget.onNavigateToExplore,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final item in discussions) ...[
                      HighlightCard(
                        item: item,
                        onToggleLike: () => controller.toggleLike(item.id),
                      ),
                      const SizedBox(height: AppSpacing.sm + 4),
                    ],
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleConnect(BuildContext context, RecommendedPerson person) {
    widget.onConnectPerson?.call(person);
    AppFeedback.show(
      context,
      'Connection request saved for ${person.name}',
      isSuccess: true,
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      final thousands = (count / 1000).toStringAsFixed(1);
      return '${thousands}k';
    }
    return '$count';
  }
}
