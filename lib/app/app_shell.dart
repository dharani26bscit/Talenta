import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../features/explore/presentation/pages/explore_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import 'app_dependencies.dart';

/// Root navigation shell hosting Home, Explore, and Profile tabs.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _selectedIndex.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    _selectedIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, currentIndex, _) {
        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: [
              ListenableBuilder(
                listenable: deps.exploreController,
                builder: (context, _) {
                  return HomePage(
                    controller: deps.homeController,
                    savedCount: deps.exploreController.bookmarkedCount,
                    onNavigateToExplore: () => _selectTab(1),
                  );
                },
              ),
              ExplorePage(controller: deps.exploreController),
              ProfilePage(
                controller: deps.profileController,
                themeController: deps.themeController,
              ),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: _selectTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: AppStrings.navHome,
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: AppStrings.navExplore,
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: AppStrings.navProfile,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
