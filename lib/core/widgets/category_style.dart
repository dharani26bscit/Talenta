import 'package:material_ui/material_ui.dart';

/// Consistent icon and color styling for Talenta's 7 skill categories.
class CategoryStyle {
  const CategoryStyle({
    required this.icon,
    required this.accent,
    required this.tint,
    required this.darkTint,
  });

  final IconData icon;
  final Color accent;
  final Color tint;
  final Color darkTint;

  Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkTint : tint;

  static CategoryStyle resolve(String key) {
    final normalized = key.trim().toLowerCase();
    return switch (normalized) {
      'code' || 'coding' || 'cat_coding' => const CategoryStyle(
        icon: Icons.code_rounded,
        accent: Color(0xFF2563EB),
        tint: Color(0xFFEFF6FF),
        darkTint: Color(0xFF172554),
      ),
      'palette' || 'design' || 'cat_design' => const CategoryStyle(
        icon: Icons.palette_outlined,
        accent: Color(0xFF7C3AED),
        tint: Color(0xFFEDE9FE),
        darkTint: Color(0xFF2E1065),
      ),
      'restaurant' || 'cooking' || 'cat_cooking' => const CategoryStyle(
        icon: Icons.restaurant_menu_rounded,
        accent: Color(0xFFEA580C),
        tint: Color(0xFFFFF7ED),
        darkTint: Color(0xFF431407),
      ),
      'camera' || 'photography' || 'cat_photography' => const CategoryStyle(
        icon: Icons.camera_alt_outlined,
        accent: Color(0xFF4F46E5),
        tint: Color(0xFFEEF2FF),
        darkTint: Color(0xFF1E1B4B),
      ),
      'spa' || 'mehendi' || 'cat_mehendi' => const CategoryStyle(
        icon: Icons.spa_outlined,
        accent: Color(0xFFBE185D),
        tint: Color(0xFFFDF2F8),
        darkTint: Color(0xFF500724),
      ),
      'voice' || 'communication' || 'cat_communication' => const CategoryStyle(
        icon: Icons.record_voice_over_outlined,
        accent: Color(0xFF0D9488),
        tint: Color(0xFFF0FDFA),
        darkTint: Color(0xFF042F2E),
      ),
      'music' || 'cat_music' => const CategoryStyle(
        icon: Icons.music_note_rounded,
        accent: Color(0xFF9333EA),
        tint: Color(0xFFFAF5FF),
        darkTint: Color(0xFF3B0764),
      ),
      _ => const CategoryStyle(
        icon: Icons.auto_awesome_outlined,
        accent: Color(0xFF4F46E5),
        tint: Color(0xFFEEF2FF),
        darkTint: Color(0xFF1E1B4B),
      ),
    };
  }
}
