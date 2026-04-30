import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class StorageHelper {
  static final StorageHelper instance = StorageHelper._init();
  static Database? _database;

  StorageHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tipid_fuel.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path, 
      version: 1, 
      onCreate: _createDB
    );
  }

  // Dito natin gagawin ang table structure
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE fuel_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fuel_type TEXT NOT NULL,
        station_name TEXT NOT NULL,
        amount REAL NOT NULL,
        liters REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // --- MGA ACTIONS ---

  // 1. SAVE: Magdagdag ng bagong karga
  Future<int> createLog(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('fuel_logs', data);
  }

  // 2. READ: Kunin lahat para sa Recent Activity
  Future<List<Map<String, dynamic>>> readAllLogs() async {
    final db = await instance.database;
    // Naka-order by date para ang pinakabago ang laging nasa taas
    return await db.query('fuel_logs', orderBy: 'date DESC');
  }

  // 3. DELETE: Para kung gusto mo mag-delete ng maling entry
  Future<int> deleteLog(int id) async {
    final db = await instance.database;
    return await db.delete('fuel_logs', where: 'id = ?', whereArgs: [id]);
  }
}