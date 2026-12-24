import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/state/view_state.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/section_header.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/settings_section.dart';

/// Profile and preferences tab.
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
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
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
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              ProfileHeaderCard(profile: profile),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: AppStrings.profileAppearance),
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
                      leading: const Icon(Icons.info_outline),
                      title: const Text(AppStrings.profileVersion),
                      trailing: Text(profile.appVersion),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.account_tree_outlined),
                      title: Text(AppStrings.profileArchitecture),
                      trailing: Text(AppStrings.profileArchitectureValue),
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
}
