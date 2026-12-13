import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/providers/product_provider.dart';
import 'package:gadgetku_2010/services/product_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeProductService extends ProductService {
  final Future<List<Product>> Function() onFetch;

  _FakeProductService(this.onFetch)
      : super(client: MockClient((_) async => http.Response('{}', 200)));

  @override
  Future<List<Product>> fetchProducts() => onFetch();
}

void main() {
  group('Product.fromJson', () {
    test('mem-parsing JSON produk lengkap dengan benar', () {
      final json = {
        'id': 101,
        'title': 'iPhone 15 Pro',
        'description': 'Smartphone flagship dengan chip A17 Pro.',
        'category': 'smartphones',
        'price': 999.99,
        'discountPercentage': 5.5,
        'rating': 4.8,
        'stock': 25,
        'brand': 'Apple',
        'thumbnail': 'https://example.com/iphone.png',
        'images': ['https://example.com/1.png', 'https://example.com/2.png'],
        'tags': ['smartphones', 'apple'],
      };

      final product = Product.fromJson(json);

      expect(product.id, 101);
      expect(product.title, 'iPhone 15 Pro');
      expect(product.category, 'smartphones');
      expect(product.price, 999.99);
      expect(product.discountPercentage, 5.5);
      expect(product.rating, 4.8);
      expect(product.stock, 25);
      expect(product.brand, 'Apple');
      expect(product.thumbnail, 'https://example.com/iphone.png');
      expect(product.images, hasLength(2));
      expect(product.tags, contains('apple'));
    });

    test('menggunakan nilai default aman jika field tidak lengkap', () {
      final product = Product.fromJson({});

      expect(product.id, 0);
      expect(product.title, '');
      expect(product.description, '');
      expect(product.category, '');
      expect(product.price, 0.0);
      expect(product.rating, 0.0);
      expect(product.stock, 0);
      expect(product.brand, isNull);
      expect(product.images, isEmpty);
      expect(product.tags, isEmpty);
    });
  });

  group('ProductService (MockClient)', () {
    test('mengambil dan menggabungkan produk unik dari 4 kategori', () async {
      final mockClient = MockClient((request) async {
        final category = request.url.pathSegments.last;

        final payload = {
          'products': [
            {
              'id': category == 'smartphones' ? 1 : category.hashCode,
              'title': 'Produk $category',
              'description': 'Deskripsi $category',
              'category': category,
              'price': 250.0,
              'discountPercentage': 10.0,
              'rating': 4.5,
              'stock': 12,
            },
          ],
        };

        return http.Response(jsonEncode(payload), 200);
      });

      final service = ProductService(client: mockClient);
      final products = await service.fetchProducts();

      expect(products, hasLength(4));
      expect(
        products.map((p) => p.category),
        containsAll([
          'smartphones',
          'laptops',
          'tablets',
          'mobile-accessories',
        ]),
      );
    });

    test('melempar HttpException saat statusCode bukan 200', () async {
      final mockClient = MockClient((_) async {
        return http.Response('Internal Server Error', 500);
      });

      final service = ProductService(client: mockClient);

      expect(
        () => service.fetchProducts(),
        throwsA(isA<HttpException>()),
      );
    });
  });

  group('ProductProvider', () {
    final sampleProducts = [
      const Product(
        id: 1,
        title: 'Galaxy S24',
        description: 'Android flagship',
        category: 'smartphones',
        price: 800,
        discountPercentage: 5,
        rating: 4.7,
        stock: 10,
      ),
      const Product(
        id: 2,
        title: 'MacBook Air',
        description: 'Laptop tipis dan ringan',
        category: 'laptops',
        price: 1200,
        discountPercentage: 8,
        rating: 4.9,
        stock: 5,
      ),
      const Product(
        id: 3,
        title: 'USB-C Charger',
        description: 'Pengisi daya cepat',
        category: 'mobile-accessories',
        price: 30,
        discountPercentage: 0,
        rating: 4.2,
        stock: 50,
      ),
    ];

    test('memuat produk dan menerapkan pencarian, filter, serta sorting', () async {
      final provider = ProductProvider(
        productService: _FakeProductService(() async => sampleProducts),
      );

      await provider.loadProducts();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.products, hasLength(3));

      provider.setSortOption(ProductSortOption.priceLowToHigh);
      expect(
        provider.filteredProducts.map((p) => p.id).toList(),
        [3, 1, 2],
      );

      provider.setCategory('laptops');
      expect(provider.filteredProducts, hasLength(1));
      expect(provider.filteredProducts.first.title, 'MacBook Air');

      provider.clearFilters();
      provider.setSearchQuery('galaxy');
      expect(provider.filteredProducts, hasLength(1));
      expect(provider.filteredProducts.first.id, 1);
    });

    test('menangani TimeoutException dengan status error', () async {
      final provider = ProductProvider(
        productService: _FakeProductService(
          () async => throw TimeoutException('Request timeout'),
        ),
      );

      await provider.loadProducts();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(
        provider.errorMessage,
        'Permintaan terlalu lama. Periksa koneksi internet.',
      );
    });
  });
}
