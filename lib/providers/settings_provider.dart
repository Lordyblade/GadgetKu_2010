import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  // Key untuk menyimpan pilihan tampilan Home dan tema aplikasi di SharedPreferences
  static const String _viewModeKey = 'home_is_grid_view';
  static const String _themeModeKey = 'is_dark_mode';

  // Tampilan awal aplikasi adalah Grid View dan Light Mode
  bool _isGridView = true;
  bool _isDarkMode = false;

  bool get isGridView => _isGridView;
  bool get isDarkMode => _isDarkMode;

  // Memuat pengaturan dari SharedPreferences
  Future<void> loadSettings() async {
    final savedViewMode = await _preferences.getBool(_viewModeKey);
    final savedThemeMode = await _preferences.getBool(_themeModeKey);

    if (savedViewMode != null) {
      _isGridView = savedViewMode;
    }

    if (savedThemeMode != null) {
      _isDarkMode = savedThemeMode;
    }

    notifyListeners();
  }

  // Mengubah dan menyimpan pilihan Grid/List
  Future<void> toggleView() async {
    final newViewMode = !_isGridView;

    await _preferences.setBool(_viewModeKey, newViewMode);

    _isGridView = newViewMode;
    notifyListeners();
  }

  // Mengubah dan menyimpan pilihan tema
  Future<void> setDarkMode(bool value) async {
    await _preferences.setBool(_themeModeKey, value);

    _isDarkMode = value;
    notifyListeners();
  }
}
