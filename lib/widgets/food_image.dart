import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Simple image widget that loads directly from a URL.
///
/// For this project we only support `imageUrl` (Firestore field `imageUrl`).
/// If you want to show a local file or Firebase Storage image, first create
/// a public download URL and store that in `imageUrl`.
class FoodImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const FoodImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const Center(child: Icon(Icons.fastfood, size: 40));
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      errorWidget: (_, __, ___) => const Icon(Icons.fastfood, size: 40),
    );
  }
}

