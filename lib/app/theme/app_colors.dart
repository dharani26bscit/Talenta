import 'package:material_ui/material_ui.dart';

/// Modern blue and purple palette paired with crisp white surfaces.
abstract final class AppColors {
  // Primary blue-to-purple brand tokens
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color secondaryPurple = Color(0xFF7C3AED);
  static const Color softViolet = Color(0xFFEDE9FE);
  static const Color softBlue = Color(0xFFEFF6FF);

  // Semantic accents
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF0F766E);
  static const Color teal = Color(0xFF0D9488);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Light mode — pure white backgrounds & subtle slate borders
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF8FAFC);
  static const Color lightUnreadSurface = Color(0xFFF3F6FF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightOutline = Color(0xFFE2E8F0);
  static const Color lightShadow = Color(0x142563EB);

  // Dark mode — deep navy-violet surfaces
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF12182B);
  static const Color darkSurfaceMuted = Color(0xFF182038);
  static const Color darkUnreadSurface = Color(0xFF17223B);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkOutline = Color(0xFF24304D);

  // Reusable brand gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primaryBlue, secondaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient subtleGradient = LinearGradient(
    colors: [softBlue, softViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
