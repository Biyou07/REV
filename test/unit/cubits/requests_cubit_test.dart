import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/request/rental_request_cubit.dart';
import '../../../lib/BLOC/request/rental_request_state.dart';
import '../../../lib/entities/rental_request.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('RequestsCubit', () {
    late RequestsCubit requestsCubit;
    late MockRentalsRepository mockRentalsRepository;

    setUp(() {
      mockRentalsRepository = MockRentalsRepository();
      requestsCubit = RequestsCubit(mockRentalsRepository);
    });

    tearDown(() {
      requestsCubit.close();
    });

    test('initial state is RequestsInitial', () {
      expect(requestsCubit.state, const RequestsInitial());
    });

    group('loadRequests', () {
      final mockRentalsData = [
        {
          'id': '1',
          'status': 'pending_approval',
          'created_at': '2024-01-10T10:00:00Z',
          'updated_at': '2024-01-10T10:00:00Z',
          'customer_id': 'c1',
          'customer_first_name': 'John',
          'customer_last_name': 'Doe',
          'customer_email': 'john@test.com',
          'customer_phone': '0555123456',
          'car_id': 'car1',
          'brand': 'Toyota',
          'model': 'Corolla',
          'category': 'Sedan',
          'year': 2022,
          'license_plate': '12345-121-16',
          'car_image': null,
          'start_date': '2024-01-15',
          'end_date': '2024-01-20',
          'total_price': 25000,
          'pickup_location': 'Algiers Airport',
          'return_location': 'Algiers Airport',
        }
      ];

      blocTest<RequestsCubit, RequestsState>(
        'emits [RequestsLoading, RequestsLoaded] when successful',
        build: () {
          when(() => mockRentalsRepository.getRentals())
              .thenAnswer((_) async => mockRentalsData);
          return requestsCubit;
        },
        act: (cubit) => cubit.loadRequests(),
        expect: () => [
          const RequestsLoading(),
          isA<RequestsLoaded>().having((s) => s.requests.length, 'length', 1),
        ],
      );

      blocTest<RequestsCubit, RequestsState>(
        'emits [RequestsLoading, RequestsError] when fails',
        build: () {
          when(() => mockRentalsRepository.getRentals())
              .thenThrow(Exception('Failed to load'));
          return requestsCubit;
        },
        act: (cubit) => cubit.loadRequests(),
        expect: () => [
          const RequestsLoading(),
          isA<RequestsError>(),
        ],
      );
    });

    group('approveRequest', () {
      blocTest<RequestsCubit, RequestsState>(
        'emits action loading and success then loaded when successful',
        build: () {
          when(() => mockRentalsRepository.updateRentalStatus('1', 'approved'))
              .thenAnswer((_) async => {});
          when(() => mockRentalsRepository.getRentals()).thenAnswer((_) async => []);
          return requestsCubit;
        },
        seed: () => RequestsLoaded(
          requests: [
            RentalRequest.fromBackendJson({
              'id': '1',
              'status': 'pending_approval',
              'created_at': '2024-01-10T10:00:00Z',
              'updated_at': '2024-01-10T10:00:00Z',
              'customer_id': 'c1',
              'customer_first_name': 'J',
              'customer_last_name': 'D',
              'car_id': 'car1',
              'brand': 'T',
              'model': 'C',
              'category': 'S',
              'year': 2022,
              'license_plate': 'P',
              'start_date': '2024-01-15',
              'end_date': '2024-01-20',
              'total_price': 25000,
            })
          ],
          lastUpdated: DateTime.now(),
        ),
        act: (cubit) => cubit.approveRequest('1'),
        expect: () => [
          isA<RequestActionLoading>().having((s) => s.action, 'action', 'approve'),
          const RequestsLoading(),
          isA<RequestActionSuccess>(),
          isA<RequestsLoaded>(),
        ],
      );
    });
  });
}
