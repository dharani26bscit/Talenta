import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../messages/presentation/controllers/messages_controller.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../domain/entities/talent_item.dart';
import '../controllers/explore_controller.dart';
import '../widgets/talent_item_card.dart';
import 'skill_details_page.dart';

/// Dedicated view listing all locally saved/bookmarked favorite skills.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.exploreController,
    this.requestsController,
    this.messagesController,
    this.onRequestSkill,
    this.onExploreMore,
    this.onViewRequests,
  });

  final ExploreController exploreController;
  final RequestsController? requestsController;
  final MessagesController? messagesController;
  final ValueChanged<TalentItem>? onRequestSkill;
  final VoidCallback? onExploreMore;
  final VoidCallback? onViewRequests;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Favorites')),
      body: ListenableBuilder(
        listenable: exploreController,
        builder: (context, _) {
          final favorites = exploreController.favoriteItems;

          if (favorites.isEmpty) {
            return EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved skills yet',
              subtitle:
                  'Tap the bookmark icon on any skill card to save it here for quick offline access.',
              actionLabel: onExploreMore != null ? 'Explore skills' : null,
              onAction: onExploreMore != null
                  ? () {
                      Navigator.of(context).pop();
                      onExploreMore!();
                    }
                  : null,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            itemCount: favorites.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.sm + 4),
            itemBuilder: (context, index) {
              final item = favorites[index];
              return TalentItemCard(
                item: item,
                onToggleBookmark: () =>
                    exploreController.toggleBookmark(item.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SkillDetailsPage(
                      item: item,
                      exploreController: exploreController,
                      requestsController: requestsController,
                      messagesController: messagesController,
                      onRequestSkill: onRequestSkill,
                      onViewRequests: onViewRequests,
                    ),
                  ),
                ),
                onRequest: onRequestSkill != null
                    ? () {
                        onRequestSkill!(item);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF0F766E),
                              content: Text(
                                'Skill sharing request saved for ${item.title} with ${item.author}',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      }
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
