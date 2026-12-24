import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Circular initials avatar with an optional blue-purple gradient ring.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    this.radius = 22,
    this.showGradientRing = false,
    this.isVerified = false,
  });

  final String initials;
  final double radius;
  final bool showGradientRing;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inner = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.subtleGradient,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppColors.primaryIndigo,
          fontSize: radius * 0.68,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );

    final avatar = showGradientRing
        ? Container(
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surface,
              ),
              child: inner,
            ),
          )
        : inner;

    if (!isVerified) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified,
              size: 14,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }
}
