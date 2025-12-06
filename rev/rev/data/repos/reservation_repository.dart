import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/reservation_model.dart';

/// Reservation Repository - handles all reservation-related database operations
class ReservationRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'reservations';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new reservation
  Future<int> insertReservation(ReservationModel reservation) async {
    final db = await _database;
    return await db.insert(_tableName, reservation.toMap());
  }

  /// Get reservation by ID
  Future<ReservationModel?> getReservationById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return ReservationModel.fromMap(maps.first);
  }

  /// Get all reservations
  Future<List<ReservationModel>> getAllReservations() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReservationModel.fromMap(map)).toList();
  }

  /// Get reservations by customer ID
  Future<List<ReservationModel>> getReservationsByCustomerId(
    int customerId,
  ) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReservationModel.fromMap(map)).toList();
  }

  /// Get reservations by car ID
  Future<List<ReservationModel>> getReservationsByCarId(int carId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'car_id = ?',
      whereArgs: [carId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReservationModel.fromMap(map)).toList();
  }

  /// Get reservations by status
  Future<List<ReservationModel>> getReservationsByStatus(
    String status,
  ) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReservationModel.fromMap(map)).toList();
  }

  /// Update reservation
  Future<int> updateReservation(ReservationModel reservation) async {
    final db = await _database;
    return await db.update(
      _tableName,
      reservation.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [reservation.id],
    );
  }

  /// Delete reservation
  Future<int> deleteReservation(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

