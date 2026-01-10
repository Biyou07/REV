import 'package:flutter_test/flutter_test.dart';
import '../../../lib/data/services/session_service.dart';

void main() {
  group('SessionService', () {
    setUp(() {
      SessionService.clearSession();
    });

    tearDown(() {
      SessionService.clearSession();
    });

    group('setCurrentUserEmail and getCurrentUserEmail', () {
      test('stores and retrieves user email', () {
        SessionService.setCurrentUserEmail('test@example.com');
        expect(SessionService.getCurrentUserEmail(), 'test@example.com');
      });
    });

    group('setCurrentUserId and getCurrentUserId', () {
      test('stores and retrieves user ID', () {
        SessionService.setCurrentUserId('user-123');
        expect(SessionService.getCurrentUserId(), 'user-123');
      });

      test('getCurrentUserIdAsInt returns hash of UUID', () {
        SessionService.setCurrentUserId('user-123');
        final intId = SessionService.getCurrentUserIdAsInt();
        expect(intId, isNotNull);
        expect(intId, isA<int>());
      });
    });

    group('setToken and getToken', () {
      test('stores and retrieves token', () {
        SessionService.setToken('jwt-token-123');
        expect(SessionService.getToken(), 'jwt-token-123');
      });
    });

    group('isLoggedIn', () {
      test('returns false when no session', () {
        expect(SessionService.isLoggedIn(), false);
      });

      test('returns false when only userId is set', () {
        SessionService.setCurrentUserId('user-123');
        expect(SessionService.isLoggedIn(), false);
      });

      test('returns false when only token is set', () {
        SessionService.setToken('token-123');
        expect(SessionService.isLoggedIn(), false);
      });

      test('returns true when both userId and token are set', () {
        SessionService.setCurrentUserId('user-123');
        SessionService.setToken('token-123');
        expect(SessionService.isLoggedIn(), true);
      });
    });

    group('clearSession', () {
      test('clears all session data', () {
        SessionService.setCurrentUserEmail('test@example.com');
        SessionService.setCurrentUserId('user-123');
        SessionService.setToken('token-123');

        SessionService.clearSession();

        expect(SessionService.getCurrentUserEmail(), null);
        expect(SessionService.getCurrentUserId(), null);
        expect(SessionService.getToken(), null);
        expect(SessionService.isLoggedIn(), false);
      });
    });
  });
}
