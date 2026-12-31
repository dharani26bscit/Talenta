import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/request_card.dart';

/// Sort orders supported on the Explore screen.
enum ExploreSortOption {
  newest('Newest'),
  highestRated('Highest Rated'),
  nameAZ('Name (A–Z)'),
  urgentFirst('Urgency');

  const ExploreSortOption(this.label);

  final String label;
}

/// Explore screen showing all available skills in a clean Grid or List view.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  SkillCategory? _selectedCategory;
  ExploreSortOption _sortOption = ExploreSortOption.newest;
  String _query = '';
  bool _isGridView = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final skills = widget.provider.allRequests.where((r) {
          if (_selectedCategory != null && r.category != _selectedCategory) {
            return false;
          }
          return r.matchesSearch(_query);
        }).toList();

        skills.sort((a, b) {
          switch (_sortOption) {
            case ExploreSortOption.newest:
              return b.updatedAt.compareTo(a.updatedAt);
            case ExploreSortOption.highestRated:
              final ratingCmp = b.rating.compareTo(a.rating);
              return ratingCmp != 0 ? ratingCmp : b.updatedAt.compareTo(a.updatedAt);
            case ExploreSortOption.nameAZ:
              return a.title.toLowerCase().compareTo(b.title.toLowerCase());
            case ExploreSortOption.urgentFirst:
              final urgencyCmp = b.urgency.index.compareTo(a.urgency.index);
              return urgencyCmp != 0 ? urgencyCmp : b.updatedAt.compareTo(a.updatedAt);
          }
        });

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore Skills',
                          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${skills.length} available skills across the community',
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  SegmentedButton<bool>(
                    key: const ValueKey('explore_view_toggle'),
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.grid_view_rounded, size: 18),
                        tooltip: 'Grid view',
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_list_rounded, size: 18),
                        tooltip: 'List view',
                      ),
                    ],
                    selected: {_isGridView},
                    onSelectionChanged: (values) => setState(() => _isGridView = values.first),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('explore_search_field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Filter available skills or mentors...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All Skills'),
                            selected: _selectedCategory == null,
                            onSelected: (_) => setState(() => _selectedCategory = null),
                          ),
                          const SizedBox(width: 8),
                          ...SkillCategory.values.map(
                            (category) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(category.icon, size: 16),
                                label: Text(category.label),
                                selected: _selectedCategory == category,
                                onSelected: (_) => setState(
                                  () => _selectedCategory = _selectedCategory == category ? null : category,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<ExploreSortOption>(
                    key: const ValueKey('explore_sort_button'),
                    initialValue: _sortOption,
                    tooltip: 'Sort skills',
                    onSelected: (option) => setState(() => _sortOption = option),
                    itemBuilder: (context) => ExploreSortOption.values
                        .map(
                          (option) => PopupMenuItem<ExploreSortOption>(
                            value: option,
                            child: Row(
                              children: [
                                Icon(
                                  option == _sortOption ? Icons.check_rounded : Icons.sort_rounded,
                                  size: 18,
                                  color: option == _sortOption ? colors.primary : colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Text(option.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sort_rounded, size: 16, color: colors.onPrimaryContainer),
                          const SizedBox(width: 6),
                          Text(
                            _sortOption.label,
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (skills.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.search_off_rounded, size: 40, color: colors.onSurfaceVariant),
                        const SizedBox(height: 8),
                        Text(
                          'No matching skills found',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _selectedCategory = null;
                            });
                          },
                          child: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_isGridView)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 720 ? 3 : 2;
                    return GridView.builder(
                      key: const ValueKey('explore_skills_grid'),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: skills.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 224,
                      ),
                      itemBuilder: (context, index) {
                        final skill = skills[index];
                        return _SkillGridTile(
                          skill: skill,
                          isFavorite: widget.provider.isFavorite(skill.id),
                          onToggleFavorite: () => widget.provider.toggleFavorite(skill.id),
                          onTap: () => AppRoutes.openRequestDetail(context, widget.provider, skill),
                        );
                      },
                    );
                  },
                )
              else
                Column(
                  key: const ValueKey('explore_skills_list'),
                  children: skills
                      .map(
                        (req) => RequestCard(
                          request: req,
                          isFavorite: widget.provider.isFavorite(req.id),
                          onToggleFavorite: () => widget.provider.toggleFavorite(req.id),
                          onTap: () => AppRoutes.openRequestDetail(context, widget.provider, req),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SkillGridTile extends StatelessWidget {
  const _SkillGridTile({
    required this.skill,
    required this.onTap,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final SkillRequest skill;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 82,
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.primary, colors.secondary, colors.tertiary],
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      skill.category.icon,
                      size: 34,
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            skill.category.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFBBF24)),
                            const SizedBox(width: 2),
                            Text(
                              skill.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.title,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.person_outline_rounded, size: 14, color: colors.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            skill.mentorName,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          skill.kind.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        InkWell(
                          key: ValueKey('grid_favorite_btn_${skill.id}'),
                          borderRadius: BorderRadius.circular(999),
                          onTap: onToggleFavorite,
                          child: Icon(
                            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: isFavorite ? const Color(0xFFF43F5E) : colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
