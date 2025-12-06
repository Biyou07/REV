import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/car_image_model.dart';

/// Car Image Repository - handles all car image-related database operations
class CarImageRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'car_images';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new car image
  Future<int> insertCarImage(CarImageModel carImage) async {
    final db = await _database;
    return await db.insert(_tableName, carImage.toMap());
  }

  /// Get car image by ID
  Future<CarImageModel?> getCarImageById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return CarImageModel.fromMap(maps.first);
  }

  /// Get all images for a car
  Future<List<CarImageModel>> getCarImagesByCarId(int carId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'car_id = ?',
      whereArgs: [carId],
      orderBy: 'position ASC',
    );
    return maps.map((map) => CarImageModel.fromMap(map)).toList();
  }

  /// Get main image for a car
  Future<CarImageModel?> getMainCarImage(int carId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'car_id = ? AND is_main = ?',
      whereArgs: [carId, 1],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return CarImageModel.fromMap(maps.first);
  }

  /// Update car image
  Future<int> updateCarImage(CarImageModel carImage) async {
    final db = await _database;
    return await db.update(
      _tableName,
      carImage.toMap(),
      where: 'id = ?',
      whereArgs: [carImage.id],
    );
  }

  /// Delete car image
  Future<int> deleteCarImage(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all images for a car
  Future<int> deleteCarImagesByCarId(int carId) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'car_id = ?',
      whereArgs: [carId],
    );
  }
}

