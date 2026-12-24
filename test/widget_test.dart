import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talenta/app/app.dart';
import 'package:talenta/app/app_dependencies.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';

void main() {
  Finder navTab(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('navigates smoothly across all 4 tabs and preserves page state', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies.create(
      storage: InMemoryLocalStorage(),
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    // All 4 navigation destinations exist.
    expect(navTab('Home'), findsOneWidget);
    expect(navTab('Explorer'), findsOneWidget);
    expect(navTab('Requests'), findsOneWidget);
    expect(navTab('Profile'), findsOneWidget);

    // Home tab is shown initially.
    expect(find.text('Welcome back, Alex'), findsOneWidget);
    expect(find.text('Community Pulse'), findsOneWidget);

    // Go to Explorer and enter a search query.
    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Material');
    await tester.pump();
    expect(find.text('Material 3 Design Systems'), findsOneWidget);

    // Go to Requests, accept a pending request, verify badge decrements.
    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('3 pending requests waiting for your reply'), findsOneWidget);

    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.text('2 pending requests waiting for your reply'), findsOneWidget);

    // Return to Explorer — search query MUST still be preserved without reset.
    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();
    final searchField = tester.widget<TextField>(find.byType(TextField));
    expect(searchField.controller?.text, 'Material');

    // Switch to Profile and toggle Dark theme mode.
    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });
}
