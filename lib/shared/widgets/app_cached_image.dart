import 'package:apk_marketplace_tidiart/shared/widgets/loading_skeleton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;

  bool _isNetworkUrl(String value) {
    return value.startsWith('http://') || value.startsWith('https://');
  }

  Widget _fallback({required double? width, required double? height}) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image_outlined),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normalized = imageUrl.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: normalized.isEmpty
          ? _fallback(width: width, height: height)
          : (_isNetworkUrl(normalized)
                ? CachedNetworkImage(
                    imageUrl: normalized,
                    width: width,
                    height: height,
                    fit: fit,
                    placeholder: (context, url) => SkeletonBox(
                      height: height ?? 160,
                      width: width ?? double.infinity,
                      radius: borderRadius,
                    ),
                    errorWidget: (context, url, error) =>
                        _fallback(width: width, height: height),
                  )
                : Image.asset(
                    normalized,
                    width: width,
                    height: height,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) =>
                        _fallback(width: width, height: height),
                  )),
    );
  }
}
