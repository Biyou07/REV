import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/cars/cars_cubit.dart';
import '../../../lib/BLOC/cars/cars_state.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('CarsCubit', () {
    late CarsCubit carsCubit;
    late MockCarsRepository mockCarsRepository;

    setUp(() {
      mockCarsRepository = MockCarsRepository();
      carsCubit = CarsCubit(carsRepository: mockCarsRepository);
    });

    tearDown(() {
      carsCubit.close();
    });

    test('initial state is CarsInitial', () {
      expect(carsCubit.state, const CarsInitial());
    });

    group('fetchCars', () {
      final mockCars = [
        TestDataBuilders.createMockCar(id: '1', brand: 'Toyota'),
        TestDataBuilders.createMockCar(id: '2', brand: 'BMW'),
      ];

      blocTest<CarsCubit, CarsState>(
        'emits [CarsLoading, CarsLoaded] when fetchCars is successful',
        build: () {
          when(() => mockCarsRepository.getCars()).thenAnswer((_) async => mockCars);
          return carsCubit;
        },
        act: (cubit) => cubit.fetchCars(),
        expect: () => [
          const CarsLoading(),
          CarsLoaded(mockCars),
        ],
      );

      blocTest<CarsCubit, CarsState>(
        'emits [CarsLoading, CarsError] when fetchCars fails',
        build: () {
          when(() => mockCarsRepository.getCars())
              .thenThrow(Exception('Failed to load cars'));
          return carsCubit;
        },
        act: (cubit) => cubit.fetchCars(),
        expect: () => [
          const CarsLoading(),
          const CarsError('Failed to load cars'),
        ],
      );
    });

    group('createCar', () {
      final carData = {'brand': 'Ford', 'model': 'Mustang'};
      final createdCar = TestDataBuilders.createMockCar(id: '3', brand: 'Ford');

      blocTest<CarsCubit, CarsState>(
        'emits [CarCreating, CarCreated, CarsLoading, CarsLoaded] when successful',
        build: () {
          when(() => mockCarsRepository.createCar(carData))
              .thenAnswer((_) async => createdCar);
          when(() => mockCarsRepository.getCars()).thenAnswer((_) async => [createdCar]);
          return carsCubit;
        },
        act: (cubit) => cubit.createCar(carData),
        expect: () => [
          const CarCreating(),
          CarCreated(createdCar),
          const CarsLoading(),
          CarsLoaded([createdCar]),
        ],
      );
    });

    group('updateCar', () {
      final carId = '1';
      final carData = {'brand': 'Tesla'};
      final updatedCar = TestDataBuilders.createMockCar(id: '1', brand: 'Tesla');

      blocTest<CarsCubit, CarsState>(
        'emits [CarUpdating, CarUpdated, CarsLoading, CarsLoaded] when successful',
        build: () {
          when(() => mockCarsRepository.updateCar(carId, carData))
              .thenAnswer((_) async => updatedCar);
          when(() => mockCarsRepository.getCars()).thenAnswer((_) async => [updatedCar]);
          return carsCubit;
        },
        act: (cubit) => cubit.updateCar(carId, carData),
        expect: () => [
          const CarUpdating(),
          CarUpdated(updatedCar),
          const CarsLoading(),
          CarsLoaded([updatedCar]),
        ],
      );
    });

    group('deleteCar', () {
      final carId = '1';

      blocTest<CarsCubit, CarsState>(
        'emits [CarDeleting, CarDeleted, CarsLoading, CarsLoaded] when successful',
        build: () {
          when(() => mockCarsRepository.deleteCar(carId)).thenAnswer((_) async => {});
          when(() => mockCarsRepository.getCars()).thenAnswer((_) async => []);
          return carsCubit;
        },
        act: (cubit) => cubit.deleteCar(carId),
        expect: () => [
          const CarDeleting(),
          const CarDeleted(),
          const CarsLoading(),
          const CarsLoaded([]),
        ],
      );
    });
  });
}
