import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/services/product_service.dart';

// Pilihan pengurutan produk
enum ProductSortOption { none, priceLowToHigh, priceHighToLow, ratingHighToLow }

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider({ProductService? productService})
    : _productService = productService ?? ProductService();

  List<Product> _products = [];

  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;

  // State pencarian, filter, dan sorting
  String _searchQuery = '';
  String? _selectedCategory;
  ProductSortOption _sortOption = ProductSortOption.none;

  // Data produk asli
  List<Product> get products => List.unmodifiable(_products);

  bool get isLoading => _isLoading;

  bool get hasError => _hasError;

  String? get errorMessage => _errorMessage;

  bool get isEmpty => !_isLoading && !_hasError && _products.isEmpty;

  // Getter pencarian
  String get searchQuery => _searchQuery;

  // Getter kategori yang dipilih
  String? get selectedCategory => _selectedCategory;

  // Getter pilihan sorting
  ProductSortOption get sortOption => _sortOption;

  // Mengambil daftar kategori dari produk yang tersedia
  List<String> get categories {
    final result = _products
        .map((product) => product.category)
        .toSet()
        .toList();

    result.sort();

    return result;
  }

  // Produk hasil pencarian, filter, dan sorting
  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    final result = _products.where((product) {
      final matchesSearch =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    switch (_sortOption) {
      case ProductSortOption.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));

      case ProductSortOption.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));

      case ProductSortOption.ratingHighToLow:
        result.sort((a, b) => b.rating.compareTo(a.rating));

      case ProductSortOption.none:
        break;
    }

    return result;
  }

  // Memeriksa apakah pencarian atau filter tidak menemukan produk
  bool get hasNoFilteredResults =>
      !_isLoading &&
      !_hasError &&
      _products.isNotEmpty &&
      filteredProducts.isEmpty;

  // Mengubah kata pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Memilih kategori
  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Mengubah pengurutan produk
  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  // Menghapus seluruh pencarian, filter, dan sorting
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _sortOption = ProductSortOption.none;
    notifyListeners();
  }

  // Memuat produk dari API
  Future<void> loadProducts() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = null;

    notifyListeners();

    try {
      final products = await _productService.fetchProducts();

      _products = products;
      _hasError = false;
    } on TimeoutException {
      _hasError = true;
      _errorMessage = 'Permintaan terlalu lama. Periksa koneksi internet.';
    } catch (error) {
      _hasError = true;
      _errorMessage = 'Gagal memuat produk. Silakan coba lagi.';
      debugPrint('ProductProvider error: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _productService.dispose();
    super.dispose();
  }
}
