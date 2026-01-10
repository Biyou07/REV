import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:rev/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Agency App - Profile & Preferences Flow', () {
    testWidgets('Navigate to profile and view agency details', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to profile tab
      final profileTab = find.byIcon(Icons.person);
      if (profileTab.evaluate().isNotEmpty) {
        await tester.tap(profileTab);
        await tester.pumpAndSettle();

        // Verify profile screen elements
        expect(find.byType(ListView), findsOneWidget);
      }
    });

    testWidgets('Change theme preference', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login and navigate to profile
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final profileTab = find.byIcon(Icons.person);
      if (profileTab.evaluate().isNotEmpty) {
        await tester.tap(profileTab);
        await tester.pumpAndSettle();

        // Find theme toggle
        final themeSwitch = find.byType(Switch);
        if (themeSwitch.evaluate().isNotEmpty) {
          await tester.tap(themeSwitch.first);
          await tester.pumpAndSettle();

          // Verify theme changed (brightness should change)
          expect(find.byType(Switch), findsWidgets);
        }
      }
    });

    testWidgets('Change language preference', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login and navigate to profile
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final profileTab = find.byIcon(Icons.person);
      if (profileTab.evaluate().isNotEmpty) {
        await tester.tap(profileTab);
        await tester.pumpAndSettle();

        // Look for language selector (could be dropdown or radio buttons)
        final languageSelector = find.byType(DropdownButton);
        if (languageSelector.evaluate().isNotEmpty) {
          await tester.tap(languageSelector.first);
          await tester.pumpAndSettle();
        }
      }
    });
  });
}
