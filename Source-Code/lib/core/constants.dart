import 'package:material_ui/material_ui.dart';

/// Application-wide constants for Talenta.
abstract final class AppConstants {
  static const String appName = 'Talenta';
  static const String appTagline = 'Community skill-sharing & update hub';
  static const String defaultMemberName = 'You (Community Member)';
  static const String demoEmail = 'demo@talenta.app';
  static const String demoPassword = 'talenta123';
  static const String demoName = 'Aarav Mehta';
  static const String defaultBio =
      'Community builder & peer mentor sharing mobile development, design, and startup skills.';
  static const List<String> defaultSkillsOffered = ['Flutter', 'Dart', 'Pitch Review'];
  static const List<String> defaultSkillsLearning = ['Spanish', 'Digital Illustration', 'Mobility'];

  static const String storageRequestsKey = 'talenta_skill_requests_v1';
  static const String storageThemeModeKey = 'talenta_theme_mode_v1';
  static const String storageAuthEmailKey = 'talenta_auth_email_v1';
  static const String storageAuthNameKey = 'talenta_auth_name_v1';
  static const String storageProfileBioKey = 'talenta_profile_bio_v1';
  static const String storageSkillsOfferedKey = 'talenta_skills_offered_v1';
  static const String storageSkillsLearningKey = 'talenta_skills_learning_v1';
  static const String storageChatThreadsKey = 'talenta_chat_threads_v1';
  static const String storageFavoriteIdsKey = 'talenta_favorite_ids_v1';
}

/// Visual metadata for skill categories.
extension SkillCategoryStyle on String {
  static IconData iconFor(String category) {
    switch (category) {
      case 'Technology':
        return Icons.computer_rounded;
      case 'Art':
        return Icons.palette_outlined;
      case 'Music':
        return Icons.music_note_outlined;
      case 'Languages':
        return Icons.translate;
      case 'Fitness':
        return Icons.fitness_center_rounded;
      case 'Business':
        return Icons.business_center_outlined;
      default:
        return Icons.auto_awesome_outlined;
    }
  }
}
