import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/highlight_item.dart';

/// Horizontal spotlight strip of active community members.
class ActiveMembersRow extends StatelessWidget {
  const ActiveMembersRow({super.key, required this.members});

  final List<CommunityMember> members;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: members.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final member = members[index];
          return SizedBox(
            width: 64,
            child: Column(
              children: [
                AppAvatar(
                  initials: member.initials,
                  radius: 23,
                  showGradientRing: true,
                  isVerified: member.isVerified,
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  member.name,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
