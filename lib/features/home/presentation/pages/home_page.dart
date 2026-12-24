import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../controllers/home_controller.dart';
import '../widgets/active_members_row.dart';
import '../widgets/greeting_banner.dart';
import '../widgets/highlight_card.dart';

/// Community feed tab with gradient hero, active members, pulse stats, and posts.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.controller,
    required this.savedCount,
    this.onNavigateToExplore,
  });

  final HomeController controller;
  final int savedCount;
  final VoidCallback? onNavigateToExplore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.hub_outlined,
                color: Colors.white,
                size: 17,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            const Text(AppStrings.appName),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Notifications',
            icon: Icon(
              Icons.notifications_none_rounded,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.status == ViewStatus.error) {
            return Center(
              child: Text(
                controller.errorMessage ?? 'Unable to load community feed.',
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              key: const PageStorageKey('home_feed_scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              children: [
                GreetingBanner(onExploreTap: onNavigateToExplore),
                if (controller.activeMembers.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeader(title: 'Active Mentors'),
                  const SizedBox(height: AppSpacing.sm),
                  ActiveMembersRow(members: controller.activeMembers),
                ],
                const SizedBox(height: AppSpacing.md),
                const SectionHeader(title: AppStrings.homeOverviewTitle),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Members',
                        value: _formatCount(controller.overview.activeMembers),
                        icon: Icons.groups_2_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatTile(
                        label: 'Saved',
                        value: '$savedCount',
                        icon: Icons.bookmark_outline_rounded,
                        usePurpleAccent: true,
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
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: AppStrings.homeHighlightsTitle,
                  actionLabel: onNavigateToExplore != null
                      ? AppStrings.homeSeeAll
                      : null,
                  onAction: onNavigateToExplore,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in controller.highlights) ...[
                  HighlightCard(
                    item: item,
                    onToggleLike: () => controller.toggleLike(item.id),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                ],
              ],
            ),
          );
        },
      ),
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
