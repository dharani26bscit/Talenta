import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/request_card.dart';

/// Explore screen for discovering community skills, categories, and mentors.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  SkillCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final offerings = widget.provider.allRequests.where((r) {
          if (_selectedCategory != null && r.category != _selectedCategory) {
            return false;
          }
          return true;
        }).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Text(
                'Explore Skills',
                style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Browse skill categories, mentors, and active community posts.',
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All Skills'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  ...SkillCategory.values.map(
                    (category) => ChoiceChip(
                      avatar: Icon(category.icon, size: 16),
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: (_) => setState(
                        () => _selectedCategory = _selectedCategory == category ? null : category,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Featured Mentors (${widget.provider.members.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 152,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.provider.members.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final member = widget.provider.members[index];
                    return SizedBox(
                      width: 225,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: colors.primaryContainer,
                                    child: Text(
                                      member.name.substring(0, 1),
                                      style: TextStyle(
                                        color: colors.onPrimaryContainer,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      member.name,
                                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                member.role,
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              Text(
                                member.skills.join(' • '),
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${member.sessionsCompleted} sessions • ~${member.avgResponseMinutes}m reply',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Community Posts (${offerings.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...offerings.map(
                (req) => RequestCard(
                  request: req,
                  onTap: () => AppRoutes.openRequestDetail(context, widget.provider, req),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
