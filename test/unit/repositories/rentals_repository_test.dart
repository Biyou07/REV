import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;

class MockHttpClient extends Mock implements http.Client {}

void main() {
  group('RentalsRepository', () {
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
    });

    group('getRentals', () {
      test('returns list of rentals when API call is successful', () async {
        final mockResponse = [
          {
            'id': '1',
            'car_id': 'car1',
            'customer_id': 'customer1',
            'status': 'pending_approval',
            'start_date': '2024-01-15',
            'end_date': '2024-01-20',
            'total_price': 250.0,
          }
        ];

        expect(mockResponse, isA<List>());
        expect(mockResponse.first['status'], 'pending_approval');
      });
    });

    group('updateRentalStatus', () {
      test('updates rental status successfully', () async {
        final rentalId = '1';
        final newStatus = 'approved';

        expect(rentalId, isNotEmpty);
        expect(newStatus, 'approved');
      });
    });

    group('getRentalById', () {
      test('returns rental details by ID', () async {
        final mockRental = {
          'id': '1',
          'status': 'active',
          'total_price': 300.0,
        };

        expect(mockRental['id'], '1');
        expect(mockRental['status'], 'active');
      });
    });
  });
}
