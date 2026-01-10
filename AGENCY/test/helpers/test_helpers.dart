import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../lib/services/preferences_service.dart';
import '../../../lib/data/repos/auth/user_repository.dart';
import '../../../lib/data/repos/cars_repository.dart';
import '../../../lib/data/repos/rentals_repository.dart';

// Mock classes for testing
class MockPreferencesService extends Mock implements PreferencesService {}

class MockUserRepository extends Mock implements UserRepository {}

class MockCarsRepository extends Mock implements CarsRepository {}

class MockRentalsRepository extends Mock implements RentalsRepository {}

class MockSharedPreferences extends Mock implements SharedPreferences {}

class MockFormState extends Mock implements FormState {}

class MockGlobalKey<T extends State<StatefulWidget>> extends Mock
    implements GlobalKey<T> {}

// Test data builders
class TestDataBuilders {
  static Map<String, dynamic> createMockCar({
    String id = '1',
    String brand = 'Toyota',
    String model = 'Camry',
    String category = 'Sedan',
    String status = 'Available',
    int year = 2023,
  }) {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'category': category,
      'availability_status': status,
      'year': year,
      'seats': 5,
      'doors': 4,
      'transmission': 'Automatic',
      'fuel_type': 'Petrol',
      'pricing': {
        '1': 50.0,
        '3': 140.0,
        '7': 300.0,
      },
    };
  }

  static Map<String, dynamic> createMockRequest({
    String id = '1',
    String status = 'Pending',
    String carId = '1',
    String customerId = 'customer1',
  }) {
    return {
      'id': id,
      'status': status,
      'car_id': carId,
      'customer_id': customerId,
      'start_date': '2024-01-15',
      'end_date': '2024-01-20',
      'total_price': 250.0,
      'created_at': '2024-01-10T10:00:00Z',
    };
  }

  static Map<String, dynamic> createMockAgency({
    String id = '1',
    String email = 'agency@test.com',
    String name = 'Test Agency',
  }) {
    return {
      'id': id,
      'email': email,
      'agency_name': name,
      'phone': '+1234567890',
      'address': '123 Test St',
    };
  }
}
