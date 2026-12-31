import 'package:material_ui/material_ui.dart';

import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/request_card.dart';

/// Page displaying all skills the user has saved/favorited.
class SavedSkillsScreen extends StatelessWidget {
  const SavedSkillsScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final saved = provider.favoriteRequests;
        return Scaffold(
          appBar: AppBar(
            title: Text('Saved Skills (${saved.length})'),
          ),
          body: saved.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border_rounded, size: 48, color: colors.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text(
                          'No saved skills yet',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap the heart icon on any skill card to save it here for quick access.',
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.tonalIcon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.explore_outlined, size: 18),
                          label: const Text('Browse Skills'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  itemCount: saved.length,
                  itemBuilder: (context, index) {
                    final skill = saved[index];
                    return RequestCard(
                      request: skill,
                      isFavorite: true,
                      onToggleFavorite: () => provider.toggleFavorite(skill.id),
                      onTap: () => AppRoutes.openRequestDetail(context, provider, skill),
                    );
                  },
                ),
        );
      },
    );
  }
}
