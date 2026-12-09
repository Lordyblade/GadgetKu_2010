import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider({ProductService? productService})
    : _productService = productService ?? ProductService();

  List<Product> _products = [];

  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);

  bool get isLoading => _isLoading;

  bool get hasError => _hasError;

  String? get errorMessage => _errorMessage;

  bool get isEmpty => !_isLoading && !_hasError && _products.isEmpty;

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
