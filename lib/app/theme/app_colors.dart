import 'package:material_ui/material_ui.dart';

/// Brand palette and semantic color seeds for Talenta.
abstract final class AppColors {
  static const Color seed = Color(0xFF2F5BEA);
  static const Color accent = Color(0xFF00A896);
  static const Color warning = Color(0xFFE69F00);
  static const Color error = Color(0xFFD64550);

  // Light neutral surfaces
  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOutline = Color(0xFFE2E8F0);

  // Dark neutral surfaces
  static const Color darkBackground = Color(0xFF0F141E);
  static const Color darkSurface = Color(0xFF171E2B);
  static const Color darkOutline = Color(0xFF2A3446);
}
