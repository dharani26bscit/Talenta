import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_style.dart';
import '../../../messages/presentation/controllers/messages_controller.dart';
import '../../../messages/presentation/pages/user_profile_page.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../../../core/data/demo_data.dart';
import '../../domain/entities/talent_item.dart';
import '../controllers/explore_controller.dart';

/// Full-screen skill details page displaying description, provider profile,
/// skill level, availability, favorite toggle, and a Request Skill Sharing CTA.
class SkillDetailsPage extends StatefulWidget {
  const SkillDetailsPage({
    super.key,
    required this.item,
    required this.exploreController,
    this.requestsController,
    this.messagesController,
    this.onRequestSkill,
    this.onViewRequests,
  });

  final TalentItem item;
  final ExploreController exploreController;
  final RequestsController? requestsController;
  final MessagesController? messagesController;
  final ValueChanged<TalentItem>? onRequestSkill;
  final VoidCallback? onViewRequests;

  @override
  State<SkillDetailsPage> createState() => _SkillDetailsPageState();
}

class _SkillDetailsPageState extends State<SkillDetailsPage> {
  bool _localRequestSent = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final style = CategoryStyle.resolve(widget.item.category);
    final brightness = theme.brightness;
    final listenable = widget.requestsController != null
        ? Listenable.merge([
            widget.exploreController,
            widget.requestsController!,
          ])
        : widget.exploreController;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        // Read the latest bookmark and request state so UI stays synced.
        final currentItem =
            widget.exploreController.findByTitle(widget.item.title) ??
            widget.item;
        final isAlreadyRequested =
            _localRequestSent ||
            (widget.requestsController?.hasPendingRequest(
                  skillName: currentItem.title,
                  providerName: currentItem.author,
                ) ??
                false);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Skill Details'),
            actions: [
              IconButton(
                onPressed: () =>
                    widget.exploreController.toggleBookmark(widget.item.id),
                tooltip: currentItem.isBookmarked
                    ? 'Remove favorite'
                    : 'Save favorite',
                icon: Icon(
                  currentItem.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: currentItem.isBookmarked
                      ? colorScheme.secondary
                      : colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              // Hero header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      style.backgroundFor(brightness),
                      brightness == Brightness.dark
                          ? AppColors.darkSurface
                          : Colors.white,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  border: Border.all(
                    color: style.accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm + 4,
                            vertical: AppSpacing.xs + 1,
                          ),
                          decoration: BoxDecoration(
                            color: style.accent,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(style.icon, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                currentItem.category,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm + 4,
                            vertical: AppSpacing.xs + 1,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.signal_cellular_alt_rounded,
                                size: 13,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                currentItem.skillLevel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      currentItem.title,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        _DetailStat(
                          icon: Icons.people_outline_rounded,
                          value: '${currentItem.memberCount}',
                          label: 'Learners',
                          color: style.accent,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        _DetailStat(
                          icon: Icons.star_rounded,
                          value: currentItem.authorRating.toStringAsFixed(1),
                          label: 'Rating',
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        _DetailStat(
                          icon: Icons.event_available_outlined,
                          value: '${currentItem.authorSessions}',
                          label: 'Sessions',
                          color: colorScheme.secondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Description card
              Text('About this skill', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Text(
                    currentItem.description,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Provider profile card
              Text('Skill Provider', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.messagesController == null
                      ? null
                      : () {
                          final provider = DemoData.users
                              .where((u) => u.name == currentItem.author)
                              .firstOrNull;
                          if (provider == null) return;
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => UserProfilePage(
                                user: provider,
                                messagesController: widget.messagesController!,
                                requestsController: widget.requestsController,
                                onRequestSkill: () =>
                                    widget.onRequestSkill?.call(currentItem),
                              ),
                            ),
                          );
                        },
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppAvatar(
                            initials: currentItem.authorInitials,
                            radius: 28,
                            showGradientRing: true,
                            isVerified: currentItem.isVerified,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentItem.author,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${currentItem.authorRole} · ${currentItem.authorCompany}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        currentItem.authorLocation,
                                        style: theme.textTheme.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        currentItem.authorBio,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Availability card
              Text('Availability', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm + 2),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Icon(
                          Icons.schedule_rounded,
                          color: colorScheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentItem.availability,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Skill level: ${currentItem.skillLevel} · Peer session',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm + 4,
                AppSpacing.md,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: isAlreadyRequested
                      ? null
                      : () => _handleRequest(context, currentItem),
                  style: FilledButton.styleFrom(
                    backgroundColor: isAlreadyRequested
                        ? AppColors.success
                        : AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.success.withValues(
                      alpha: 0.16,
                    ),
                    disabledForegroundColor: AppColors.success,
                  ),
                  icon: Icon(
                    isAlreadyRequested
                        ? Icons.check_circle_rounded
                        : Icons.handshake_outlined,
                    size: 20,
                  ),
                  label: Text(
                    isAlreadyRequested
                        ? 'Skill Sharing Requested'
                        : 'Request Skill Sharing',
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleRequest(BuildContext context, TalentItem item) {
    widget.onRequestSkill?.call(item);
    setState(() => _localRequestSent = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF0F766E),
          content: Text(
            'Skill sharing request saved for ${item.title} with ${item.author}',
          ),
          behavior: SnackBarBehavior.floating,
          action: widget.onViewRequests != null
              ? SnackBarAction(
                  label: 'View',
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    widget.onViewRequests!();
                  },
                )
              : null,
        ),
      );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: theme.textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}
