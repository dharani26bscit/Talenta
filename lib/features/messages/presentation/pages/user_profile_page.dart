import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/models/demo_user.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_style.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../controllers/messages_controller.dart';
import 'chat_page.dart';

/// Public profile screen for another community member with Message and
/// Request Skill actions.
class UserProfilePage extends StatefulWidget {
  const UserProfilePage({
    super.key,
    required this.user,
    required this.messagesController,
    this.requestsController,
    this.onRequestSkill,
  });

  final DemoUser user;
  final MessagesController messagesController;
  final RequestsController? requestsController;
  final VoidCallback? onRequestSkill;

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool _requestSent = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final user = widget.user;
    final primarySkill = user.skills.isNotEmpty
        ? user.skills.first
        : 'Skill Sharing';
    final alreadyRequested =
        _requestSent ||
        (widget.requestsController?.hasPendingRequest(
              skillName: primarySkill,
              providerName: user.name,
            ) ??
            false);

    return Scaffold(
      appBar: AppBar(title: Text(user.firstName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 72,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md + 4,
                    0,
                    AppSpacing.md + 4,
                    AppSpacing.md + 4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -28),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AppAvatar(
                              initials: user.initials,
                              radius: 30,
                              showGradientRing: true,
                              isVerified: user.isVerified,
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm + 4,
                                vertical: AppSpacing.xs + 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                              child: Text(
                                user.isMentor ? 'Provider' : 'Learner',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${user.role} · ${user.company}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.location,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm + 4),
                            Text(user.bio, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                _Metric(
                                  label: 'Rating',
                                  value: user.rating.toStringAsFixed(1),
                                ),
                                _Metric(
                                  label: 'Sessions',
                                  value: '${user.sessionsCompleted}',
                                ),
                                _Metric(
                                  label: 'Followers',
                                  value: '${user.followersCount}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Skills', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final skill in user.skills)
                    _buildSkillChip(theme, skill),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Availability', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.schedule_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
              ),
              title: Text(
                user.availability,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text('Local demo session availability'),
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
          child: Row(
            children: [
              if (widget.onRequestSkill != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: alreadyRequested
                        ? null
                        : () {
                            widget.onRequestSkill!();
                            setState(() => _requestSent = true);
                            AppFeedback.show(
                              context,
                              'Request saved for $primarySkill with ${user.name}',
                              isSuccess: true,
                            );
                          },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm + 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                    ),
                    icon: Icon(
                      alreadyRequested
                          ? Icons.check_circle_outline_rounded
                          : Icons.handshake_outlined,
                      size: 18,
                    ),
                    label: Text(alreadyRequested ? 'Requested' : 'Request'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    final conv = widget.messagesController
                        .openOrCreateConversation(
                          user,
                          skillTopic: primarySkill,
                        );
                    Navigator.of(context).push(
                      buildAppRoute<void>(
                        context,
                        ChatPage(
                          conversationId: conv.id,
                          messagesController: widget.messagesController,
                          requestsController: widget.requestsController,
                          onRequestSkill: widget.onRequestSkill,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm + 4,
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: const Text('Message'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillChip(ThemeData theme, String skill) {
    final style = CategoryStyle.resolve(skill);
    final isKnown = const {
      'coding',
      'design',
      'cooking',
      'photography',
      'mehendi',
      'communication',
      'music',
    }.contains(skill.trim().toLowerCase());
    final accent = isKnown ? style.accent : AppColors.primaryIndigo;
    final bg = isKnown
        ? style.backgroundFor(theme.brightness)
        : accent.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.22 : 0.1,
          );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isKnown ? style.icon : Icons.auto_awesome_outlined,
            size: 14,
            color: accent,
          ),
          const SizedBox(width: 6),
          Text(
            skill,
            style: theme.textTheme.labelMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
