import 'package:flutter/foundation.dart';
import 'package:gadgetku_2010/database/favorite_database.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<int> _favoriteIds = {};
  final List<int> _favoriteOrder = [];

  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<int> get favoriteOrder => List.unmodifiable(_favoriteOrder);

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  Future<void> loadFavorites() async {
    final ids = await FavoriteDatabase.instance.getFavoriteIds();

    _favoriteIds
      ..clear()
      ..addAll(ids);

    _favoriteOrder
      ..clear()
      ..addAll(ids);

    notifyListeners();
  }

  Future<void> toggleFavorite(int productId) async {
    final wasFavorite = _favoriteIds.contains(productId);
    final previousIndex = _favoriteOrder.indexOf(productId);

    // Perbarui tampilan terlebih dahulu.
    if (wasFavorite) {
      _favoriteIds.remove(productId);
      _favoriteOrder.remove(productId);
    } else {
      _favoriteIds.add(productId);
      _favoriteOrder.insert(0, productId);
    }

    notifyListeners();

    try {
      // Simpan perubahan ke SQLite.
      if (wasFavorite) {
        await FavoriteDatabase.instance.removeFavorite(productId);
      } else {
        await FavoriteDatabase.instance.addFavorite(productId);
      }
    } catch (error) {
      // Kembalikan kondisi sebelumnya jika penyimpanan gagal.
      if (wasFavorite) {
        _favoriteIds.add(productId);

        final int restoreIndex = previousIndex < 0
            ? _favoriteOrder.length
            : previousIndex.clamp(0, _favoriteOrder.length).toInt();

        _favoriteOrder.insert(restoreIndex, productId);
      } else {
        _favoriteIds.remove(productId);
        _favoriteOrder.remove(productId);
      }

      notifyListeners();

      debugPrint('FavoriteProvider error: $error');
    }
  }
}
