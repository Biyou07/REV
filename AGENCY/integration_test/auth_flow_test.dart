import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rev/main.dart' as app;
import 'package:rev/BLOC/auth/login_cubit.dart';
import 'package:rev/BLOC/auth/login_state.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Agency App - Auth Flow Integration Test', () {
    testWidgets('Complete login flow', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Verify we're on the welcome screen
      expect(find.text('Log In'), findsOneWidget);

      // Tap login button
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      // Verify we're on login screen
      expect(find.byType(TextField), findsNWidgets(2)); // Email and password fields

      // Enter credentials
      await tester.enterText(find.byType(TextField).first, 'test@agency.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      await tester.pumpAndSettle();

      // Find and tap the login submit button
      final loginButton = find.widgetWithText(ElevatedButton, 'Log In');
      expect(loginButton, findsOneWidget);
      
      await tester.tap(loginButton);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify navigation to home screen (adjust based on your actual home screen)
      // This is a placeholder - adjust to match your actual home screen indicators
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('Login with invalid credentials shows error', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      // Enter invalid credentials
      await tester.enterText(find.byType(TextField).first, 'wrong@test.com');
      await tester.enterText(find.byType(TextField).last, 'wrongpass');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Log In'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify error message is shown
      expect(find.text('Invalid email or password'), findsOneWidget);
    });
  });
}
