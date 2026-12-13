import 'package:flutter/foundation.dart';
import 'package:gadgetku_2010/database/favorite_database.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<int> _favoriteIds = {};
  final List<int> _favoriteOrder = [];

  String? _currentUserId;

  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<int> get favoriteOrder => List.unmodifiable(_favoriteOrder);

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  // Mengganti akun dan memuat ulang daftar favorit.
  Future<void> changeUser(String? userId) async {
    if (_currentUserId == userId) return;

    _currentUserId = userId;
    _favoriteIds.clear();
    _favoriteOrder.clear();

    notifyListeners();

    if (userId == null) return;

    try {
      await FavoriteDatabase.instance.claimLegacyFavorites(userId);

      final ids = await FavoriteDatabase.instance.getFavoriteIds(userId);

      if (_currentUserId != userId) return;

      _favoriteIds.addAll(ids);
      _favoriteOrder.addAll(ids);

      notifyListeners();
    } catch (error) {
      debugPrint('Change user favorites error: $error');
    }
  }

  Future<void> toggleFavorite(int productId) async {
    final userId = _currentUserId;

    if (userId == null) return;

    final wasFavorite = _favoriteIds.contains(productId);
    final previousIndex = _favoriteOrder.indexOf(productId);

    if (wasFavorite) {
      _favoriteIds.remove(productId);
      _favoriteOrder.remove(productId);
    } else {
      _favoriteIds.add(productId);
      _favoriteOrder.insert(0, productId);
    }

    notifyListeners();

    try {
      if (wasFavorite) {
        await FavoriteDatabase.instance.removeFavorite(
          userId,
          productId,
        );
      } else {
        await FavoriteDatabase.instance.addFavorite(
          userId,
          productId,
        );
      }
    } catch (error) {
      if (wasFavorite) {
        _favoriteIds.add(productId);

        final restoreIndex = previousIndex < 0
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

    // Menghapus semua favorit akun yang sedang login
  Future<void> removeAllFavorites() async {
    final userId = _currentUserId;

    if (userId == null || _favoriteIds.isEmpty) return;

    final previousIds = List<int>.from(_favoriteOrder);

    _favoriteIds.clear();
    _favoriteOrder.clear();

    notifyListeners();

    try {
      await FavoriteDatabase.instance.removeAllFavorites(userId);
    } catch (error) {
      _favoriteIds.addAll(previousIds);
      _favoriteOrder.addAll(previousIds);

      notifyListeners();

      debugPrint('Remove all favorites error: $error');

      rethrow;
    }
  }
}
