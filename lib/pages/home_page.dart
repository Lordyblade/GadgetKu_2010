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
import 'package:gadgetku_2010/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  final String userEmail;

  const HomePage({super.key, this.userEmail = ''});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late String _displayName;

  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchVisible = false;
  bool _isSortVisible = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _displayName = _getNameFromEmail(widget.userEmail);
  }

  String _getNameFromEmail(String email) {
    final username = email.split('@').first.trim();

    if (username.isEmpty) {
      return 'Pengguna GadgetKu';
    }

    final words = username
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(RegExp(r'\s+'));

    return words
        .map((word) {
          if (word.isEmpty) return '';

          return '${word[0].toUpperCase()}'
              '${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.filteredProducts;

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
            onPressed: () {
              final shouldShowSearch = !_isSearchVisible;

              // Jika pencarian ditutup, kosongkan kata pencarian
              if (!shouldShowSearch) {
                _searchController.clear();
                context.read<ProductProvider>().setSearchQuery('');
                _searchFocusNode.unfocus();
              }

              setState(() {
                _isSearchVisible = shouldShowSearch;
              });

              // Fokus otomatis ke kolom pencarian
              if (shouldShowSearch) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _searchFocusNode.requestFocus();
                  }
                });
              }
            },
            icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
            tooltip: _isSearchVisible ? 'Tutup Pencarian' : 'Pencarian',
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

          // Tombol menuju halaman Favorit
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
                  child: const Icon(Icons.favorite),
                ),
              ),
            ),
          ),

          // Tombol menuju halaman Profil
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    userEmail: widget.userEmail,
                    displayName: _displayName,
                    onDisplayNameChanged: (newName) {
                      setState(() {
                        _displayName = newName;
                      });
                    },
                  ),
                ),
              );
            },
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profil Saya',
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

            // Pencarian, kategori, dan sorting
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kolom pencarian hanya muncul ketika ikon Search ditekan
                    if (_isSearchVisible) ...[
                      TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: (value) {
                          context.read<ProductProvider>().setSearchQuery(value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari nama produk...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<ProductProvider>()
                                        .setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close),
                                  tooltip: 'Hapus pencarian',
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Judul kategori dan tombol sorting
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Tombol menampilkan atau menyembunyikan sorting
                        IconButton(
                          tooltip: _isSortVisible
                              ? 'Sembunyikan pengurutan'
                              : 'Pengurutan produk',
                          onPressed: () {
                            setState(() {
                              _isSortVisible = !_isSortVisible;
                            });
                          },
                          icon: Icon(
                            _isSortVisible ? Icons.expand_less : Icons.tune,
                            color:
                                productProvider.sortOption !=
                                    ProductSortOption.none
                                ? colorScheme.primary
                                : null,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Filter kategori tetap selalu terlihat
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('ALL'),
                            selected: productProvider.selectedCategory == null,
                            onSelected: (_) {
                              context.read<ProductProvider>().setCategory(null);
                            },
                          ),

                          const SizedBox(width: 8),

                          ...productProvider.categories.map((category) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  category.replaceAll('-', ' ').toUpperCase(),
                                ),
                                selected:
                                    productProvider.selectedCategory ==
                                    category,
                                onSelected: (_) {
                                  context.read<ProductProvider>().setCategory(
                                    category,
                                  );
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    // Dropdown sorting hanya muncul ketika ikon filter ditekan
                    if (_isSortVisible) ...[
                      const SizedBox(height: 19),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<ProductSortOption>(
                              dropdownColor: colorScheme.surface,
                              initialValue: productProvider.sortOption,
                              isExpanded: true,
                              iconSize: 18,
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.onSurface,
                              ),
                              menuMaxHeight: 200,
                              decoration: const InputDecoration(
                                labelText: 'Urutkan produk',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: ProductSortOption.none,
                                  child: Text(
                                    'Default',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: ProductSortOption.priceLowToHigh,
                                  child: Text(
                                    'Harga terendah',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: ProductSortOption.priceHighToLow,
                                  child: Text(
                                    'Harga tertinggi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: ProductSortOption.ratingHighToLow,
                                  child: Text(
                                    'Rating tertinggi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (option) {
                                if (option != null) {
                                  context.read<ProductProvider>().setSortOption(
                                    option,
                                  );
                                }
                              },
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Tombol reset filter
                          IconButton(
                            tooltip: 'Reset pencarian dan filter',
                            onPressed: () {
                              _searchController.clear();
                              context.read<ProductProvider>().clearFilters();
                            },
                            icon: const Icon(Icons.filter_alt_off),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 4)),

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
            // Kondisi hasil pencarian atau filter kosong
            else if (productProvider.hasNoFilteredResults)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 56,
                          color: Colors.blueGrey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Produk tidak ditemukan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Coba gunakan kata kunci atau kategori lain.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            context.read<ProductProvider>().clearFilters();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset Filter'),
                        ),
                      ],
                    ),
                  ),
                ),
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
                          final product = products[index];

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
                        }, childCount: products.length),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = products[index];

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
                        }, childCount: products.length),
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
                  // Gambar produk dengan Hero Animation
                  Hero(
                    tag: 'product-image-${product.id}',
                    child: ProductImage(
                      imageUrl: product.thumbnail,
                      fallbackIcon: _categoryIcon,
                      fit: BoxFit.contain,
                    ),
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
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey<bool>(isFavorite),
                          color: isFavorite ? Colors.red : null,
                        ),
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
                      fontSize: 12,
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 13),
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
            // Gambar produk dengan Hero Animation
            SizedBox(
              width: 116,
              height: 129,
              child: Hero(
                tag: 'product-image-${product.id}',
                child: ProductImage(
                  imageUrl: product.thumbnail,
                  fallbackIcon: _categoryIcon,
                  fit: BoxFit.contain,
                ),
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
                        fontWeight: FontWeight.w500,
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
                    const SizedBox(height: 6),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 13),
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
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey<bool>(isFavorite),
                  color: isFavorite ? Colors.red : null,
                ),
              ),
            ),

            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
