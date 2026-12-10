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
    if (_favoriteIds.contains(productId)) {
      // Hapus dari database
      await FavoriteDatabase.instance.removeFavorite(productId);

      _favoriteIds.remove(productId);
    } else {
      // Simpan ke database
      await FavoriteDatabase.instance.addFavorite(productId);

      _favoriteIds.add(productId);
    }

    notifyListeners();
  }
}
