import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/auth/presentation/providers/auth_provider.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/providers/cart_provider.dart';
import 'package:apk_marketplace_tidiart/features/product/presentation/providers/product_provider.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/app_cached_image.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/error_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/loading_skeleton.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productByIdProvider(productId));
    final cartCount = ref.watch(cartItemsCountProvider);
    final actionBar = productAsync.maybeWhen(
      data: (product) => _ProductActionBar(product: product),
      orElse: () => null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            onPressed: () => context.push('/home?tab=cart'),
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      bottomNavigationBar: actionBar,
      body: productAsync.when(
        data: (product) => _ProductDetailContent(product: product),
        loading: () => const _ProductDetailSkeleton(),
        error: (error, stackTrace) => Center(
          child: AppErrorState(
            title: 'Detail Produk Tidak Tersedia',
            message: error.toString(),
            onRetry: () => ref.invalidate(productByIdProvider(productId)),
          ),
        ),
      ),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  const _ProductDetailContent({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _ProductImageFocusScreen(product: product),
                ),
              );
            },
            child: Hero(
              tag: 'product-image-${product.id}',
              child: AppCachedImage(
                imageUrl: product.imageUrl,
                height: 280,
                width: double.infinity,
                borderRadius: AppRadius.lg,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tap foto untuk melihat ukuran penuh',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(product.subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            formatIdr(product.price),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.mahoganyRed,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filosofi & Sejarah',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.history,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Spesifikasi', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: product.specifications
                .map(
                  (spec) => Chip(
                    label: Text(spec),
                    avatar: const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppColors.brassGold,
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _ProductActionBar extends ConsumerWidget {
  const _ProductActionBar({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSoft)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            _ActionIconButton(
              icon: Icons.chat_bubble_outline,
              tooltip: 'Chat',
              onTap: () => context.push('/chat-dummy', extra: product.name),
            ),
            const SizedBox(width: AppSpacing.sm),
            _ActionIconButton(
              icon: Icons.add_shopping_cart_outlined,
              tooltip: 'Tambah Keranjang',
              onTap: () {
                ref.read(cartProvider.notifier).addProduct(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Produk ditambahkan ke keranjang'),
                  ),
                );
              },
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final user = ref.read(authSessionProvider);
                  if (user == null) {
                    final shouldLogin = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          title: const Text('Login Diperlukan'),
                          content: const Text(
                            'Untuk melakukan checkout, silakan login terlebih dahulu.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text('Batal'),
                            ),
                            ElevatedButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(true),
                              child: const Text('Login'),
                            ),
                          ],
                        );
                      },
                    );
                    if (shouldLogin == true && context.mounted) {
                      context.push('/login');
                    }
                    return;
                  }

                  ref.read(cartProvider.notifier).buyNow(product);
                  context.push('/checkout');
                },
                child: const Text('Beli Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(fixedSize: const Size.square(48)),
    );
  }
}

class _ProductImageFocusScreen extends StatelessWidget {
  const _ProductImageFocusScreen({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: Hero(
          tag: 'product-image-${product.id}',
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: SizedBox.expand(
              child: AppCachedImage(
                imageUrl: product.imageUrl,
                borderRadius: 0,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductDetailSkeleton extends StatelessWidget {
  const _ProductDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 280, radius: AppRadius.lg),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 22, width: 220),
          SizedBox(height: 8),
          SkeletonBox(height: 16, width: 160),
          SizedBox(height: 8),
          SkeletonBox(height: 20, width: 130),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 130, radius: AppRadius.md),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 18, width: 110),
          SizedBox(height: 8),
          SkeletonBox(height: 20),
          SizedBox(height: 8),
          SkeletonBox(height: 20),
        ],
      ),
    );
  }
}
