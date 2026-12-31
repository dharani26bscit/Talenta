import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:talenta/app.dart';
import 'package:talenta/models/skill_request.dart';
import 'package:talenta/providers/talenta_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Auth screen supports password visibility, demo login, and 5-tab navigation', (tester) async {
    await tester.pumpWidget(const TalentaApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_email_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_password_field')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('toggle_password_visibility')));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    final demoBtn = find.byKey(const ValueKey('demo_login_button'));
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.textContaining('Welcome back,'), findsOneWidget);
    expect(find.byKey(const ValueKey('home_search_field')), findsOneWidget);
    expect(find.text('Skill Categories'), findsOneWidget);
    expect(find.text('Technology'), findsWidgets);
    expect(find.text('Art'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Languages'), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Skills Offered'), findsOneWidget);
    expect(find.text('Skills Learning'), findsOneWidget);
    expect(find.text('Active Requests'), findsOneWidget);
    expect(find.text('Completed Exchanges'), findsOneWidget);
    expect(find.text('Featured Skill'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Mentor:'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Mentor:'), findsWidgets);
    expect(find.text('4.9'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Request'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Sign Up mode validates and navigates to HomeScreen', (tester) async {
    await tester.pumpWidget(const TalentaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('auth_name_field')), 'Priya Sharma');
    await tester.enterText(find.byKey(const ValueKey('auth_email_field')), 'priya@talenta.app');
    await tester.enterText(find.byKey(const ValueKey('auth_password_field')), 'secret123');
    await tester.enterText(find.byKey(const ValueKey('auth_confirm_password_field')), 'secret123');

    final submitBtn = find.byKey(const ValueKey('auth_submit_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Welcome back, Priya Sharma'), findsOneWidget);
    expect(find.text('Featured Skill'), findsOneWidget);
  });

  testWidgets('Adding and claiming a skill request updates state and Request tab', (tester) async {
    final provider = TalentaProvider();
    await provider.initialize();
    await provider.loginDemo(email: 'demo@talenta.app');

    await tester.pumpWidget(TalentaApp(provider: provider));
    await tester.pumpAndSettle();

    final initialCount = provider.allRequests.length;
    await provider.addRequest(
      title: 'Docker container debugging',
      description: 'Need help fixing multi-stage build caching.',
      category: SkillCategory.technology,
      kind: RequestKind.seeking,
      urgency: RequestUrgency.urgent,
      requesterName: 'Samir',
      locationOrMode: 'Online',
      preferredSchedule: 'Tonight 7 PM',
    );
    await tester.pumpAndSettle();

    expect(provider.allRequests.length, initialCount + 1);
    final created = provider.allRequests.first;
    expect(created.status, RequestStatus.pending);

    await provider.claimRequest(created.id, helperName: 'Neha');
    await tester.pumpAndSettle();

    final claimed = provider.allRequests.firstWhere((r) => r.id == created.id);
    expect(claimed.status, RequestStatus.accepted);
    expect(claimed.helperName, 'Neha');
    expect(claimed.updates.length, 2);

    await tester.tap(find.text('Request'));
    await tester.pumpAndSettle();
    expect(find.text('Docker container debugging'), findsOneWidget);

    // Verify Sent / Received and Pending / Accepted / Rejected / Completed filters
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('Rejected'), findsWidgets);
    expect(find.text('Completed'), findsWidgets);

    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter state management & debugging walkthrough'), findsOneWidget);

    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.text('Docker container debugging'), findsOneWidget);

    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Skills'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore_skills_grid')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.view_list_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('explore_skills_list')), findsOneWidget);

    // Verify search works by skill name, category, and mentor name on Explore
    await tester.enterText(find.byKey(const ValueKey('explore_search_field')), 'Mobility');
    await tester.pumpAndSettle();
    expect(find.text('Morning mobility & bodyweight strength session'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('explore_search_field')), 'Business');
    await tester.pumpAndSettle();
    expect(find.text('Startup pitch deck & financial model feedback'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('explore_search_field')), 'Ananya Rao');
    await tester.pumpAndSettle();
    expect(find.text('Acoustic guitar fingerpicking basics'), findsOneWidget);

    // Clear search and test category filter + sorting option
    await tester.enterText(find.byKey(const ValueKey('explore_search_field')), '');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('explore_sort_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest Rated').last);
    await tester.pumpAndSettle();
    expect(find.text('Highest Rated'), findsOneWidget);

    final fitnessChip = find.widgetWithText(ChoiceChip, 'Fitness').last;
    await tester.ensureVisible(fitnessChip);
    await tester.tap(fitnessChip);
    await tester.pumpAndSettle();
    expect(find.text('Morning mobility & bodyweight strength session'), findsOneWidget);

    // Tap a skill card to open SkillDetailsScreen
    await tester.tap(find.text('Morning mobility & bodyweight strength session'));
    await tester.pumpAndSettle();
    expect(find.text('Skill Details'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Mentor Profile'), findsOneWidget);
    expect(find.text('Learning Options'), findsOneWidget);
    final reqLearnBtn = find.byKey(const ValueKey('book_learning_option_button'));
    expect(reqLearnBtn, findsOneWidget);

    await tester.scrollUntilVisible(
      reqLearnBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(reqLearnBtn);
    await tester.pumpAndSettle();

    expect(find.text('Preferred Learning Method'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('request_learn_message_field')),
      'Would love to join the morning session!',
    );
    await tester.tap(find.byKey(const ValueKey('submit_request_learn_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Request to Learn (1-on-1 Live): Would love to join'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile_photo_placeholder')), findsOneWidget);
    expect(find.text('Skills Offered'), findsOneWidget);

    // Edit profile Name, Bio, Skills Offered, and Skills Learning
    await tester.tap(find.byKey(const ValueKey('edit_profile_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('edit_profile_name_field')), 'Aarav M.');
    await tester.enterText(
      find.byKey(const ValueKey('edit_profile_bio_field')),
      'Flutter mentor and lifelong learner.',
    );
    await tester.enterText(find.byKey(const ValueKey('edit_offered_skill_input')), 'Firebase');
    await tester.tap(find.byKey(const ValueKey('add_offered_skill_button')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('add_learning_skill_button')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('edit_learning_skill_input')), 'UI Motion');
    await tester.tap(find.byKey(const ValueKey('add_learning_skill_button')));
    await tester.pumpAndSettle();

    final saveProfileBtn = find.byKey(const ValueKey('save_profile_button'));
    await tester.scrollUntilVisible(
      saveProfileBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveProfileBtn);
    await tester.pumpAndSettle();

    expect(find.text('Aarav M.'), findsOneWidget);
    expect(find.text('Flutter mentor and lifelong learner.'), findsOneWidget);
    expect(find.text('Firebase'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Skills Learning'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Skills Learning'), findsOneWidget);
    expect(find.text('UI Motion'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sign Out'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sign Out'), findsOneWidget);

    // Navigate to Create tab and offer a skill with Title, Category, and Description
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Offer a Skill'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('create_title_field')),
      'Watercolor portrait workshop',
    );
    await tester.enterText(
      find.byKey(const ValueKey('create_description_field')),
      'Learn color mixing and brushwork in a 45-minute live session.',
    );

    final publishBtn = find.byKey(const ValueKey('create_publish_button'));
    await tester.scrollUntilVisible(
      publishBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(publishBtn);
    await tester.pumpAndSettle();

    expect(find.text('Watercolor portrait workshop'), findsOneWidget);

    // Open Request a Skill form from RequestsScreen and submit a learning request
    await tester.ensureVisible(find.byKey(const ValueKey('requests_new_button')));
    await tester.tap(find.byKey(const ValueKey('requests_new_button')));
    await tester.pumpAndSettle();
    expect(find.text('Request a Skill to Learn'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('request_skill_title_field')),
      'Public speaking & storytelling',
    );
    await tester.enterText(
      find.byKey(const ValueKey('request_skill_description_field')),
      'Looking for feedback on structuring a 5-minute lightning talk.',
    );

    final submitRequestBtn = find.byKey(const ValueKey('submit_new_request_button'));
    await tester.ensureVisible(submitRequestBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitRequestBtn);
    await tester.pumpAndSettle();

    expect(find.text('Public speaking & storytelling'), findsOneWidget);

    // Clear SnackBar before navigating to ChatScreen so send button is unobstructed
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Navigate to Home and test Messages (ChatListScreen -> ChatScreen)
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_chat_button')));
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Sneha Patel'), findsOneWidget);

    await tester.tap(find.text('Sneha Patel'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('chat_message_input')),
      'Looking forward to our 4 PM review!',
    );
    await tester.tap(find.byKey(const ValueKey('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.text('Looking forward to our 4 PM review!'), findsOneWidget);

    // Pop back to Home and open Saved Skills page
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_saved_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved Skills ('), findsOneWidget);
    expect(find.text('Flutter state management & debugging walkthrough'), findsOneWidget);

    // Pop back to Home and open NotificationsScreen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home_notifications_button')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Acceptances'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Completed Exchange'), findsWidgets);
  });

  test('Profiles, favorites, skill offers, and requests persist locally across restarts', () async {
    final firstRun = TalentaProvider();
    await firstRun.initialize();
    await firstRun.loginDemo(email: 'meera@talenta.app', name: 'Meera');
    await firstRun.updateProfile(
      name: 'Meera K.',
      bio: 'Persisted bio across restart',
      offered: ['Public Speaking', 'UI Design'],
      learning: ['Flutter'],
    );
    await firstRun.toggleFavorite('req-2');
    await firstRun.addRequest(
      title: 'Persisted Skill Offer',
      description: 'Teaching clean architecture patterns.',
      category: SkillCategory.technology,
      kind: RequestKind.offering,
      urgency: RequestUrgency.normal,
      requesterName: 'Meera K.',
      locationOrMode: 'Online',
      preferredSchedule: 'Sat 10 AM',
    );
    await firstRun.addRequest(
      title: 'Persisted Skill Request',
      description: 'Want to learn acoustic rhythm.',
      category: SkillCategory.music,
      kind: RequestKind.seeking,
      urgency: RequestUrgency.soon,
      requesterName: 'Meera K.',
      locationOrMode: 'Music Room',
      preferredSchedule: 'Sun 4 PM',
    );

    // Simulate app restart with a fresh TalentaProvider instance
    final restarted = TalentaProvider();
    await restarted.initialize();

    expect(restarted.isAuthenticated, isTrue);
    expect(restarted.currentUserName, 'Meera K.');
    expect(restarted.currentUserBio, 'Persisted bio across restart');
    expect(restarted.skillsOffered, ['Public Speaking', 'UI Design']);
    expect(restarted.skillsLearning, ['Flutter']);
    expect(restarted.isFavorite('req-2'), isTrue);
    expect(restarted.allRequests.any((r) => r.title == 'Persisted Skill Offer'), isTrue);
    expect(restarted.allRequests.any((r) => r.title == 'Persisted Skill Request'), isTrue);
  });
}
