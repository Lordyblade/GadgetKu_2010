import 'package:flutter/material.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/pages/detail_page.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Data sementara untuk menguji tampilan dan navigasi.
  // Nantinya akan diganti dengan data dari DummyJSON API.
  static const List<Product> _products = [
    Product(
      id: 1,
      title: 'Contoh Smartphone',
      description:
          'Contoh data produk smartphone untuk pengembangan awal aplikasi.',
      category: 'smartphones',
      price: 199.99,
      discountPercentage: 10,
      rating: 4.5,
      stock: 20,
      brand: 'Demo Brand',
    ),
    Product(
      id: 2,
      title: 'Contoh Laptop',
      description:
          'Contoh data produk laptop untuk pengembangan awal aplikasi.',
      category: 'laptops',
      price: 599.99,
      discountPercentage: 5,
      rating: 4.3,
      stock: 15,
      brand: 'Demo Brand',
    ),
    Product(
      id: 3,
      title: 'Contoh Tablet',
      description:
          'Contoh data produk tablet untuk pengembangan awal aplikasi.',
      category: 'tablets',
      price: 299.99,
      discountPercentage: 8,
      rating: 4.2,
      stock: 12,
      brand: 'Demo Brand',
    ),
    Product(
      id: 4,
      title: 'Contoh Aksesori',
      description: 'Contoh data produk aksesori gadget untuk pengembangan awal aplikasi.',
      category: 'mobile-accessories',
      price: 49.99,
      discountPercentage: 0,
      rating: 4.0,
      stock: 30,
      brand: 'Demo Brand',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<FavoriteProvider>().favoriteCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gadgetku 2010',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Tombol Search
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
            tooltip: 'Pencarian',
          ),

          // Jumlah produk favorit
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Center(
              child: Badge(
                label: Text('$favoriteCount'),
                backgroundColor: const Color(0xFFB71C1C),
                textColor: Colors.white,
                isLabelVisible: favoriteCount > 0,
                child: const Icon(
                  Icons.favorite,
                  color: Color(0xFF4A403C),
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner aplikasi
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore Your Gadgets',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E40AF),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Temukan berbagai perangkat elektronik '
                    'sesuai kebutuhanmu.',
                    style: TextStyle(color: Color(0xFF475569), height: 1.4),
                  ),
                ],
              ),
            ),

            // Judul katalog
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Jelajahi Produk',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 12),

            // Daftar produk
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: _products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final product = _products[index];

                  return _ProductCard(
                    product: product,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(product: product),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  IconData get _categoryIcon {
    switch (product.category) {
      case 'smartphones':
        return Icons.smartphone;
      case 'laptops':
        return Icons.laptop;
      case 'tablets':
        return Icons.tablet;
      default:
        return Icons.headphones;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(product.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian gambar produk dan tombol favorit
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF1F5F9),
                    child: Icon(
                      _categoryIcon,
                      size: 58,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      tooltip: isFavorite
                          ? 'Hapus dari favorit'
                          : 'Tambah ke favorit',
                      onPressed: () {
                        context.read<FavoriteProvider>().toggleFavorite(
                          product.id,
                        );
                      },
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bagian informasi produk
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
