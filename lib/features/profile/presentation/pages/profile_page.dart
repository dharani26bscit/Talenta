import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/user_profile.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/settings_section.dart';

/// Community member profile, focus areas, and app preferences tab.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.controller,
    required this.themeController,
  });

  final ProfileController controller;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
        listenable: Listenable.merge([controller, themeController]),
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
              if (profile.skills.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: AppStrings.profileSkillsTitle),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final skill in profile.skills)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md - 2,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          skill,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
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
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    UserProfile profile,
  ) async {
    final nameController = TextEditingController(text: profile.name);
    final roleController = TextEditingController(text: profile.role);
    final bioController = TextEditingController(text: profile.bio);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Profile',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(labelText: 'Role'),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextField(
                controller: bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () {
                  final nextName = nameController.text.trim();
                  final nextRole = roleController.text.trim();
                  if (nextName.isEmpty || nextRole.isEmpty) return;
                  controller.updateProfile(
                    name: nextName,
                    role: nextRole,
                    bio: bioController.text.trim(),
                  );
                  Navigator.pop(sheetContext);
                },
                child: const Text('Save changes'),
              ),
            ],
          ),
        );
      },
    );

    nameController.dispose();
    roleController.dispose();
    bioController.dispose();
  }
}
