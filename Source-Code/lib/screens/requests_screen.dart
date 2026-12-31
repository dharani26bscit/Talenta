import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/request_card.dart';

/// Searchable and filterable board of all community skill-sharing requests.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  final _searchController = TextEditingController();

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
        final items = widget.provider.filteredRequests;
        final hasActiveFilter = widget.provider.searchQuery.isNotEmpty ||
            widget.provider.directionFilter != RequestDirection.all ||
            widget.provider.statusFilter != null ||
            widget.provider.categoryFilter != null;

        return Scaffold(
          body: SafeArea(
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
                            'Skill Requests',
                            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${items.length} requests • Claim or post updates.',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      key: const ValueKey('requests_new_button'),
                      onPressed: () => AppRoutes.openNewRequestSheet(context, widget.provider),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Request Skill'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: widget.provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search skills, topics, or members...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: widget.provider.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.provider.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<RequestDirection>(
                  key: const ValueKey('requests_direction_toggle'),
                  segments: RequestDirection.values
                      .map((d) => ButtonSegment(value: d, label: Text(d.label)))
                      .toList(),
                  selected: {widget.provider.directionFilter},
                  onSelectionChanged: (values) =>
                      widget.provider.setDirectionFilter(values.first),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: widget.provider.statusFilter == null,
                        onSelected: (_) => widget.provider.setStatusFilter(null),
                      ),
                      const SizedBox(width: 8),
                      ...RequestStatus.values.map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status.label),
                            selected: widget.provider.statusFilter == status,
                            onSelected: (_) => widget.provider.setStatusFilter(
                              widget.provider.statusFilter == status ? null : status,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: SkillCategory.values.map((category) {
                      final selected = widget.provider.categoryFilter == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(category.icon, size: 16),
                          label: Text(category.label),
                          selected: selected,
                          onSelected: (_) => widget.provider.setCategoryFilter(
                            selected ? null : category,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 42, color: colors.onSurfaceVariant),
                          const SizedBox(height: 10),
                          Text(
                            'No matching skill requests',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try another keyword or clear your active filters.',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                          if (hasActiveFilter) ...[
                            const SizedBox(height: 14),
                            OutlinedButton(
                              onPressed: () {
                                _searchController.clear();
                                widget.provider.clearFilters();
                              },
                              child: const Text('Clear filters'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  ...items.map(
                    (req) => RequestCard(
                      request: req,
                      isFavorite: widget.provider.isFavorite(req.id),
                      onToggleFavorite: () => widget.provider.toggleFavorite(req.id),
                      onTap: () => AppRoutes.openRequestDetail(context, widget.provider, req),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
