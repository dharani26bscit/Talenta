import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/talenta_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/community_screen.dart';
import 'screens/home_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/updates_screen.dart';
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
        onBrowseRequests: () => setState(() => _selectedIndex = 1),
        onOpenUpdates: () => setState(() => _selectedIndex = 2),
      ),
      RequestsScreen(provider: _provider),
      UpdatesScreen(provider: _provider),
      CommunityScreen(provider: _provider),
    ];

    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final unread = _provider.unreadUpdateCount;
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
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.handshake_outlined),
                        selectedIcon: Icon(Icons.handshake),
                        label: 'Requests',
                      ),
                      NavigationDestination(
                        icon: Badge(
                          isLabelVisible: unread > 0,
                          label: Text('$unread'),
                          child: const Icon(Icons.notifications_outlined),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: unread > 0,
                          label: Text('$unread'),
                          child: const Icon(Icons.notifications),
                        ),
                        label: 'Updates',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.groups_outlined),
                        selectedIcon: Icon(Icons.groups),
                        label: 'Community',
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
