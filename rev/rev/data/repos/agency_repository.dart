import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/agency_model.dart';

/// Agency Repository - handles all agency-related database operations
class AgencyRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'agencies';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new agency
  Future<int> insertAgency(AgencyModel agency) async {
    final db = await _database;
    return await db.insert(_tableName, agency.toMap());
  }

  /// Get agency by ID
  Future<AgencyModel?> getAgencyById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return AgencyModel.fromMap(maps.first);
  }

  /// Get agency by user ID
  Future<AgencyModel?> getAgencyByUserId(int userId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    if (maps.isEmpty) return null;
    return AgencyModel.fromMap(maps.first);
  }

  /// Get all agencies
  Future<List<AgencyModel>> getAllAgencies() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return maps.map((map) => AgencyModel.fromMap(map)).toList();
  }

  /// Update agency
  Future<int> updateAgency(AgencyModel agency) async {
    final db = await _database;
    return await db.update(
      _tableName,
      agency.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [agency.id],
    );
  }

  /// Delete agency
  Future<int> deleteAgency(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

