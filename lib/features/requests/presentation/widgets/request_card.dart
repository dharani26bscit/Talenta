import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/community_request.dart';

/// Rounded request card clearly displaying participant role (Provider/Learner),
/// skill name, request details, clean status label, and lifecycle actions.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onReject,
    required this.onComplete,
    required this.onReopen,
    this.onOpenProfile,
  });

  final CommunityRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onComplete;
  final VoidCallback onReopen;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = _colorForStatus(request.status);
    final isDark = theme.brightness == Brightness.dark;
    final partyAccent = request.isProvider
        ? AppColors.primaryBlue
        : AppColors.secondaryPurple;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 4, width: double.infinity, color: statusColor),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Participant + Provider/Learner role + Status badge
                InkWell(
                  onTap: onOpenProfile,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    AppAvatar(
                      initials: request.senderInitials,
                      radius: 21,
                      showGradientRing: request.status == RequestStatus.pending,
                      isVerified: request.isVerified,
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.senderName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: partyAccent.withValues(
                                    alpha: isDark ? 0.24 : 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  request.partyRoleLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: partyAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  request.senderRole,
                                  style: theme.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatusBadge(status: request.status),
                  ],
                ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                // Request details box: skill name, type, timestamp, message
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm + 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceMuted
                        : AppColors.lightSurfaceMuted,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (request.skillName.isNotEmpty) ...[
                            Icon(
                              Icons.auto_awesome_outlined,
                              size: 14,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                request.skillName,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ] else
                            const Spacer(),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${request.typeLabel} · ${request.timeAgo}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Text(request.message, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _buildActions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return switch (request.status) {
      RequestStatus.pending => Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm + 2,
                ),
              ),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: FilledButton(
              onPressed: onAccept,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm + 2,
                ),
              ),
              child: const Text('Accept'),
            ),
          ),
        ],
      ),
      RequestStatus.accepted => Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm + 2,
                ),
              ),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: FilledButton.icon(
              onPressed: onComplete,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm + 2,
                ),
              ),
              icon: const Icon(Icons.task_alt_rounded, size: 17),
              label: const Text('Complete'),
            ),
          ),
        ],
      ),
      RequestStatus.rejected => Row(
        children: [
          Expanded(
            child: Text(
              'This request was rejected',
              style: theme.textTheme.bodySmall,
            ),
          ),
          TextButton.icon(
            onPressed: onReopen,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 2,
                vertical: AppSpacing.xs,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.replay_rounded, size: 16),
            label: const Text('Reopen'),
          ),
        ],
      ),
      RequestStatus.completed => Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 6),
          Text(
            'Skill sharing session completed',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    };
  }

  static Color _colorForStatus(RequestStatus status) => switch (status) {
    RequestStatus.pending => AppColors.warning,
    RequestStatus.accepted => AppColors.primaryBlue,
    RequestStatus.rejected => AppColors.error,
    RequestStatus.completed => AppColors.success,
  };
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      RequestStatus.pending => (AppColors.warning, Icons.schedule_rounded),
      RequestStatus.accepted => (
        AppColors.primaryBlue,
        Icons.handshake_outlined,
      ),
      RequestStatus.rejected => (AppColors.error, Icons.cancel_outlined),
      RequestStatus.completed => (AppColors.success, Icons.verified_rounded),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
