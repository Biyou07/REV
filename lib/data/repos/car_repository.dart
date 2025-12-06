import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/car_model.dart';

/// Car Repository - handles all car-related database operations
class CarRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'cars';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new car
  Future<int> insertCar(CarModel car) async {
    final db = await _database;
    return await db.insert(_tableName, car.toMap());
  }

  /// Get car by ID
  Future<CarModel?> getCarById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return CarModel.fromMap(maps.first);
  }

  /// Get all cars
  Future<List<CarModel>> getAllCars() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by agency ID
  Future<List<CarModel>> getCarsByAgencyId(int agencyId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'agency_id = ?',
      whereArgs: [agencyId],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by category
  Future<List<CarModel>> getCarsByCategory(String category) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'category = ?',
      whereArgs: [category],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by type (sedan, hatchback, suv, etc.)
  Future<List<CarModel>> getCarsByType(String type) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'type = ?',
      whereArgs: [type],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get available cars
  Future<List<CarModel>> getAvailableCars() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'availability_status = ?',
      whereArgs: ['available'],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Update car
  Future<int> updateCar(CarModel car) async {
    final db = await _database;
    return await db.update(
      _tableName,
      car.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [car.id],
    );
  }

  /// Delete car
  Future<int> deleteCar(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Search cars by brand or model
  Future<List<CarModel>> searchCars(String query) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'brand LIKE ? OR model LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }
}

