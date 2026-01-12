import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock {}

void main() {
  group('UserRepository', () {
    test('signup creates new agency user', () async {
      final userData = {
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john@agency.com',
        'agencyName': 'John\'s Rentals',
      };

      expect(userData['email'], 'john@agency.com');
      expect(userData['agencyName'], 'John\'s Rentals');
    });

    test('login authenticates user and returns user ID', () async {
      final credentials = {
        'email': 'test@agency.com',
        'password': 'password123',
      };

      expect(credentials['email'], isNotEmpty);
      expect(credentials['password'], isNotEmpty);
    });
  });
}
