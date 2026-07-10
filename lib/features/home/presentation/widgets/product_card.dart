import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/app_cached_image.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'product-image-${product.id}',
            child: AppCachedImage(
              imageUrl: product.imageUrl,
              height: 136,
              width: double.infinity,
              borderRadius: AppRadius.md,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(product.material),
                      side: BorderSide.none,
                    ),
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${product.rating}'),
                      avatar: const Icon(
                        Icons.star,
                        size: 14,
                        color: Colors.amber,
                      ),
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatIdr(product.price),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.mahoganyRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
