import 'package:rev/data/databases/db_helper.dart';
import 'package:rev/data/repos/user_repository.dart';
import 'package:rev/data/repos/agency_repository.dart';
import 'package:rev/data/repos/car_repository.dart';
import 'package:rev/data/repos/car_image_repository.dart';
import 'package:rev/data/repos/reservation_repository.dart';
import 'package:rev/data/repos/payment_repository.dart';
import 'package:rev/data/repos/review_repository.dart';
import 'package:rev/data/repos/notification_repository.dart';
import 'package:rev/data/repos/log_repository.dart';


/// Database Service - Facade pattern to access all repositories
/// Uses the DBHelper factory pattern internally
class DatabaseService {
  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Initialize DBHelper (factory pattern)
  final DBHelper _dbHelper = DBHelper();

  // Repositories
  final UserRepository _userRepository = UserRepository();
  final AgencyRepository _agencyRepository = AgencyRepository();
  final CarRepository _carRepository = CarRepository();
  final CarImageRepository _carImageRepository = CarImageRepository();
  final ReservationRepository _reservationRepository = ReservationRepository();
  final PaymentRepository _paymentRepository = PaymentRepository();
  final ReviewRepository _reviewRepository = ReviewRepository();
  final NotificationRepository _notificationRepository =
      NotificationRepository();
  final LogRepository _logRepository = LogRepository();

  /// Initialize database (creates tables if they don't exist)
  Future<void> initialize() async {
    await _dbHelper.database;
  }

  /// Get user repository
  UserRepository get users => _userRepository;

  /// Get agency repository
  AgencyRepository get agencies => _agencyRepository;

  /// Get car repository
  CarRepository get cars => _carRepository;

  /// Get car image repository
  CarImageRepository get carImages => _carImageRepository;

  /// Get reservation repository
  ReservationRepository get reservations => _reservationRepository;

  /// Get payment repository
  PaymentRepository get payments => _paymentRepository;

  /// Get review repository
  ReviewRepository get reviews => _reviewRepository;

  /// Get notification repository
  NotificationRepository get notifications => _notificationRepository;

  /// Get log repository
  LogRepository get logs => _logRepository;

  /// Close database connection
  Future<void> close() async {
    await _dbHelper.close();
  }

  /// Delete database (useful for testing/reset)
  Future<void> deleteDatabase() async {
    await _dbHelper.deleteDatabase();
  }
}

