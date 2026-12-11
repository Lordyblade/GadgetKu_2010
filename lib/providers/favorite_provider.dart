import 'package:flutter/foundation.dart';
import 'package:gadgetku_2010/database/favorite_database.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<int> _favoriteIds = {};

  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  // Memuat data favorit dari SQLite
  Future<void> loadFavorites() async {
    final ids = await FavoriteDatabase.instance.getFavoriteIds();

    _favoriteIds
      ..clear()
      ..addAll(ids);

    notifyListeners();
  }

  // Menambah atau menghapus favorit
  Future<void> toggleFavorite(int productId) async {
    final wasFavorite = _favoriteIds.contains(productId);

    // Perbarui tampilan terlebih dahulu
    if (wasFavorite) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }

    notifyListeners();

    try {
      // Sinkronkan perubahan dengan SQLite
      if (wasFavorite) {
        await FavoriteDatabase.instance.removeFavorite(productId);
      } else {
        await FavoriteDatabase.instance.addFavorite(productId);
      }
    } catch (error) {
      // Kembalikan kondisi sebelumnya jika database gagal
      if (wasFavorite) {
        _favoriteIds.add(productId);
      } else {
        _favoriteIds.remove(productId);
      }

      notifyListeners();

      debugPrint('FavoriteProvider error: $error');
    }
  }
}
