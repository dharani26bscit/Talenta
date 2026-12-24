import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../features/explore/domain/entities/talent_item.dart';
import '../features/explore/presentation/pages/explore_page.dart';
import '../features/explore/presentation/pages/favorites_page.dart';
import '../features/explore/presentation/pages/skill_details_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/messages/presentation/pages/messages_page.dart';
import '../features/messages/presentation/pages/user_profile_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/requests/domain/entities/community_request.dart';
import '../features/requests/presentation/pages/requests_page.dart';
import 'app_dependencies.dart';
import 'app_route.dart';

/// Root navigation shell hosting Home, Explorer, Requests, and Profile tabs.
///
/// All pages stay mounted in a [_SmoothIndexedStack] so scroll positions,
/// search queries, filters, and controller states are never reset when
/// switching tabs.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  final PageStorageBucket _storageBucket = PageStorageBucket();
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    final deps = widget.dependencies;
    void handleRequestSkill(TalentItem item) {
      deps.requestsController.createRequest(
        skillName: item.title,
        providerName: item.author,
        type: RequestType.mentorship,
        message:
            'Hi ${item.author}! I would love to learn ${item.title} (${item.skillLevel}) during ${item.availability}.',
        senderName: item.author,
        senderRole: item.authorRole,
      );
    }

    void openFavorites() {
      Navigator.of(context).push(
        buildAppRoute<void>(
          context,
          FavoritesPage(
            exploreController: deps.exploreController,
            requestsController: deps.requestsController,
            messagesController: deps.messagesController,
            onRequestSkill: handleRequestSkill,
            onExploreMore: () => _selectTab(1),
            onViewRequests: () => _selectTab(2),
          ),
        ),
      );
    }

    void openMessages() {
      Navigator.of(context).push(
        buildAppRoute<void>(
          context,
          MessagesPage(
            controller: deps.messagesController,
            requestsController: deps.requestsController,
          ),
        ),
      );
    }

    void openNotifications() {
      Navigator.of(context).push(
        buildAppRoute<void>(
          context,
          NotificationsPage(controller: deps.notificationsController),
        ),
      );
    }

    // Build the tab subtree list once so widgets are preserved across switches.
    _pages = [
      ListenableBuilder(
        listenable: Listenable.merge([
          deps.exploreController,
          deps.notificationsController,
          deps.messagesController,
        ]),
        builder: (context, _) {
          return HomePage(
            controller: deps.homeController,
            savedCount: deps.exploreController.bookmarkedCount,
            unreadNotifications: deps.notificationsController.unreadCount,
            unreadMessages: deps.messagesController.totalUnreadCount,
            onOpenNotifications: openNotifications,
            onOpenMessages: openMessages,
            onPersonSelected: (person) {
              Navigator.of(context).push(
                buildAppRoute<void>(
                  context,
                  UserProfilePage(
                    user: person,
                    messagesController: deps.messagesController,
                    requestsController: deps.requestsController,
                    onRequestSkill: () {
                      deps.requestsController.createRequest(
                        skillName: person.skills.first,
                        providerName: person.name,
                        type: RequestType.connection,
                        message:
                            'Would love to connect and learn more about ${person.skills.first}.',
                        senderName: person.name,
                        senderRole: person.role,
                      );
                    },
                  ),
                ),
              );
            },
            onNavigateToExplore: () => _selectTab(1),
            onOpenFavorites: openFavorites,
            onCategorySelected: (category) {
              deps.exploreController.selectCategory(category.name);
              _selectTab(1);
            },
            isSkillBookmarked: (featured) =>
                deps.exploreController.isBookmarkedByTitle(featured.skill.name),
            onToggleSkillBookmark: (featured) {
              final match = deps.exploreController.findByTitle(
                featured.skill.name,
              );
              if (match != null) {
                deps.exploreController.toggleBookmark(match.id);
              }
            },
            onSkillSelected: (featured) {
              final match = deps.exploreController.findByTitle(
                featured.skill.name,
              );
              if (match == null) {
                deps.exploreController.selectCategory(featured.categoryName);
                _selectTab(1);
                return;
              }
              Navigator.of(context).push(
                buildAppRoute<void>(
                  context,
                  SkillDetailsPage(
                    item: match,
                    exploreController: deps.exploreController,
                    requestsController: deps.requestsController,
                    messagesController: deps.messagesController,
                    onRequestSkill: handleRequestSkill,
                    onViewRequests: () => _selectTab(2),
                  ),
                ),
              );
            },
            onConnectPerson: (person) {
              deps.requestsController.createRequest(
                skillName: person.skills.first,
                providerName: person.name,
                type: RequestType.connection,
                message:
                    'Would love to connect and learn more about ${person.skills.first}.',
                senderName: person.name,
                senderRole: person.role,
              );
            },
          );
        },
      ),
      ExplorePage(
        controller: deps.exploreController,
        requestsController: deps.requestsController,
        messagesController: deps.messagesController,
        onRequestSkill: handleRequestSkill,
        onViewRequests: () => _selectTab(2),
      ),
      RequestsPage(
        controller: deps.requestsController,
        messagesController: deps.messagesController,
      ),
      ProfilePage(
        controller: deps.profileController,
        themeController: deps.themeController,
        authController: deps.authController,
        exploreController: deps.exploreController,
        requestsController: deps.requestsController,
        onOpenFavorites: openFavorites,
      ),
    ];
  }

  @override
  void dispose() {
    _selectedIndex.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex.value == index) return;
    _selectedIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, currentIndex, _) {
        return Scaffold(
          body: PageStorage(
            bucket: _storageBucket,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: _SmoothIndexedStack(
                  index: currentIndex,
                  children: _pages,
                ),
              ),
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: ListenableBuilder(
              listenable: deps.requestsController,
              builder: (context, _) {
                final pendingCount = deps.requestsController.pendingCount;

                return NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: _selectTab,
                  animationDuration: const Duration(milliseconds: 220),
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: AppStrings.navHome,
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: AppStrings.navExplore,
                    ),
                    NavigationDestination(
                      icon: _RequestsBadgeIcon(
                        count: pendingCount,
                        icon: Icons.inbox_outlined,
                      ),
                      selectedIcon: _RequestsBadgeIcon(
                        count: pendingCount,
                        icon: Icons.inbox_rounded,
                      ),
                      label: AppStrings.navRequests,
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: AppStrings.navProfile,
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Keeps all tab children alive while smoothly fading between the active tab
/// and pausing hit-testing, semantics, and tickers on hidden tabs.
class _SmoothIndexedStack extends StatelessWidget {
  const _SmoothIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  static const Duration _duration = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _TabLayer(
            isActive: i == index,
            duration: _duration,
            child: children[i],
          ),
      ],
    );
  }
}

class _TabLayer extends StatelessWidget {
  const _TabLayer({
    required this.isActive,
    required this.duration,
    required this.child,
  });

  final bool isActive;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isActive,
      child: ExcludeSemantics(
        excluding: !isActive,
        child: TickerMode(
          enabled: isActive,
          child: AnimatedOpacity(
            opacity: isActive ? 1 : 0,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _RequestsBadgeIcon extends StatelessWidget {
  const _RequestsBadgeIcon({required this.count, required this.icon});

  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return Icon(icon);

    return Badge(label: Text('$count'), child: Icon(icon));
  }
}
