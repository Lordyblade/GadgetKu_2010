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

  // Mengambil seluruh ID produk favorit
  Future<List<int>> getFavoriteIds() async {
    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['product_id'],
      orderBy: 'created_at DESC',
    );

    return result.map((row) => row['product_id'] as int).toList();
  }

  // Menambahkan produk ke favorit
  Future<void> addFavorite(int productId) async {
    final db = await database;

    await db.insert('favorites', {
      'product_id': productId,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Menghapus produk dari favorit
  Future<void> removeFavorite(int productId) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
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
