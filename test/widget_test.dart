import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talenta/app/app.dart';
import 'package:talenta/app/app_dependencies.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/core/storage/local_storage_service.dart';
import 'package:talenta/features/auth/presentation/pages/welcome_page.dart';
import 'package:talenta/features/explore/presentation/pages/explore_page.dart';
import 'package:talenta/features/explore/presentation/pages/favorites_page.dart';
import 'package:talenta/features/explore/presentation/pages/skill_details_page.dart';
import 'package:talenta/features/home/presentation/pages/home_page.dart';
import 'package:talenta/features/messages/presentation/pages/chat_page.dart';
import 'package:talenta/features/messages/presentation/pages/messages_page.dart';
import 'package:talenta/features/messages/presentation/pages/user_profile_page.dart';
import 'package:talenta/features/notifications/presentation/pages/notifications_page.dart';
import 'package:talenta/features/profile/presentation/pages/edit_profile_page.dart';

void main() {
  Finder navTab(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('navigates smoothly across all 4 tabs and preserves page state', (
    WidgetTester tester,
  ) async {
    final dependencies = AppDependencies.create(
      storage: InMemoryLocalStorage(),
      initialSignedIn: true,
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

    // Switch to Profile and verify avatar, bio, skills offered/learning, stats,
    // and Dark theme toggle.
    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('AM'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Profile Statistics'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Profile Statistics'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Skills Offered'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Skills Offered'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Skills Learning'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Skills Learning'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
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
      initialSignedIn: true,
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

  testWidgets('accept, reject, and complete update UI and storage immediately', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();

    // Accept the first pending request (r1: Elena Brooks).
    await tester.tap(find.text('Accept').first);
    await tester.pump();
    expect(find.text('2 pending requests waiting for your reply'), findsOneWidget);
    expect(find.text('Accepted (2)'), findsOneWidget);

    var saved = await storage.read(StorageKeys.skillRequests) as List<Object?>;
    expect(
      saved.cast<Map<Object?, Object?>>().firstWhere((r) => r['id'] == 'r1')['status'],
      'accepted',
    );

    // Complete that accepted request.
    await tester.tap(find.text('Complete').first);
    await tester.pump();
    expect(find.text('Accepted (1)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);

    saved = await storage.read(StorageKeys.skillRequests) as List<Object?>;
    expect(
      saved.cast<Map<Object?, Object?>>().firstWhere((r) => r['id'] == 'r1')['status'],
      'completed',
    );

    // Reject the next pending request (r2: Marcus Vance).
    await tester.ensureVisible(find.text('Reject').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reject').first);
    await tester.pump();
    expect(find.text('1 pending request waiting for your reply'), findsOneWidget);
    expect(find.text('Rejected (2)'), findsOneWidget);

    saved = await storage.read(StorageKeys.skillRequests) as List<Object?>;
    expect(
      saved.cast<Map<Object?, Object?>>().firstWhere((r) => r['id'] == 'r2')['status'],
      'rejected',
    );
  });

  testWidgets('edit profile updates name, bio, skills, and local storage', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfilePage), findsOneWidget);

    // Edit Name and Bio.
    final fields = find.descendant(
      of: find.byType(EditProfilePage),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'Jordan Taylor');
    await tester.enterText(fields.at(2), 'Sharing Flutter, design, and music.');
    await tester.pump();

    // Add a new skill offered via quick suggestion chip.
    final suggestion = find.text('+ Cooking').first;
    await tester.ensureVisible(suggestion);
    await tester.pumpAndSettle();
    await tester.tap(suggestion);
    await tester.pump();

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    // Profile updates immediately and storage persists changes.
    expect(find.text('Jordan Taylor'), findsOneWidget);
    expect(find.text('Sharing Flutter, design, and music.'), findsOneWidget);
    expect(
      find.text('Profile updated and saved locally'),
      findsOneWidget,
    );

    final stored = await storage.read(StorageKeys.userProfile) as Map<Object?, Object?>;
    expect(stored['name'], 'Jordan Taylor');
    expect(stored['bio'], 'Sharing Flutter, design, and music.');
    expect((stored['skillsOffered'] as List<Object?>), contains('Cooking'));
  });

  testWidgets('favorite bookmark button updates Favorites view and storage', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(navTab('Explorer'));
    await tester.pumpAndSettle();

    final initialSaved = dependencies.exploreController.bookmarkedCount;

    // Filter to Mehendi (not initially bookmarked) and bookmark it.
    await tester.enterText(
      find.descendant(
        of: find.byType(ExplorePage),
        matching: find.byType(TextField),
      ),
      'Bridal Floral Mehendi',
    );
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.byType(ExplorePage),
        matching: find.byTooltip('Save favorite'),
      ),
    );
    await tester.pump();
    expect(dependencies.exploreController.bookmarkedCount, initialSaved + 1);

    final storedFavorites =
        await storage.read(StorageKeys.favoriteCircleIds) as List<Object?>;
    expect(storedFavorites, contains('t5'));

    // Open Saved Favorites view and confirm the saved skill appears.
    await tester.tap(find.byTooltip('Saved favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesPage), findsOneWidget);
    expect(find.text('Saved Favorites'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Bridal Floral Mehendi'),
      200,
      scrollable: find.descendant(
        of: find.byType(FavoritesPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Bridal Floral Mehendi'), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(FavoritesPage),
            matching: find.byTooltip('Remove favorite'),
          )
          .last,
    );
    await tester.pump();
    expect(dependencies.exploreController.bookmarkedCount, initialSaved);

    final updatedFavorites =
        await storage.read(StorageKeys.favoriteCircleIds) as List<Object?>;
    expect(updatedFavorites, isNot(contains('t5')));
  });

  testWidgets('notifications screen supports read/unread and persistence', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    // Open Notifications from the Home bell icon button.
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('4 unread notifications'), findsOneWidget);

    // Mark the first unread notification as read.
    await tester.tap(find.byTooltip('Mark as read').first);
    await tester.pump();
    expect(find.text('3 unread notifications'), findsOneWidget);

    // Mark all read and confirm storage persists every read ID.
    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    expect(find.text('All caught up — no unread notifications'), findsOneWidget);

    await tester.tap(find.text('Unread (0)'));
    await tester.pump();
    expect(find.text('No unread notifications'), findsOneWidget);

    final savedReadIds =
        await storage.read(StorageKeys.readNotificationIds) as List<Object?>;
    expect(savedReadIds.length, 8);
  });

  testWidgets('welcome screen, demo login, logout, and re-entry work', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(storage: storage);
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    // Fresh start displays Welcome screen with Talenta branding.
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Continue as Demo User'), findsOneWidget);

    // Enter app as demo user.
    await tester.tap(find.text('Continue as Demo User'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsNothing);
    expect(find.text('Welcome back, Alex'), findsOneWidget);
    expect(await storage.read(StorageKeys.demoAuthSignedIn), isTrue);

    // Log out from Profile screen.
    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    // Confirm dialog logout.
    expect(find.text('Log out of demo mode?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log Out'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(await storage.read(StorageKeys.demoAuthSignedIn), isFalse);

    // Re-enter demo mode cleanly.
    await tester.tap(find.text('Continue as Demo User'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsNothing);
    expect(await storage.read(StorageKeys.demoAuthSignedIn), isTrue);
  });

  testWidgets('local demo chat and user profile flow work cleanly', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    // Open Messages screen from Home AppBar.
    await tester.tap(find.byTooltip('Messages'));
    await tester.pumpAndSettle();
    expect(find.byType(MessagesPage), findsOneWidget);
    expect(find.text('Maya Patel'), findsOneWidget);

    // Open Maya Patel conversation.
    await tester.tap(find.text('Maya Patel'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPage), findsOneWidget);

    // Send a demo message and wait for local auto-reply.
    await tester.enterText(
      find.descendant(
        of: find.byType(ChatPage),
        matching: find.byType(TextField),
      ),
      'Hello Maya, thanks for the tips!',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Hello Maya, thanks for the tips!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    final savedConvs =
        await storage.read(StorageKeys.chatConversations) as List<Object?>;
    expect(savedConvs, isNotEmpty);

    // Open Maya's profile from the Chat AppBar.
    await tester.tap(find.byTooltip('View profile'));
    await tester.pumpAndSettle();
    expect(find.byType(UserProfilePage), findsOneWidget);
    expect(find.text('Staff Flutter Developer · Cloudbeam'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets('new skill request sheet validates empty message and saves request', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final dependencies = AppDependencies.create(
      storage: storage,
      initialSignedIn: true,
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(TalentaApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();

    final initialCount = dependencies.requestsController.totalCount;

    await tester.tap(find.byTooltip('New skill request'));
    await tester.pumpAndSettle();

    // Tapping Save with an empty message shows validation error.
    await tester.tap(find.text('Save request'));
    await tester.pump();
    expect(find.text('Please enter a short message'), findsOneWidget);

    // Enter a valid message and save.
    await tester.enterText(
      find.widgetWithText(TextField, 'Message'),
      'Looking forward to a coding review session!',
    );
    await tester.tap(find.text('Save request'));
    await tester.pumpAndSettle();

    expect(dependencies.requestsController.totalCount, initialCount + 1);
    final saved =
        await storage.read(StorageKeys.skillRequests) as List<Object?>;
    expect(saved.length, initialCount + 1);
  });
}
