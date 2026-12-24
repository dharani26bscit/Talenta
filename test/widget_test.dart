import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talenta/app/app.dart';

void main() {
  testWidgets('navigates between Feed, Explore, and Profile tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TalentaApp());
    await tester.pumpAndSettle();

    // Feed tab is shown initially.
    expect(find.text('Welcome back, Alex'), findsOneWidget);
    expect(find.text('Community Pulse'), findsOneWidget);

    // Switch to Explore tab and verify search and community circles.
    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Flutter Architecture Circle'), findsOneWidget);

    // Filter search down to empty state.
    await tester.enterText(find.byType(TextField), 'no-match-query');
    await tester.pump();
    expect(find.text('No matching discussions'), findsOneWidget);

    // Switch to Profile tab and toggle theme mode.
    await tester.tap(find.text('Profile').last);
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
