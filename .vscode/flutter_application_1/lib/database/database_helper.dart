import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/service_record.dart';
import '../models/vehicle.dart';


class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('oliku.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<int> getMonthlyExpense() async {
    final db = await database;

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfNextMonth = DateTime(now.year, now.month + 1, 1);

    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(cost), 0) AS total
      FROM service_records
      WHERE date >= ? AND date < ?
      ''',
      [
        startOfMonth.toIso8601String(),
        startOfNextMonth.toIso8601String(),
      ],
    );

    return (result.first['total'] as num).toInt();
  }

  Future<void> _createDB(Database db, int version) async {
    await _createVehicleTable(db);
    await _createServiceTable(db);
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createServiceTable(db);
    }
  }

  Future<void> _createVehicleTable(Database db) async {
    await db.execute('''
      CREATE TABLE vehicles (
        id TEXT PRIMARY KEY,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        year TEXT NOT NULL,
        plateNumber TEXT NOT NULL,
        currentKm INTEGER NOT NULL,
        isPrimary INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createServiceTable(Database db) async {
    await db.execute('''
      CREATE TABLE service_records (
        id TEXT PRIMARY KEY,
        vehicleId TEXT NOT NULL,
        serviceType TEXT NOT NULL,
        date TEXT NOT NULL,
        kilometer INTEGER NOT NULL,
        cost INTEGER NOT NULL,
        notes TEXT
      )
    ''');
  }

  // =========================
  // VEHICLE
  // =========================

  Future<List<Vehicle>> getVehicles() async {
    final db = await database;

    final result = await db.query(
      'vehicles',
      orderBy: 'isPrimary DESC',
    );

    return result.map((map) => Vehicle.fromMap(map)).toList();
  }

  Future<void> insertVehicle(Vehicle vehicle) async {
    final db = await database;

    await db.transaction((txn) async {
      if (vehicle.isPrimary) {
        await txn.update(
          'vehicles',
          {'isPrimary': 0},
        );
      }

      await txn.insert(
        'vehicles',
        vehicle.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    final db = await database;

    await db.transaction((txn) async {
      if (vehicle.isPrimary) {
        await txn.update(
          'vehicles',
          {'isPrimary': 0},
        );
      }

      await txn.update(
        'vehicles',
        vehicle.toMap(),
        where: 'id = ?',
        whereArgs: [vehicle.id],
      );
    });
  }

  Future<void> deleteVehicle(String id) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'service_records',
        where: 'vehicleId = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'vehicles',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> setPrimaryVehicle(String id) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.update(
        'vehicles',
        {'isPrimary': 0},
      );

      await txn.update(
        'vehicles',
        {'isPrimary': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // =========================
  // SERVICE RECORDS
  // =========================

  Future<List<ServiceRecord>> getServiceRecords({
    String? vehicleId,
  }) async {
    final db = await database;

    final result = await db.query(
      'service_records',
      where: vehicleId == null ? null : 'vehicleId = ?',
      whereArgs: vehicleId == null ? null : [vehicleId],
      orderBy: 'date DESC',
    );

    return result.map((map) => ServiceRecord.fromMap(map)).toList();
  }

  Future<void> insertServiceRecord(ServiceRecord record) async {
    final db = await database;

    await db.insert(
      'service_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateServiceRecord(ServiceRecord record) async {
    final db = await database;

    await db.update(
      'service_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<ServiceRecord?> getLatestOilChange(
  String vehicleId,
) async {
  final db = await database;

  final result = await db.query(
    'service_records',
    where: '''
      vehicleId = ?
      AND LOWER(serviceType) LIKE ?
    ''',
    whereArgs: [vehicleId, '%oli%'],
    orderBy: 'date DESC',
    limit: 1,
  );

  if (result.isEmpty) {
    return null;
  }

  return ServiceRecord.fromMap(result.first);
}

  Future<void> deleteServiceRecord(String id) async {
    final db = await database;

    await db.delete(
      'service_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
