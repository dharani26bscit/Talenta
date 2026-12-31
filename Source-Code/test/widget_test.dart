import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:talenta/app.dart';
import 'package:talenta/models/skill_request.dart';
import 'package:talenta/providers/talenta_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Talenta shell renders 4 navigation tabs and dashboard', (tester) async {
    await tester.pumpWidget(const TalentaApp());
    await tester.pumpAndSettle();

    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
  });

  testWidgets('Adding and claiming a skill request updates state and feed', (tester) async {
    final provider = TalentaProvider();
    await provider.initialize();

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

    // Navigate to Requests tab and verify the new request is visible
    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Docker container debugging'), findsOneWidget);
  });
}
