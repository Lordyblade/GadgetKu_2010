import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class FavoriteDatabase {
  FavoriteDatabase._internal();

  static final FavoriteDatabase instance = FavoriteDatabase._internal();

  static Database? _database;

  // Mengakses database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Membuat dan membuka database
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final dbPath = path.join(databasePath, 'gadgetku_2010.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            product_id INTEGER PRIMARY KEY,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
