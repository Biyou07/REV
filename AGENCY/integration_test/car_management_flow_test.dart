import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:rev/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Agency App - Car Management Flow', () {
    testWidgets('Navigate to car management and view cars', (WidgetTester tester) async {
      // Start app and login first
      app.main();
      await tester.pumpAndSettle();

      // Navigate to login (assuming user is not logged in)
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to car management screen via bottom nav
      final carManagementTab = find.byIcon(Icons.directions_car);
      if (carManagementTab.evaluate().isNotEmpty) {
        await tester.tap(carManagementTab);
        await tester.pumpAndSettle();
      }

      // Verify car list is displayed
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('Add new car flow', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login and navigate to car management
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Find and tap add car button (FAB or other)
      final addButton = find.byIcon(Icons.add);
      if (addButton.evaluate().isNotEmpty) {
        await tester.tap(addButton);
        await tester.pumpAndSettle();

        // Verify we're on add car screen
        expect(find.text('Add Car'), findsOneWidget);
      }
    });
  });
}
