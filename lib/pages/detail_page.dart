import 'package:flutter/material.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';
import 'package:gadgetku_2010/widgets/product_image.dart';

class DetailPage extends StatelessWidget {
  final Product product;

  const DetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(product.id);

    return Scaffold(
      // AppBar dengan tombol favorit
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: () {
              context.read<FavoriteProvider>().toggleFavorite(product.id);
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),

      // Konten halaman detail
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area gambar dengan Hero Animation
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: double.infinity,
                height: 300,
                child: Hero(
                  tag: 'product-image-${product.id}',
                  child: ProductImage(
                    imageUrl: product.thumbnail,
                    fallbackIcon: _categoryIcon,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Kategori
            Text(
              product.category.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            // Nama produk
            Text(
              product.title,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // Merek dan rating
            Row(
              children: [
                if (product.brand != null) ...[
                  Text(
                    product.brand!,
                    style: const TextStyle(color: Colors.blueGrey),
                  ),
                  const SizedBox(width: 12),
                ],
                const Icon(Icons.star, size: 18, color: Colors.amber),
                const SizedBox(width: 4),
                Text(product.rating.toStringAsFixed(1)),
              ],
            ),

            const SizedBox(height: 20),

            // Harga
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2563EB),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Deskripsi Produk',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              product.description,
              style: const TextStyle(color: Color(0xFF475569), height: 1.6),
            ),

            const SizedBox(height: 24),

            const Text(
              'Informasi Produk',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            _DetailInfo(label: 'Kategori', value: product.category),
            _DetailInfo(
              label: 'Merek',
              value: product.brand ?? 'Tidak tersedia',
            ),
            _DetailInfo(
              label: 'Rating',
              value: product.rating.toStringAsFixed(1),
            ),
            _DetailInfo(
              label: 'Stok simulasi',
              value: product.stock.toString(),
            ),
            _DetailInfo(
              label: 'Diskon',
              value: '${product.discountPercentage.toStringAsFixed(2)}%',
            ),

            const SizedBox(height: 16),

            const Text(
              'Informasi harga dan stok merupakan data demonstrasi.',
              style: TextStyle(color: Colors.blueGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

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
}

class _DetailInfo extends StatelessWidget {
  final String label;
  final String value;

  const _DetailInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
