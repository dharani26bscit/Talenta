import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import 'app_dependencies.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

/// Root widget configuring Material 3 themes and navigation shell.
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
    return ListenableBuilder(
      listenable: _dependencies.themeController,
      builder: (context, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _dependencies.themeController.themeMode,
          home: AppShell(dependencies: _dependencies),
        );
      },
    );
  }
}
