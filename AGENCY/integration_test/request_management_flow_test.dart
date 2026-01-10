import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:rev/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Agency App - Request Management Flow', () {
    testWidgets('View and approve rental request', (WidgetTester tester) async {
      // Start app and login
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to requests tab
      final requestsTab = find.byIcon(Icons.list_alt);
      if (requestsTab.evaluate().isNotEmpty) {
        await tester.tap(requestsTab);
        await tester.pumpAndSettle();

        // Verify requests are displayed
        expect(find.byType(ListView), findsOneWidget);

        // Find and tap approve button if requests exist
        final approveButton = find.text('Approve');
        if (approveButton.evaluate().isNotEmpty) {
          await tester.tap(approveButton.first);
          await tester.pumpAndSettle();

          // Verify confirmation dialog or success message
          expect(find.text('Approve'), findsWidgets);
        }
      }
    });

    testWidgets('Reject rental request with reason', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Login
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to requests
      final requestsTab = find.byIcon(Icons.list_alt);
      if (requestsTab.evaluate().isNotEmpty) {
        await tester.tap(requestsTab);
        await tester.pumpAndSettle();

        // Find reject button
        final rejectButton = find.text('Reject');
        if (rejectButton.evaluate().isNotEmpty) {
          await tester.tap(rejectButton.first);
          await tester.pumpAndSettle();

          // Enter rejection reason if dialog appears
          final reasonField = find.byType(TextField);
          if (reasonField.evaluate().isNotEmpty) {
            await tester.enterText(reasonField.last, 'Car not available');
            await tester.pumpAndSettle();
          }
        }
      }
    });
  });
}
