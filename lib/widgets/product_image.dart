import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final IconData fallbackIcon;
  final BoxFit fit;

  // Konstruktor untuk widget ProductImage
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fallbackIcon = Icons.devices_rounded,
    this.fit = BoxFit.contain,
  });

  // Membuat widget fallback ketika gambar tidak tersedia
  Widget _buildFallback(Color backgroundColor, Color iconColor) {
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 58, color: iconColor),
    );
  }

  // Membangun widget gambar produk
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final backgroundColor = colorScheme.surfaceContainerHighest;
    final iconColor = colorScheme.primary;

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return _buildFallback(backgroundColor, iconColor);
    }

    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          final expectedBytes = loadingProgress.expectedTotalBytes;

          final progress = expectedBytes != null
              ? loadingProgress.cumulativeBytesLoaded / expectedBytes
              : null;

          return Center(child: CircularProgressIndicator(value: progress));
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildFallback(backgroundColor, iconColor);
        },
      ),
    );
  }
}
