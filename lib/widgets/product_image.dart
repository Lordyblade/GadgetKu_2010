import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final IconData fallbackIcon;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fallbackIcon = Icons.devices_rounded,
    this.fit = BoxFit.contain,
  });

  Widget _buildFallback() {
    return Container(
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 58, color: const Color(0xFF2563EB)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return _buildFallback();
    }

    return Container(
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      child: Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          final expectedBytes = loadingProgress.expectedTotalBytes;

          final progress = expectedBytes != null
              ? loadingProgress.cumulativeBytesLoaded / expectedBytes
              : null;

          return Center(child: CircularProgressIndicator(value: progress));
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildFallback();
        },
      ),
    );
  }
}
