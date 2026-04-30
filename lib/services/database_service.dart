import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/fuel.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fuel.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE fuels(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            price REAL NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertFuel(Fuel fuel) async {
    final db = await database;
    return db.insert('fuels', fuel.toMap());
  }

  Future<List<Fuel>> getFuels() async {
    final db = await database;

    final result = await db.query('fuels', orderBy: 'id DESC');

    return result.map((e) => Fuel.fromMap(e)).toList();
  }

  Future<int> updateFuel(Fuel fuel) async {
    final db = await database;

    return db.update(
      'fuels',
      fuel.toMap(),
      where: 'id = ?',
      whereArgs: [fuel.id],
    );
  }

  Future<int> deleteFuel(int id) async {
    final db = await database;

    return db.delete(
      'fuels',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}