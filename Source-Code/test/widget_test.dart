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

  testWidgets('Auth screen supports password visibility, demo login, and navigates to Home', (tester) async {
    await tester.pumpWidget(const TalentaApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_email_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_password_field')), findsOneWidget);

    // Toggle show/hide password
    await tester.tap(find.byKey(const ValueKey('toggle_password_visibility')));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Tap Use Demo Account to authenticate and navigate to HomeScreen
    final demoBtn = find.byKey(const ValueKey('demo_login_button'));
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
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
    expect(find.text('SKILL SHARING ORGANIZED'), findsOneWidget);
  });

  testWidgets('Adding and claiming a skill request updates state and feed', (tester) async {
    final provider = TalentaProvider();
    await provider.initialize();
    await provider.loginDemo(email: 'demo@talenta.app');

    await tester.pumpWidget(TalentaApp(provider: provider));
    await tester.pumpAndSettle();

    final initialCount = provider.allRequests.length;
    await provider.addRequest(
      title: 'Docker container debugging',
      description: 'Need help fixing multi-stage build caching.',
      category: SkillCategory.tech,
      kind: RequestKind.seeking,
      urgency: RequestUrgency.urgent,
      requesterName: 'Samir',
      locationOrMode: 'Online',
      preferredSchedule: 'Tonight 7 PM',
    );
    await tester.pumpAndSettle();

    expect(provider.allRequests.length, initialCount + 1);
    final created = provider.allRequests.first;
    expect(created.status, RequestStatus.open);

    await provider.claimRequest(created.id, helperName: 'Neha');
    await tester.pumpAndSettle();

    final claimed = provider.allRequests.firstWhere((r) => r.id == created.id);
    expect(claimed.status, RequestStatus.inProgress);
    expect(claimed.helperName, 'Neha');
    expect(claimed.updates.length, 2);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Docker container debugging'), findsOneWidget);
  });
}
