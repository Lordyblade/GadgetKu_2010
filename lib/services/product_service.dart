import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:gadgetku_2010/models/product.dart';

class ProductService {
  final http.Client _client;
  final bool _ownsClient;

  ProductService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _baseUrl = 'https://dummyjson.com';

  static const List<String> _categories = [
    'smartphones',
    'laptops',
    'tablets',
    'mobile-accessories',
  ];

  Future<List<Product>> fetchProducts() async {
    final categoryResults = await Future.wait(
      _categories.map(_fetchProductsByCategory),
    );

    final allProducts = categoryResults.expand((items) => items);

    // Menghindari produk dengan ID yang sama.
    final uniqueProducts = <int, Product>{};

    for (final product in allProducts) {
      uniqueProducts.putIfAbsent(product.id, () => product);
    }

    return uniqueProducts.values.toList();
  }

  Future<List<Product>> _fetchProductsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/products/category/$category');

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw HttpException(
        'Gagal mengambil produk kategori $category. '
        'Status code: ${response.statusCode}',
      );
    }

    final dynamic decodedData = jsonDecode(response.body);

    if (decodedData is! Map<String, dynamic>) {
      throw const FormatException('Format respons API tidak sesuai.');
    }

    final productsData = decodedData['products'];

    if (productsData is! List) {
      throw const FormatException(
        'Data produk tidak ditemukan dalam respons API.',
      );
    }

    return productsData.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Format data produk tidak valid.');
      }

      return Product.fromJson(item);
    }).toList();
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
