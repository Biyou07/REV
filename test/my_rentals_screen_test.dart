import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:rev/Bloc/rental_cubit.dart';
import 'package:rev/presentation/screens/rentals/my_rentals_screen.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  group('MyRentalsScreen Widget Tests', () {
    testWidgets('Should render rental cards with sample data', (WidgetTester tester) async {
      // Build the widget wrapped with BlocProvider
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => RentalCubit(),
          child: const MaterialApp(home: MyRentalsScreen()),
        ),
      );

      // Wait for async operations
      await tester.pumpAndSettle();

      // Verify that we can find the screen title
      expect(find.text('My rentals'), findsOneWidget);

      // Verify that rental cards are rendered (should find at least BMW M3)
      expect(find.text('BMW M3 2021'), findsAtLeastNWidgets(1));
    });

    testWidgets('Should show delete button for rentals', (WidgetTester tester) async {
      // Build the widget with BlocProvider
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => RentalCubit(),
          child: const MaterialApp(home: MyRentalsScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Verify that delete buttons exist for rental cards
      expect(find.byIcon(Icons.delete_outline), findsAtLeastNWidgets(1));
      
      // Verify that View and Modify buttons also exist
      expect(find.text('View'), findsAtLeastNWidgets(1));
      expect(find.text('Modify'), findsAtLeastNWidgets(1));
    });

    testWidgets('Should show empty state when no rentals exist', (WidgetTester tester) async {
      // Create a cubit with empty list (default state is empty)
      final cubit = RentalCubit();

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: const MaterialApp(home: MyRentalsScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Verify empty state is shown
      expect(find.text('No rentals yet'), findsOneWidget);
    });

    testWidgets('Should have View buttons that navigate to details', (WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => RentalCubit(),
          child: const MaterialApp(home: MyRentalsScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Verify View buttons exist
      expect(find.text('View'), findsAtLeastNWidgets(1));
      
      // Tap the first View button
      await tester.tap(find.text('View').first);
      await tester.pumpAndSettle();

      // Verify that we navigated to details screen
      expect(find.text('Taxes and fees included'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });
  });
}

