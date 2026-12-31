import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/request_card.dart';
import 'chat_list_screen.dart';
import 'notifications_screen.dart';
import 'saved_skills_screen.dart';

/// Home screen featuring welcome text, search bar, skill categories, and featured skill.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.provider,
    required this.onBrowseRequests,
    required this.onOpenUpdates,
    this.onOpenProfile,
  });

  final TalentaProvider provider;
  final VoidCallback onBrowseRequests;
  final VoidCallback onOpenUpdates;
  final VoidCallback? onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  SkillCategory? _selectedCategory;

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
        final all = widget.provider.allRequests;
        final featured = all.firstWhere(
          (r) => r.status != RequestStatus.completed,
          orElse: () => all.first,
        );

        final matching = all.where((req) {
          if (_selectedCategory != null && req.category != _selectedCategory) {
            return false;
          }
          return req.matchesSearch(_query);
        }).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              // Welcome header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${widget.provider.currentUserName}',
                          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'SKILL SHARING ORGANIZED',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('home_notifications_button'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => NotificationsScreen(provider: widget.provider),
                      ),
                    ),
                    icon: Badge(
                      isLabelVisible: widget.provider.unreadUpdateCount > 0,
                      label: Text('${widget.provider.unreadUpdateCount}'),
                      child: const Icon(Icons.notifications_outlined, size: 20),
                    ),
                    tooltip: 'Notifications',
                  ),
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    key: const ValueKey('home_saved_button'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => SavedSkillsScreen(provider: widget.provider),
                      ),
                    ),
                    icon: const Icon(Icons.favorite_outline_rounded, size: 20),
                    tooltip: 'Saved Skills',
                  ),
                  const SizedBox(width: 4),
                  IconButton.filledTonal(
                    key: const ValueKey('home_chat_button'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (context) => ChatListScreen(provider: widget.provider),
                      ),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                    tooltip: 'Messages',
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonalIcon(
                    onPressed: () => AppRoutes.openNewRequestSheet(context, widget.provider),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Post'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search bar
              TextField(
                key: const ValueKey('home_search_field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search skills, mentors, or requests...',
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
              const SizedBox(height: 18),

              // Skill Categories
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Skill Categories',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: widget.onOpenUpdates,
                    child: const Text('Explore all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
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
              const SizedBox(height: 20),

              // Dashboard 2x2 summary grid
              Text(
                'Dashboard',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DashboardTile(
                      key: const ValueKey('dashboard_skills_offered'),
                      label: 'Skills Offered',
                      count: widget.provider.skillsOffered.length,
                      icon: Icons.volunteer_activism_outlined,
                      color: colors.primary,
                      onTap: widget.onOpenProfile ?? widget.onOpenUpdates,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DashboardTile(
                      key: const ValueKey('dashboard_skills_learning'),
                      label: 'Skills Learning',
                      count: widget.provider.skillsLearning.length,
                      icon: Icons.school_outlined,
                      color: colors.tertiary,
                      onTap: widget.onOpenProfile ?? widget.onOpenUpdates,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DashboardTile(
                      key: const ValueKey('dashboard_active_requests'),
                      label: 'Active Requests',
                      count: widget.provider.openCount + widget.provider.inProgressCount,
                      icon: Icons.pending_actions_rounded,
                      color: colors.secondary,
                      onTap: widget.onBrowseRequests,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DashboardTile(
                      key: const ValueKey('dashboard_completed_exchanges'),
                      label: 'Completed Exchanges',
                      count: widget.provider.completedCount,
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF059669),
                      onTap: widget.onBrowseRequests,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Featured Skill spotlight card
              Text(
                'Featured Skill',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.secondary, colors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.24),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(featured.category.icon, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                '${featured.category.label} • ${featured.kind.label}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          featured.urgency.label,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      featured.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      featured.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => AppRoutes.openRequestDetail(context, widget.provider, featured),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.primary,
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text('View & Respond'),
                        ),
                        OutlinedButton.icon(
                          onPressed: widget.onBrowseRequests,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
                          ),
                          icon: const Icon(Icons.view_list_rounded, size: 18),
                          label: const Text('All Requests'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Summary stats
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Pending',
                      count: widget.provider.openCount,
                      icon: Icons.hourglass_top_rounded,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Accepted',
                      count: widget.provider.inProgressCount,
                      icon: Icons.thumb_up_alt_outlined,
                      color: colors.tertiary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Completed',
                      count: widget.provider.completedCount,
                      icon: Icons.check_circle_outline,
                      color: colors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Filtered / recent requests
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCategory != null || _query.isNotEmpty
                        ? 'Matching Skills (${matching.length})'
                        : 'Recent Activity',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: widget.onBrowseRequests,
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (matching.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No matching skills found. Try clearing your search or category.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...matching.take(4).map(
                      (req) => RequestCard(
                        request: req,
                        isFavorite: widget.provider.isFavorite(req.id),
                        onToggleFavorite: () => widget.provider.toggleFavorite(req.id),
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

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
