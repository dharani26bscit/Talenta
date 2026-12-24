import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../controllers/home_controller.dart';
import '../widgets/greeting_banner.dart';
import '../widgets/highlight_card.dart';

/// Home dashboard tab presenting an overview and starter highlights.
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
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.status == ViewStatus.error) {
            return Center(
              child: Text(controller.errorMessage ?? 'Unable to load home data.'),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                GreetingBanner(onExploreTap: onNavigateToExplore),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: AppStrings.homeOverviewTitle),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Modules',
                        value: '${controller.overview.activeModules}',
                        icon: Icons.widgets_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatTile(
                        label: 'Saved',
                        value: '$savedCount',
                        icon: Icons.bookmark_outline,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatTile(
                        label: 'Ready',
                        value: '${controller.overview.completionRate}%',
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: AppStrings.homeHighlightsTitle,
                  actionLabel: onNavigateToExplore != null ? 'See all' : null,
                  onAction: onNavigateToExplore,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in controller.highlights) ...[
                  HighlightCard(item: item),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
