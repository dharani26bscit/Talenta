import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talenta/app/app.dart';
import 'package:talenta/app/app_dependencies.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/features/explore/presentation/pages/explore_page.dart';
import 'package:talenta/features/explore/presentation/pages/skill_details_page.dart';
import 'package:talenta/features/home/presentation/pages/home_page.dart';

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

    // Home screen displays branding, welcome, search, categories, and skills.
    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Welcome back, Alex'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HomePage),
        matching: find.byType(TextField),
      ),
      findsOneWidget,
    );
    expect(find.text('Skill Categories'), findsOneWidget);

    // Select a category on Home and confirm live filtering + Clear action.
    final homeScrollable = find.descendant(
      of: find.byType(HomePage),
      matching: find.byType(Scrollable),
    ).first;
    await tester.tap(find.text('Design').first);
    await tester.pumpAndSettle();
    expect(find.text('Clear'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Design Skills'),
      200,
      scrollable: homeScrollable,
    );
    expect(find.text('Design Skills'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Clear'),
      -200,
      scrollable: homeScrollable,
    );
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    // Scroll Home to confirm Featured Skills and Recommended People render.
    await tester.scrollUntilVisible(
      find.text('Featured Skills'),
      250,
      scrollable: homeScrollable,
    );
    expect(find.text('Featured Skills'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recommended People'),
      250,
      scrollable: homeScrollable,
    );
    expect(find.text('Recommended People'), findsOneWidget);

    // Go to Explorer and enter a search query.
    final explorerSearch = find.descendant(
      of: find.byType(ExplorePage),
      matching: find.byType(TextField),
    );
    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();
    // Search with no matches shows proper empty state with Clear filters action.
    await tester.enterText(explorerSearch, 'unmatched-term');
    await tester.pump();
    expect(find.text('No results for "unmatched-term"'), findsOneWidget);
    expect(find.text('Clear filters'), findsWidgets);
    await tester.tap(find.text('Clear filters').last);
    await tester.pump();
    expect(find.text('Flutter Clean Architecture'), findsWidgets);

    // Test Beginner / Intermediate / Advanced filter chips and View all skills.
    await tester.tap(find.text('Advanced'));
    await tester.pump();
    expect(find.text('Flutter Performance Tuning'), findsWidgets);
    await tester.tap(find.text('View all skills'));
    await tester.pump();
    expect(find.text('Flutter Clean Architecture'), findsWidgets);

    // Re-enter query to verify state preservation across tab switches.
    await tester.enterText(explorerSearch, 'Material');
    await tester.pump();
    expect(find.text('Material 3 Design Systems'), findsWidgets);
    expect(find.text('Daniel Kim'), findsWidgets);
    expect(find.text('All Levels'), findsWidgets);
    expect(find.text('Wed · 5–7 PM'), findsWidgets);

    // Go to Requests, verify Provider/Learner, skill name, status label,
    // accept a pending request, and verify badge decrements.
    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('3 pending requests waiting for your reply'), findsOneWidget);
    expect(find.text('Learner'), findsWidgets);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Flutter Clean Architecture'), findsWidgets);

    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.text('2 pending requests waiting for your reply'), findsOneWidget);

    // Return to Explorer — search query MUST still be preserved without reset.
    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();
    final searchField = tester.widget<TextField>(explorerSearch);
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

  testWidgets('tapping a skill card opens SkillDetailsPage and sends request', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies.create(
      storage: InMemoryLocalStorage(),
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    final initialPending = dependencies.requestsController.pendingCount;

    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(ExplorePage),
        matching: find.text('Flutter Clean Architecture'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SkillDetailsPage), findsOneWidget);
    expect(find.text('Skill Details'), findsOneWidget);
    expect(find.text('About this skill'), findsOneWidget);
    expect(find.text('Skill Provider'), findsOneWidget);
    expect(find.text('Maya Patel'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Availability'),
      200,
      scrollable: find.descendant(
        of: find.byType(SkillDetailsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Availability'), findsOneWidget);
    expect(find.text('Tue & Thu · 7 PM'), findsOneWidget);
    expect(find.text('Request Skill Sharing'), findsOneWidget);

    await tester.tap(find.text('Request Skill Sharing'));
    await tester.pumpAndSettle();

    expect(find.text('Skill Sharing Requested'), findsOneWidget);
    expect(
      find.text(
        'Skill sharing request saved for Flutter Clean Architecture with Maya Patel',
      ),
      findsOneWidget,
    );
    expect(
      dependencies.requestsController.pendingCount,
      initialPending + 1,
    );
    expect(
      dependencies.requestsController.hasPendingRequest(
        skillName: 'Flutter Clean Architecture',
        providerName: 'Maya Patel',
      ),
      isTrue,
    );
  });
}
