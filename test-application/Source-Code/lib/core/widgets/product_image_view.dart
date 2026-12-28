import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

/// Renders a persisted product photo stored as a `data:image/...;base64,...` URI
/// with automatic graceful fallback to the Stocka catalog banner image.
class ProductImageView extends StatelessWidget {
  const ProductImageView({
    super.key,
    required this.imageData,
    this.fit = BoxFit.cover,
    this.fallbackAsset = AppAssets.bannerProducts,
    this.fallbackOpacity = 1.0,
    this.placeholder,
  });

  final String? imageData;
  final BoxFit fit;
  final String fallbackAsset;
  final double fallbackOpacity;
  final Widget? placeholder;

  static String encodeBytes(Uint8List bytes, {String mimeType = 'image/jpeg'}) {
    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }

  static Uint8List? decodeBytes(String? dataUri) {
    if (dataUri == null || dataUri.trim().isEmpty) return null;
    final String trimmed = dataUri.trim();
    final int commaIndex = trimmed.indexOf(',');
    final String payload =
        commaIndex >= 0 ? trimmed.substring(commaIndex + 1) : trimmed;
    try {
      return base64Decode(payload);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = decodeBytes(imageData);
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }
    return _buildFallback();
  }

  Widget _buildFallback() {
    if (placeholder != null) return placeholder!;
    return Opacity(
      opacity: fallbackOpacity,
      child: Image.asset(
        fallbackAsset,
        fit: fit,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}
