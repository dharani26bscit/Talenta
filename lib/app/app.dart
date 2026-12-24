import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/data/demo_data.dart';
import '../features/auth/presentation/pages/welcome_page.dart';
import 'app_dependencies.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

/// Root widget configuring Material 3 themes, local demo auth gate, and shell.
class TalentaApp extends StatefulWidget {
  const TalentaApp({super.key, this.dependencies});

  final AppDependencies? dependencies;

  @override
  State<TalentaApp> createState() => _TalentaAppState();
}

class _TalentaAppState extends State<TalentaApp> {
  late final AppDependencies _dependencies;
  late final bool _ownsDependencies;

  @override
  void initState() {
    super.initState();
    _ownsDependencies = widget.dependencies == null;
    _dependencies = widget.dependencies ?? AppDependencies.create();
  }

  @override
  void dispose() {
    if (_ownsDependencies) {
      _dependencies.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listenable = Listenable.merge([
      _dependencies.themeController,
      _dependencies.authController,
      _dependencies.profileController,
    ]);

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final isSignedIn = _dependencies.authController.isAuthenticated;
        final profile = _dependencies.profileController.profile;
        final fallbackUser = DemoData.currentUser;

        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _dependencies.themeController.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: isSignedIn
                ? AppShell(
                    key: const ValueKey('app_shell'),
                    dependencies: _dependencies,
                  )
                : WelcomePage(
                    key: const ValueKey('welcome_page'),
                    demoUserName: profile?.name ?? fallbackUser.name,
                    demoUserRole: profile?.role ?? fallbackUser.role,
                    demoUserInitials:
                        profile?.initials ?? fallbackUser.initials,
                    onContinueAsDemoUser: () =>
                        _dependencies.authController.continueAsDemoUser(),
                  ),
          ),
        );
      },
    );
  }
}
