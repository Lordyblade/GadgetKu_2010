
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

  // Mengambil ID produk favorit berdasarkan akun
  Future<List<int>> getFavoriteIds(String userId) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['product_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return result.map((row) => row['product_id'] as int).toList();
  }

  // Menambahkan produk ke favorit akun tertentu
  Future<void> addFavorite(String userId, int productId) async {
    final db = await database;

    await db.insert(
      'favorites',
      {
        'user_id': userId,
        'product_id': productId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Menghapus produk favorit dari akun tertentu
  Future<void> removeFavorite(String userId, int productId) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
  }

   // Menghapus semua produk favorit dari akun tertentu
  Future<void> removeAllFavorites(String userId) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Memindahkan data favorit lama ke akun pertama yang login
  Future<void> claimLegacyFavorites(String userId) async {
    final db = await database;

    await db.update(
      'favorites',
      {'user_id': userId},
      where: "user_id = ''",
    );
  }

  // Membuat dan membuka database
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final dbPath = path.join(databasePath, 'gadgetku_2010.db');

    return await openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            user_id TEXT NOT NULL,
            product_id INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            PRIMARY KEY (user_id, product_id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE favorites_new (
              user_id TEXT NOT NULL,
              product_id INTEGER NOT NULL,
              created_at TEXT NOT NULL,
              PRIMARY KEY (user_id, product_id)
            )
          ''');

          await db.execute('''
            INSERT INTO favorites_new (
              user_id,
              product_id,
              created_at
            )
            SELECT
              '',
              product_id,
              created_at
            FROM favorites
          ''');

          await db.execute('DROP TABLE favorites');

          await db.execute('''
            ALTER TABLE favorites_new RENAME TO favorites
          ''');
        }
      },
    );
  }
}
