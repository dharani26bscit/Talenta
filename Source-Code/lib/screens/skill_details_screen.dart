import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../utils/date_formatter.dart';
import '../widgets/request_learn_sheet.dart';
import '../widgets/status_badge.dart';
import 'chat_screen.dart';

/// Learning format options a member can choose when requesting or joining a skill.
enum LearningOption {
  oneOnOne('1-on-1 Live', Icons.person_outline_rounded),
  smallGroup('Small Group', Icons.groups_outlined),
  asyncNotes('Async Review', Icons.menu_book_outlined);

  const LearningOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Full-screen Skill Details page showing description, mentor profile,
/// rating, learning options, and live session updates.
class SkillDetailsScreen extends StatefulWidget {
  const SkillDetailsScreen({
    super.key,
    required this.provider,
    required this.requestId,
  });

  final TalentaProvider provider;
  final String requestId;

  @override
  State<SkillDetailsScreen> createState() => _SkillDetailsScreenState();
}

class _SkillDetailsScreenState extends State<SkillDetailsScreen> {
  final _updateController = TextEditingController();
  LearningOption _selectedOption = LearningOption.oneOnOne;

  @override
  void dispose() {
    _updateController.dispose();
    super.dispose();
  }

  Future<void> _sendUpdate() async {
    final text = _updateController.text.trim();
    if (text.isEmpty) return;
    await widget.provider.postUpdate(
      requestId: widget.requestId,
      message: text,
      authorName: widget.provider.currentUserName,
    );
    _updateController.clear();
  }

  Future<void> _openRequestLearnForm(SkillRequest request) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => RequestLearnSheet(
        provider: widget.provider,
        request: request,
        initialOption: _selectedOption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final request = widget.provider.allRequests.firstWhere(
          (r) => r.id == widget.requestId,
          orElse: () => widget.provider.allRequests.first,
        );
        final mentor = widget.provider.members
            .where((m) => m.name.toLowerCase() == request.mentorName.toLowerCase())
            .firstOrNull;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Skill Details'),
            actions: [
              IconButton(
                key: const ValueKey('details_favorite_button'),
                onPressed: () => widget.provider.toggleFavorite(request.id),
                icon: Icon(
                  widget.provider.isFavorite(request.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: widget.provider.isFavorite(request.id)
                      ? const Color(0xFFF43F5E)
                      : null,
                ),
                tooltip: 'Toggle Favorite',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              // Hero banner with category & rating
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.secondary, colors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(request.category.icon, size: 15, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                request.category.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFBBF24)),
                              const SizedBox(width: 4),
                              Text(
                                request.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      request.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(status: request.status),
                        KindBadge(kind: request.kind),
                        UrgencyBadge(urgency: request.urgency),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Description card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.description,
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      _MetaRow(icon: Icons.schedule_rounded, label: 'Schedule', value: request.preferredSchedule),
                      const SizedBox(height: 6),
                      _MetaRow(icon: Icons.place_outlined, label: 'Mode / Place', value: request.locationOrMode),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Mentor Profile card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mentor Profile',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              request.mentorName.isNotEmpty
                                  ? request.mentorName.substring(0, 1).toUpperCase()
                                  : 'M',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  request.mentorName,
                                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  mentor?.role ?? 'Community Skill Mentor',
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF59E0B)),
                              const SizedBox(width: 3),
                              Text(
                                request.rating.toStringAsFixed(1),
                                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (mentor != null) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: mentor.skills
                              .map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact))
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${mentor.availability} • ~${mentor.avgResponseMinutes}m avg reply • ${mentor.sessionsCompleted} sessions',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Learning Options card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Learning Options',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose how you would like to learn or collaborate:',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: LearningOption.values.map((option) {
                          return ChoiceChip(
                            avatar: Icon(option.icon, size: 16),
                            label: Text(option.label),
                            selected: _selectedOption == option,
                            onSelected: (_) => setState(() => _selectedOption = option),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const ValueKey('book_learning_option_button'),
                          onPressed: () => _openRequestLearnForm(request),
                          icon: const Icon(Icons.school_outlined),
                          label: const Text('Request to Learn'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('open_skill_chat_button'),
                          onPressed: () {
                            final thread = widget.provider.openOrCreateThreadForRequest(request);
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (context) => ChatScreen(
                                  provider: widget.provider,
                                  threadId: thread.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                          label: Text('Chat with ${request.mentorName}'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (request.status == RequestStatus.pending) ...[
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => widget.provider.claimRequest(
                                  request.id,
                                  helperName: widget.provider.currentUserName,
                                ),
                                icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                                label: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => widget.provider.rejectRequest(
                                  request.id,
                                  authorName: widget.provider.currentUserName,
                                ),
                                icon: const Icon(Icons.cancel_outlined, size: 18),
                                label: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      ] else if (request.status == RequestStatus.accepted)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => widget.provider.markCompleted(
                              request.id,
                              authorName: widget.provider.currentUserName,
                            ),
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Mark Session Completed'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Updates thread
              Text(
                'Updates & Responses (${request.updates.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ...request.updates.map(
                (entry) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.authorName,
                                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              DateFormatter.relative(entry.timestamp),
                              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(entry.message, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _updateController,
                      decoration: const InputDecoration(
                        hintText: 'Post a status update or question...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendUpdate(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sendUpdate,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Post update',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
