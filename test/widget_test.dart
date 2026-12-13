import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/pages/detail_page.dart';
import 'package:gadgetku_2010/pages/home_page.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';
import 'package:gadgetku_2010/providers/product_provider.dart';
import 'package:gadgetku_2010/providers/settings_provider.dart';
import 'package:gadgetku_2010/services/product_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

class _FakeProductService extends ProductService {
  final Future<List<Product>> Function() onFetch;

  _FakeProductService(this.onFetch)
      : super(client: MockClient((_) async => http.Response('{}', 200)));

  @override
  Future<List<Product>> fetchProducts() => onFetch();
}

class _FakeFavoriteProvider extends ChangeNotifier implements FavoriteProvider {
  final Set<int> _favoriteIds = {};
  final List<int> _favoriteOrder = [];

  @override
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  @override
  List<int> get favoriteOrder => List.unmodifiable(_favoriteOrder);

  @override
  int get favoriteCount => _favoriteIds.length;

  @override
  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  @override
  Future<void> changeUser(String? userId) async {}

  @override
  Future<void> toggleFavorite(int productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
      _favoriteOrder.remove(productId);
    } else {
      _favoriteIds.add(productId);
      _favoriteOrder.insert(0, productId);
    }
    notifyListeners();
  }

  @override
  Future<void> removeAllFavorites() async {
    _favoriteIds.clear();
    _favoriteOrder.clear();
    notifyListeners();
  }
}

class _FakeSettingsProvider extends ChangeNotifier implements SettingsProvider {
  bool _isGridView = true;
  bool _isDarkMode = false;

  @override
  bool get isGridView => _isGridView;

  @override
  bool get isDarkMode => _isDarkMode;

  @override
  Future<void> loadSettings() async {}

  @override
  Future<void> toggleView() async {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  @override
  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
  }
}

Widget _buildTestApp({
  required ProductProvider productProvider,
  _FakeFavoriteProvider? favoriteProvider,
  _FakeSettingsProvider? settingsProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(value: productProvider),
      ChangeNotifierProvider<FavoriteProvider>.value(
        value: favoriteProvider ?? _FakeFavoriteProvider(),
      ),
      ChangeNotifierProvider<SettingsProvider>.value(
        value: settingsProvider ?? _FakeSettingsProvider(),
      ),
    ],
    child: const MaterialApp(
      home: HomePage(userEmail: 'tester@gadgetku.dev'),
    ),
  );
}

void main() {
  const sampleProducts = [
    Product(
      id: 1,
      title: 'iPad Air M2',
      description: 'Tablet ringan untuk produktivitas dan desain.',
      category: 'tablets',
      price: 599.0,
      discountPercentage: 4.5,
      rating: 4.8,
      stock: 15,
      brand: 'Apple',
    ),
    Product(
      id: 2,
      title: 'ThinkPad X1',
      description: 'Laptop bisnis tangguh dengan keyboard nyaman.',
      category: 'laptops',
      price: 1499.0,
      discountPercentage: 10.0,
      rating: 4.9,
      stock: 8,
      brand: 'Lenovo',
    ),
  ];

  group('HomePage & DetailPage Widget Tests', () {
    testWidgets('menampilkan daftar produk dan navigasi ke DetailPage', (
      tester,
    ) async {
      final productProvider = ProductProvider(
        productService: _FakeProductService(() async => sampleProducts),
      );
      await productProvider.loadProducts();

      await tester.pumpWidget(_buildTestApp(productProvider: productProvider));
      await tester.pumpAndSettle();

      expect(find.text('GadgetKu'), findsOneWidget);
      expect(find.text('iPad Air M2'), findsOneWidget);
      expect(find.text('ThinkPad X1'), findsOneWidget);

      await tester.ensureVisible(find.text('iPad Air M2'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('iPad Air M2'));
      await tester.pumpAndSettle();

      expect(find.byType(DetailPage), findsOneWidget);
      expect(find.text('Detail Produk'), findsOneWidget);
      expect(
        find.text('Tablet ringan untuk produktivitas dan desain.'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan error state dan memuat ulang saat Coba Lagi ditekan', (
      tester,
    ) async {
      var shouldFail = true;
      final productProvider = ProductProvider(
        productService: _FakeProductService(() async {
          if (shouldFail) {
            throw Exception('Network error');
          }
          return sampleProducts;
        }),
      );
      await productProvider.loadProducts();

      await tester.pumpWidget(_buildTestApp(productProvider: productProvider));
      await tester.pumpAndSettle();

      expect(find.text('Tidak dapat memuat produk'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('iPad Air M2'), findsOneWidget);
      expect(find.text('Tidak dapat memuat produk'), findsNothing);
    });

    testWidgets('dapat mencari produk dan menambah favorit dari HomePage', (
      tester,
    ) async {
      final productProvider = ProductProvider(
        productService: _FakeProductService(() async => sampleProducts),
      );
      await productProvider.loadProducts();
      final favoriteProvider = _FakeFavoriteProvider();

      await tester.pumpWidget(
        _buildTestApp(
          productProvider: productProvider,
          favoriteProvider: favoriteProvider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Pencarian'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'ThinkPad');
      await tester.pumpAndSettle();

      expect(find.text('ThinkPad X1'), findsOneWidget);
      expect(find.text('iPad Air M2'), findsNothing);

      final favButton = find.byTooltip('Tambah ke favorit').first;
      await tester.ensureVisible(favButton);
      await tester.pumpAndSettle();

      await tester.tap(favButton);
      await tester.pumpAndSettle();

      expect(favoriteProvider.favoriteCount, 1);
      expect(favoriteProvider.isFavorite(2), isTrue);
    });
  });
}
