import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/talenta_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/create_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/requests_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for the Talenta community skill-sharing app.
class TalentaApp extends StatefulWidget {
  const TalentaApp({super.key, this.provider});

  final TalentaProvider? provider;

  @override
  State<TalentaApp> createState() => _TalentaAppState();
}

class _TalentaAppState extends State<TalentaApp> {
  late final TalentaProvider _provider;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? TalentaProvider();
    _provider.initialize();
  }

  @override
  void dispose() {
    if (widget.provider == null) {
      _provider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        provider: _provider,
        onBrowseRequests: () => setState(() => _selectedIndex = 3),
        onOpenUpdates: () => setState(() => _selectedIndex = 1),
        onOpenProfile: () => setState(() => _selectedIndex = 4),
      ),
      ExploreScreen(provider: _provider),
      CreateScreen(
        provider: _provider,
        onCreated: () => setState(() => _selectedIndex = 3),
      ),
      RequestsScreen(provider: _provider),
      ProfileScreen(provider: _provider),
    ];

    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final openCount = _provider.openCount;
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _provider.themeMode,
          home: _provider.isAuthenticated
              ? Scaffold(
                  body: IndexedStack(index: _selectedIndex, children: destinations),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                    destinations: [
                      const NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.explore_outlined),
                        selectedIcon: Icon(Icons.explore_rounded),
                        label: 'Explore',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.add_circle_outline_rounded),
                        selectedIcon: Icon(Icons.add_circle_rounded),
                        label: 'Create',
                      ),
                      NavigationDestination(
                        icon: Badge(
                          isLabelVisible: openCount > 0,
                          label: Text('$openCount'),
                          child: const Icon(Icons.handshake_outlined),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: openCount > 0,
                          label: Text('$openCount'),
                          child: const Icon(Icons.handshake_rounded),
                        ),
                        label: 'Request',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Profile',
                      ),
                    ],
                  ),
                )
              : AuthScreen(provider: _provider),
        );
      },
    );
  }
}
