import 'package:flutter/material.dart';
import 'package:gadgetku_2010/models/product.dart';
import 'package:gadgetku_2010/pages/detail_page.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';
import 'package:gadgetku_2010/providers/product_provider.dart';
import 'package:gadgetku_2010/widgets/product_image.dart';
import 'package:gadgetku_2010/pages/favorites_page.dart';
import 'package:gadgetku_2010/providers/settings_provider.dart';
import 'package:gadgetku_2010/pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    final favoriteCount = context.watch<FavoriteProvider>().favoriteCount;

    final settingsProvider = context.watch<SettingsProvider>();
    final isGridView = settingsProvider.isGridView;

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GadgetKu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Tombol ubah tampilan Grid/List
          IconButton(
            onPressed: () {
              context.read<SettingsProvider>().toggleView();
            },
            icon: Icon(isGridView ? Icons.view_list : Icons.grid_view),
            tooltip: isGridView ? 'Tampilan List' : 'Tampilan Grid',
          ),

          // Tombol Search
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
            tooltip: 'Pencarian',
          ),

          // Tombol Pengaturan
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Pengaturan',
          ),

          // Tombol menuju halaman Favorit (tampilan tetap seperti semula)
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesPage()),
                  );
                },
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
          ),
        ],
      ),
      // Bagian utama halaman
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Banner Hero
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore Your Gadgets',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Temukan berbagai perangkat elektronik '
                      'sesuai kebutuhanmu.',
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Judul katalog
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Jelajahi Produk',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Jarak antara judul dan produk
            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Kondisi loading
            if (productProvider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            // Kondisi error
            else if (productProvider.hasError)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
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
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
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
                ),
              )
            // Kondisi data kosong
            else if (productProvider.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('Belum ada produk tersedia.')),
              )
            // Kondisi data berhasil dimuat
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                sliver: isGridView
                    ? SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.72,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = productProvider.products[index];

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
                        }, childCount: productProvider.products.length),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = productProvider.products[index];

                          return _ProductListCard(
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
                        }, childCount: productProvider.products.length),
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
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian gambar produk dan tombol favorit
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Gambar produk
                  ProductImage(
                    imageUrl: product.thumbnail,
                    fallbackIcon: _categoryIcon,
                    fit: BoxFit.contain,
                  ),

                  // Tombol favorit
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

class _ProductListCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductListCard({required this.product, required this.onTap});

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
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Gambar produk
            SizedBox(
              width: 116,
              height: 136,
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
                  horizontal: 12,
                  vertical: 10,
                ),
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
            ),

            // Tombol favorit
            IconButton.filledTonal(
              tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
              onPressed: () {
                context.read<FavoriteProvider>().toggleFavorite(product.id);
              },
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
            ),

            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
