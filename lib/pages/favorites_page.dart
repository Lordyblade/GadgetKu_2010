import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/pages/detail_page.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';
import 'package:gadgetku_2010/providers/product_provider.dart';
import 'package:gadgetku_2010/widgets/product_image.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = context.watch<FavoriteProvider>();
    final productProvider = context.watch<ProductProvider>();

    // Mengambil produk yang ID-nya tersimpan di SQLite.
    final favoriteProducts = productProvider.products
        .where((product) => favoriteProvider.isFavorite(product.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorit Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            // Kondisi loading produk
            if (productProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Kondisi gagal memuat produk
            if (productProvider.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 56,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tidak dapat memuat produk',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        productProvider.errorMessage ?? 'Terjadi kesalahan.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<ProductProvider>().loadProducts();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Kondisi belum ada produk favorit
            if (favoriteProducts.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_border_rounded,
                        size: 72,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum Ada Produk Favorit',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tambahkan produk ke favorit untuk '
                        'melihatnya di halaman ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Kondisi produk favorit tersedia
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favoriteProducts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = favoriteProducts[index];

                return Dismissible(
                  key: ValueKey(product.id),
                  direction: DismissDirection.endToStart,

                  // Background ketika kartu digeser ke kiri
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(context).colorScheme.onError,
                      size: 28,
                    ),
                  ),

                  // Menghapus produk dari favorit
                  onDismissed: (direction) {
                    context.read<FavoriteProvider>().toggleFavorite(product.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.title} dihapus dari favorit'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },

                  child: _FavoriteProductCard(product: product),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _FavoriteProductCard extends StatelessWidget {
  final Product product;

  const _FavoriteProductCard({required this.product});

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
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailPage(product: product)),
          );
        },
        child: Row(
          children: [
            // Gambar produk
            SizedBox(
              width: 96,
              height: 112,
              child: ProductImage(
                imageUrl: product.thumbnail,
                fallbackIcon: _categoryIcon,
                fit: BoxFit.contain,
              ),
            ),

            // Informasi produk
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                // Informasi produk
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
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
                    // Judul produk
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
                    // harga
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(height: 5),
                    // rating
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
            ),

            // Tombol hapus dari favorit
            IconButton(
              tooltip: 'Hapus dari favorit',
              onPressed: () {
                context.read<FavoriteProvider>().toggleFavorite(product.id);
              },
              icon: const Icon(Icons.favorite, color: Colors.red),
            ),

            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
