import 'package:material_ui/material_ui.dart';

import '../../../../app/app_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/category_style.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../explore/presentation/controllers/explore_controller.dart';
import '../../../requests/presentation/controllers/requests_controller.dart';
import '../../domain/entities/user_profile.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/settings_section.dart';
import 'edit_profile_page.dart';

/// Member profile screen featuring demo avatar, name, bio, skills offered,
/// skills learning, live profile statistics, and offline preferences.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.controller,
    required this.themeController,
    this.authController,
    this.exploreController,
    this.requestsController,
    this.onOpenFavorites,
  });

  final ProfileController controller;
  final ThemeController themeController;
  final AuthController? authController;
  final ExploreController? exploreController;
  final RequestsController? requestsController;
  final VoidCallback? onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final listenable = Listenable.merge([
      controller,
      themeController,
      ?exploreController,
      ?requestsController,
    ]);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final profile = controller.profile;
              if (profile == null) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => _showEditProfileSheet(context, profile),
                tooltip: 'Edit profile',
                icon: const Icon(Icons.edit_outlined),
              );
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListenableBuilder(
        listenable: listenable,
        builder: (context, _) {
          if (controller.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.status == ViewStatus.error) {
            return Center(
              child: Text(controller.errorMessage ?? 'Unable to load profile.'),
            );
          }

          final profile = controller.profile;
          if (profile == null) {
            return const SizedBox.shrink();
          }

          final savedFavorites = exploreController?.bookmarkedCount ?? 0;
          final completedRequests =
              requestsController?.completedCount ?? profile.sessionsCompleted;

          return ListView(
            key: const PageStorageKey('profile_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: [
              ProfileHeaderCard(profile: profile),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Profile Statistics'),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Offered',
                      value: '${profile.skillsOffered.length}',
                      icon: Icons.workspace_premium_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      label: 'Learning',
                      value: '${profile.skillsLearning.length}',
                      icon: Icons.school_outlined,
                      usePurpleAccent: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Saved',
                      value: '$savedFavorites',
                      icon: Icons.bookmark_outline_rounded,
                      usePurpleAccent: true,
                      onTap: onOpenFavorites,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      label: 'Completed',
                      value: '$completedRequests',
                      icon: Icons.verified_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Skills Offered'),
              const SizedBox(height: AppSpacing.sm),
              _SkillListCard(
                skills: profile.skillsOffered,
                fallbackAccent: AppColors.primaryBlue,
                emptyLabel: 'No skills offered yet.',
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Skills Learning'),
              const SizedBox(height: AppSpacing.sm),
              _SkillListCard(
                skills: profile.skillsLearning,
                fallbackAccent: AppColors.secondaryPurple,
                emptyLabel: 'No learning goals added yet.',
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: AppStrings.profilePreferences),
              const SizedBox(height: AppSpacing.sm),
              SettingsSection(
                themeMode: themeController.themeMode,
                onThemeModeChanged: themeController.setThemeMode,
                notificationsEnabled: profile.notificationsEnabled,
                onNotificationsChanged: controller.toggleNotifications,
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: AppStrings.profileAbout),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.info_outline_rounded,
                        color: colorScheme.primary,
                      ),
                      title: const Text(AppStrings.profileVersion),
                      trailing: Text(
                        profile.appVersion,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.account_tree_outlined,
                        color: colorScheme.secondary,
                      ),
                      title: const Text(AppStrings.profileArchitecture),
                      trailing: Text(
                        AppStrings.profileArchitectureValue,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (authController != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.error,
                    ),
                    title: Text(
                      'Log Out',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Return to Welcome screen (local data is kept)',
                    ),
                    onTap: () => _confirmLogout(context),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Log out of demo mode?'),
          content: const Text(
            'Your saved skills, requests, notifications, and profile edits stay safely stored on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await authController?.logout();
    }
  }

  void _showEditProfileSheet(BuildContext context, UserProfile profile) {
    Navigator.of(context).push(
      buildAppRoute<void>(
        context,
        EditProfilePage(profile: profile, controller: controller),
      ),
    );
  }
}

class _SkillListCard extends StatelessWidget {
  const _SkillListCard({
    required this.skills,
    required this.fallbackAccent,
    required this.emptyLabel,
  });

  final List<String> skills;
  final Color fallbackAccent;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: skills.isEmpty
            ? Text(emptyLabel, style: theme.textTheme.bodyMedium)
            : Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final skill in skills)
                    _buildSkillChip(theme, brightness, skill),
                ],
              ),
      ),
    );
  }

  Widget _buildSkillChip(
    ThemeData theme,
    Brightness brightness,
    String skill,
  ) {
    final style = CategoryStyle.resolve(skill);
    final knownCategory = const {
      'coding',
      'design',
      'cooking',
      'photography',
      'mehendi',
      'communication',
      'music',
    }.contains(skill.trim().toLowerCase());
    final accent = knownCategory ? style.accent : fallbackAccent;
    final bg = knownCategory
        ? style.backgroundFor(brightness)
        : accent.withValues(alpha: brightness == Brightness.dark ? 0.22 : 0.1);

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
            knownCategory ? style.icon : Icons.auto_awesome_outlined,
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
