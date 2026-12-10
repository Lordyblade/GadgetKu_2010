import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  // Key untuk menyimpan pilihan tampilan Home
  static const String _viewModeKey = 'home_is_grid_view';

  // Tampilan awal aplikasi adalah Grid
  bool _isGridView = true;

  bool get isGridView => _isGridView;

  // Memuat pengaturan dari SharedPreferences
  Future<void> loadSettings() async {
    final savedViewMode = await _preferences.getBool(_viewModeKey);

    if (savedViewMode != null) {
      _isGridView = savedViewMode;
      notifyListeners();
    }
  }

  // Mengubah dan menyimpan pilihan Grid/List
  Future<void> toggleView() async {
    final newViewMode = !_isGridView;

    await _preferences.setBool(_viewModeKey, newViewMode);

    _isGridView = newViewMode;
    notifyListeners();
  }
}
